import 'dart:async';
import 'dart:convert';
import 'dart:io' show HandshakeException, SocketException;

import 'package:flatplan/src/components/sync_texts.dart';
import 'package:flatplan/src/sync/git_host/git_blob.dart';
import 'package:flatplan/src/sync/github/github_api.dart';
import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../helpers/localized_app.dart';
import 'fake_github.dart';

/// A client that records every request and answers each with [status] and
/// [body].
({http.Client client, List<http.Request> requests}) recording({
  int status = 200,
  String body = '{}',
  Map<String, String> headers = const {},
}) {
  final requests = <http.Request>[];
  final client = MockClient((request) async {
    requests.add(request);
    return http.Response(body, status, headers: {'content-type': 'application/json', ...headers});
  });
  return (client: client, requests: requests);
}

/// An API over [client] with a made-up token, aimed at the fake's address.
GitHubApi bare(http.Client client) => GitHubApi(client: client, token: 't', baseUrl: FakeGitHub.baseUrl);

final repoJson = jsonEncode(FakeGitHub.repoEntry(id: 42, fullName: 'alice/budget'));

const rateLimited = 'GitHub asked FlatPlan to slow down; will retry later.';

/// A [RemoteRequestFailed] of GitHub with [status], which the view words as
/// [message] (the server's own message, or the status line without one).
Matcher throwsApi(int status, [Object? message]) => throwsA(
  isA<RemoteRequestFailed>()
      .having((e) => e.provider, 'provider', RemoteProvider.github)
      .having((e) => e.status, 'status', status)
      .having((e) => syncProblemText(enL10n, e), 'text', message ?? anything),
);

/// A [RemoteUnexpectedAnswer] of GitHub: it carries what the parser reported
/// (not asserted word for word, which the Dart SDK words as it likes), and
/// the view's sentence is "Unexpected answer from GitHub: " plus that.
Matcher throwsUnexpectedAnswer() => throwsA(
  isA<RemoteUnexpectedAnswer>()
      .having((e) => e.provider, 'provider', RemoteProvider.github)
      .having((e) => e.detail, 'detail', isNotEmpty)
      .having(
        (e) => syncProblemText(enL10n, e) == 'Unexpected answer from GitHub: ${e.detail}',
        'sentence is the prefix and the detail',
        isTrue,
      ),
);

Matcher throwsUnreachable([Object? message]) => throwsA(
  isA<RemoteUnreachable>().having((e) => syncProblemText(enL10n, e), 'text', message ?? anything),
);

void main() {
  late FakeGitHub github;
  late GitHubApi api;

  GitHubApi apiFor(FakeGitHub server, {String? token, Duration timeout = const Duration(seconds: 30)}) => GitHubApi(
    client: server.client,
    baseUrl: FakeGitHub.baseUrl,
    token: token ?? server.validToken,
    timeout: timeout,
  );

  setUp(() {
    github = FakeGitHub();
    api = apiFor(github);
  });

  test('sends the four GitHub headers', () async {
    final r = recording(body: repoJson);
    final client = GitHubApi(client: r.client, token: 'ghp-secret');

    await client.repo('alice', 'budget');
    await client.probeWriteAccess('alice', 'budget');

    expect(r.requests.map((q) => q.url.toString()), [
      'https://api.github.com/repos/alice/budget',
      'https://api.github.com/repos/alice/budget/git/blobs',
    ]);
    for (final request in r.requests) {
      expect(request.headers['authorization'], 'Bearer ghp-secret');
      expect(request.headers['accept'], 'application/vnd.github+json');
      expect(request.headers['x-github-api-version'], '2022-11-28');
      expect(request.headers['user-agent'], 'FlatPlan');
    }
  });

  test('does not follow redirects', () async {
    final r = recording(body: repoJson);
    final client = bare(r.client);

    await client.repo('alice', 'budget');
    await client.probeWriteAccess('alice', 'budget');

    expect(r.requests, hasLength(2));
    expect(r.requests.map((q) => q.followRedirects), [false, false]);
  });

  test('encodes each path segment and keeps the slashes', () async {
    final commit = github.addCommit('main', {
      'budget/2026-09-september.yaml': 'id: p1\n',
      'мой бюджет/a b.yaml': 'id: p2\n',
      'finance/budget/c.yaml': 'id: p3\n',
    });

    expect((await api.readFile('alice', 'budget', 'main', 'budget/2026-09-september.yaml')).content, 'id: p1\n');
    expect((await api.readFile('alice', 'budget', 'main', 'мой бюджет/a b.yaml')).content, 'id: p2\n');
    expect((await api.folderTree('alice', 'budget', commit, 'finance/budget')).entries.single.name, 'c.yaml');
    expect((await api.folderTree('alice', 'budget', commit, 'мой бюджет')).entries.single.name, 'a b.yaml');

    expect(github.calls, [
      'GET /repos/alice/budget/contents/budget/2026-09-september.yaml?ref=main',
      'GET /repos/alice/budget/contents/%D0%BC%D0%BE%D0%B9%20%D0%B1%D1%8E%D0%B4%D0%B6%D0%B5%D1%82/a%20b.yaml?ref=main',
      'GET /repos/alice/budget/git/trees/$commit:finance/budget',
      'GET /repos/alice/budget/git/trees/$commit:%D0%BC%D0%BE%D0%B9%20%D0%B1%D1%8E%D0%B4%D0%B6%D0%B5%D1%82',
    ]);
  });

  test('encodes the owner and repository names as single segments', () async {
    final r = recording(body: repoJson);

    await bare(r.client).repo('al ice', 'bud/get');

    expect(r.requests.single.url.path, '/repos/al%20ice/bud%2Fget');
  });

  test('branch names keep their slashes', () async {
    final r = recording(body: '{"object": {"sha": "c1"}}');
    final client = bare(r.client);

    expect(await client.head('alice', 'budget', 'budget/sync'), 'c1');
    await client.moveBranch('alice', 'budget', 'budget/sync', 'c2');

    expect(r.requests.map((q) => '${q.method} ${q.url.path}'), [
      'GET /repos/alice/budget/git/ref/heads/budget/sync',
      'PATCH /repos/alice/budget/git/refs/heads/budget/sync',
    ]);
    expect(r.requests.map((q) => q.url.toString()), everyElement(isNot(contains('%2F'))));

    final commit = github.addCommit('budget/sync', {'a.yaml': 'a'});
    expect(await api.head('alice', 'budget', 'budget/sync'), commit);
  });

  group('listRepos', () {
    test('asks for private repositories and follows Link pages', () async {
      for (var i = 0; i < 229; i++) {
        github.otherRepos.add(FakeGitHub.repoEntry(id: 100 + i, fullName: 'alice/repo-$i', archived: i % 50 == 0));
      }
      github.otherRepos.add(FakeGitHub.repoEntry(id: 999, fullName: 'bob/public', private: false));

      final repos = await api.listRepos();

      // 230 private repositories over three pages, five of them archived.
      expect(repos, hasLength(225));
      expect(repos.any((r) => r.archived), isFalse);
      expect(repos.any((r) => r.fullName == 'bob/public'), isFalse);
      expect(repos.first.fullName, 'alice/budget');
      const query = 'visibility=private&per_page=100&sort=pushed';
      expect(github.calls, [
        'GET /user/repos?$query',
        'GET /user/repos?$query&page=2',
        'GET /user/repos?$query&page=3',
      ]);
    });

    test('reads the fields the picker needs', () async {
      github.otherRepos.add(FakeGitHub.repoEntry(id: 7, fullName: 'bob/notes', canPush: false, defaultBranch: 'trunk'));

      final repos = await api.listRepos();

      final budget = repos.first;
      expect(budget.id, 42);
      expect(budget.name, 'budget');
      expect(budget.fullName, 'alice/budget');
      expect(budget.owner, 'alice');
      expect(budget.defaultBranch, 'main');
      expect(budget.isPrivate, isTrue);
      expect(budget.archived, isFalse);
      expect(budget.canPush, isTrue);
      final notes = repos.last;
      expect(notes.owner, 'bob');
      expect(notes.defaultBranch, 'trunk');
      expect(notes.canPush, isFalse);
    });

    test('stops after 10 pages of a server that always sends next', () async {
      final r = recording(body: '[]', headers: {'link': '<https://api.github.test/user/repos?page=2>; rel="next"'});

      expect(await bare(r.client).listRepos(), isEmpty);
      expect(r.requests, hasLength(10));

      r.requests.clear();
      expect(await bare(r.client).branches('alice', 'budget'), isEmpty);
      expect(r.requests, hasLength(10));
    });

    test('never sends the token to the host a Link names, and keeps the filters', () async {
      final requests = <http.Request>[];
      final client = MockClient((request) async {
        requests.add(request);
        return http.Response(
          '[]',
          200,
          headers: requests.length > 1
              ? {}
              : {'link': '<https://evil.test/elsewhere?page=2>; rel="next", <https://evil.test/x?page=9>; rel="last"'},
        );
      });

      await bare(client).listRepos();

      const query = 'visibility=private&per_page=100&sort=pushed';
      expect(requests.map((q) => q.url.toString()), [
        'https://api.github.test/user/repos?$query',
        'https://api.github.test/user/repos?$query&page=2',
      ]);
    });
  });

  test('repo and repoById read the repository', () async {
    final repo = await api.repo('alice', 'budget');
    expect(repo.id, 42);
    expect(repo.fullName, 'alice/budget');
    expect(repo.defaultBranch, 'main');
    expect(repo.canPush, isTrue);

    expect((await api.repoById(42)).fullName, 'alice/budget');
    expect(github.calls, ['GET /repos/alice/budget', 'GET /repositories/42']);
  });

  test('GitHubRepo falls back to a main branch and no permissions', () {
    final repo = GitHubRepo.fromJson({'id': 1, 'name': 'n', 'full_name': 'o/n'});

    expect(repo.defaultBranch, 'main');
    expect(repo.isPrivate, isFalse);
    expect(repo.archived, isFalse);
    expect(repo.canPush, isFalse);
  });

  test('branches follows Link pages', () async {
    final commit = github.addCommit('main', {'a.yaml': 'a'});
    for (var i = 0; i < 229; i++) {
      github.refs['b$i'] = commit;
    }

    final names = await api.branches('alice', 'budget');

    expect(names, hasLength(230));
    expect(names, containsAll(['main', 'b0', 'b228']));
    expect(github.calls, [
      'GET /repos/alice/budget/branches?per_page=100',
      'GET /repos/alice/budget/branches?per_page=100&page=2',
      'GET /repos/alice/budget/branches?per_page=100&page=3',
    ]);
  });

  test('head is null on an empty repository and throws 404 for a missing branch', () async {
    expect(await api.head('alice', 'budget', 'main'), isNull);
    expect(await api.branches('alice', 'budget'), isEmpty);

    final commit = github.addCommit('main', {'a.yaml': 'a'});

    expect(await api.head('alice', 'budget', 'main'), commit);
    await expectLater(api.head('alice', 'budget', 'nope'), throwsApi(404, 'Not Found'));
    expect(github.calls[2], 'GET /repos/alice/budget/git/ref/heads/main');
  });

  test('head reads only the empty-repository 409 as null; any other 409 is an error', () async {
    github.addCommit('main', {'a.yaml': 'a'});
    github.failWith['GET /repos/alice/budget/git/ref/'] = (409, 'Conflict');

    await expectLater(api.head('alice', 'budget', 'main'), throwsApi(409, 'Conflict'));

    // Whatever case GitHub writes the empty-repository sentence in.
    github.failWith['GET /repos/alice/budget/git/ref/'] = (409, 'git repository is EMPTY.');
    expect(await api.head('alice', 'budget', 'main'), isNull);
  });

  group('folderTree', () {
    late String commit;

    setUp(() {
      commit = github.addCommit('main', {
        'README.md': 'hi',
        'budget/2026-09-september.yaml': 'id: p1\n',
        'budget/2026-10-october.yaml': 'id: p2\n',
      });
    });

    test('lists entries and the root, and reports truncation', () async {
      final tree = await api.folderTree('alice', 'budget', commit, 'budget');

      expect(tree.truncated, isFalse);
      expect([for (final e in tree.entries) e.name], ['2026-09-september.yaml', '2026-10-october.yaml']);
      final first = tree.entries.first;
      expect(first.isFile, isTrue);
      expect(first.mode, '100644');
      expect(first.type, 'blob');
      expect(first.sha, gitBlobSha('id: p1\n'));

      // The root is asked for without a folder segment.
      github.calls.clear();
      final root = await api.folderTree('alice', 'budget', commit, '');

      expect(github.calls.single, 'GET /repos/alice/budget/git/trees/$commit');
      expect([for (final e in root.entries) '${e.type} ${e.name}'], ['blob README.md', 'tree budget']);
      expect(root.entries.first.isFile, isTrue);
      expect(root.entries.last.isFile, isFalse);

      github.truncateTrees = true;

      expect((await api.folderTree('alice', 'budget', commit, 'budget')).truncated, isTrue);
    });

    test('a missing folder is 404', () async {
      await expectLater(api.folderTree('alice', 'budget', commit, 'nope'), throwsApi(404, 'Not Found'));
      await expectLater(api.folderTree('alice', 'budget', commit, 'budget/nope'), throwsApi(404, 'Not Found'));
    });

    test('a 422 for a folder that is a file is RemoteNotAFolder', () async {
      await expectLater(
        api.folderTree('alice', 'budget', commit, 'README.md'),
        throwsA(
          isA<RemoteNotAFolder>()
              .having((e) => e.path, 'path', 'README.md')
              .having((e) => syncProblemText(enL10n, e), 'text', "'README.md' is a file, not a folder.")
              .having((e) => e.needsAttention, 'needsAttention', isFalse),
        ),
      );
    });

    test('a commit whose tree is empty is 404 for every path, root included', () async {
      final emptied = github.addCommit('main', {
        'README.md': null,
        'budget/2026-09-september.yaml': null,
        'budget/2026-10-october.yaml': null,
      });

      await expectLater(api.folderTree('alice', 'budget', emptied, ''), throwsApi(404));
      await expectLater(api.folderTree('alice', 'budget', emptied, 'budget'), throwsApi(404));
    });

    test('only blobs with a regular file mode are files', () {
      TreeEntry entry(String mode, String type) =>
          TreeEntry.fromJson({'path': 'x', 'mode': mode, 'type': type, 'sha': 's'});

      expect(entry('100644', 'blob').isFile, isTrue);
      expect(entry('100755', 'blob').isFile, isTrue);
      expect(entry('120000', 'blob').isFile, isFalse);
      expect(entry('040000', 'tree').isFile, isFalse);
      expect(entry('160000', 'commit').isFile, isFalse);
    });
  });

  group('fullTree', () {
    test('lists every entry below the root with its path from the root', () async {
      final commit = github.addCommit('main', {
        'README.md': 'hi',
        'budget/2026-09-september.yaml': 'id: p1\n',
        'budget/old/2025-12-december.yaml': 'id: p0\n',
      });
      github.fileModes['README.md'] = '120000';
      github.calls.clear();

      final tree = await api.fullTree('alice', 'budget', commit);

      expect(github.calls.single, 'GET /repos/alice/budget/git/trees/$commit?recursive=1');
      expect(tree.truncated, isFalse);
      expect(
        [for (final e in tree.entries) '${e.type} ${e.mode} ${e.name}'],
        [
          'blob 120000 README.md',
          'tree 040000 budget',
          'blob 100644 budget/2026-09-september.yaml',
          'tree 040000 budget/old',
          'blob 100644 budget/old/2025-12-december.yaml',
        ],
      );
      expect(tree.entries.first.sha, gitBlobSha('hi'));
    });

    test('says so when GitHub left entries out', () async {
      final commit = github.addCommit('main', {'budget/a.yaml': 'a', 'budget/b.yaml': 'b'});
      github.truncateTrees = true;

      expect((await api.fullTree('alice', 'budget', commit)).truncated, isTrue);
    });

    test('a commit whose tree is empty is 404', () async {
      final before = github.addCommit('main', {'a.yaml': 'a'});
      final after = github.addCommit('main', {'a.yaml': null});

      expect((await api.fullTree('alice', 'budget', before)).entries, hasLength(1));
      await expectLater(api.fullTree('alice', 'budget', after), throwsApi(404, 'Not Found'));
    });
  });

  group('readFile', () {
    test('decodes base64 with line breaks and multi-byte UTF-8', () async {
      const content = 'note: Café – 5 €\n';
      final sha = gitBlobSha(content);
      final encoded = base64.encode(utf8.encode(content));
      final wrapped = '${encoded.substring(0, 12)}\n${encoded.substring(12)}\n';
      final r = recording(body: jsonEncode({'type': 'file', 'encoding': 'base64', 'content': wrapped, 'sha': sha}));

      final file = await bare(r.client).readFile('alice', 'budget', 'main', 'budget/a.yaml');

      expect(file.content, content);
      expect(file.sha, sha);
    });

    test('decodes what the fake sends in lines of 60 characters', () async {
      final long = 'note: Café – 5 €\n' * 12;
      github.addCommit('main', {'budget/a.yaml': long});

      final file = await api.readFile('alice', 'budget', 'main', 'budget/a.yaml');

      expect(file.content, long);
      expect(file.sha, gitBlobSha(long));
    });

    test('falls back to the blob API for encoding none', () async {
      const content = 'a big file\n';
      final requests = <http.Request>[];
      final client = MockClient((request) async {
        requests.add(request);
        final body = request.url.path.endsWith('/git/blobs/abc')
            ? {'sha': 'abc', 'encoding': 'base64', 'content': '${base64.encode(utf8.encode(content))}\n'}
            : {'type': 'file', 'encoding': 'none', 'content': '', 'sha': 'abc', 'size': 2000000};
        return http.Response(jsonEncode(body), 200);
      });

      final file = await bare(client).readFile('alice', 'budget', 'main', 'budget/a.yaml');

      expect(file.content, content);
      expect(file.sha, 'abc');
      expect(requests.map((q) => q.url.toString()), [
        'https://api.github.test/repos/alice/budget/contents/budget/a.yaml?ref=main',
        'https://api.github.test/repos/alice/budget/git/blobs/abc',
      ]);
    });

    test('a missing file is 404', () async {
      github.addCommit('main', {'a.yaml': 'a'});

      await expectLater(api.readFile('alice', 'budget', 'main', 'b.yaml'), throwsApi(404, 'Not Found'));
      await expectLater(
        api.readFile('alice', 'budget', 'dev', 'a.yaml'),
        throwsApi(404, 'No commit found for the ref dev'),
      );
    });
  });

  group('writes', () {
    test('TreeChange builds a put and a delete', () {
      expect(const TreeChange.put('budget/a.yaml', 'x').toJson(), {
        'path': 'budget/a.yaml',
        'mode': '100644',
        'type': 'blob',
        'content': 'x',
      });
      final delete = const TreeChange.delete('budget/b.yaml').toJson();
      expect(delete, {'path': 'budget/b.yaml', 'mode': '100644', 'type': 'blob', 'sha': null});
      expect(delete.containsKey('content'), isFalse);
    });

    test('createTree sends puts and deletes', () async {
      final r = recording(status: 201, body: '{"sha": "tree1"}');

      final sha = await bare(r.client).createTree('alice', 'budget', 'commit1', [
        const TreeChange.put('budget/a.yaml', 'x'),
        const TreeChange.delete('budget/b.yaml'),
      ]);

      expect(sha, 'tree1');
      final request = r.requests.single;
      expect(request.method, 'POST');
      expect(request.url.path, '/repos/alice/budget/git/trees');
      expect(request.headers['content-type'], startsWith('application/json'));
      expect(jsonDecode(request.body), {
        'base_tree': 'commit1',
        'tree': [
          {'path': 'budget/a.yaml', 'mode': '100644', 'type': 'blob', 'content': 'x'},
          {'path': 'budget/b.yaml', 'mode': '100644', 'type': 'blob', 'sha': null},
        ],
      });
    });

    test('createTree refuses an empty list without a request', () async {
      await expectLater(api.createTree('alice', 'budget', 'commit1', []), throwsArgumentError);
      expect(github.calls, isEmpty);
    });

    test('createCommit sends the message, the tree and the parent', () async {
      final r = recording(status: 201, body: '{"sha": "commit2"}');

      final sha = await bare(r.client).createCommit('alice', 'budget', 'FlatPlan sync: 2 files', 'tree1', 'commit1');

      expect(sha, 'commit2');
      final request = r.requests.single;
      expect(request.method, 'POST');
      expect(request.url.path, '/repos/alice/budget/git/commits');
      expect(jsonDecode(request.body), {
        'message': 'FlatPlan sync: 2 files',
        'tree': 'tree1',
        'parents': ['commit1'],
      });
    });

    test('moveBranch always sends force false', () async {
      final r = recording();

      await bare(r.client).moveBranch('alice', 'budget', 'main', 'commit2');

      final request = r.requests.single;
      expect(request.method, 'PATCH');
      expect(request.url.path, '/repos/alice/budget/git/refs/heads/main');
      expect(jsonDecode(request.body), {'sha': 'commit2', 'force': false});
    });

    test('createFile sends base64 content and the branch, and returns the commit', () async {
      final r = recording(status: 201, body: '{"content": {"sha": "b"}, "commit": {"sha": "commit3"}}');

      final sha = await bare(
        r.client,
      ).createFile('alice', 'budget', 'main', 'budget/a b.yaml', 'FlatPlan sync: 1 file', 'Café\n');

      expect(sha, 'commit3');
      final request = r.requests.single;
      expect(request.method, 'PUT');
      expect(request.url.path, '/repos/alice/budget/contents/budget/a%20b.yaml');
      expect(jsonDecode(request.body), {
        'message': 'FlatPlan sync: 1 file',
        'content': base64.encode(utf8.encode('Café\n')),
        'branch': 'main',
      });
    });

    test('a tree, a commit and a branch move make one commit on the head', () async {
      final old = github.addCommit('main', {'budget/a.yaml': 'a', 'budget/b.yaml': 'b'});

      final tree = await api.createTree('alice', 'budget', old, [
        const TreeChange.put('budget/a.yaml', 'a2'),
        const TreeChange.put('budget/c.yaml', 'c'),
        const TreeChange.delete('budget/b.yaml'),
      ]);
      final commit = await api.createCommit('alice', 'budget', 'FlatPlan sync: 3 files', tree, old);
      expect(github.head('main'), old, reason: 'nothing moves before the branch does');
      await api.moveBranch('alice', 'budget', 'main', commit);

      expect(github.head('main'), commit);
      expect(github.commits[commit]!.parent, old);
      expect(github.commits[commit]!.tree, {'budget/a.yaml': 'a2', 'budget/c.yaml': 'c'});
      expect(github.commitMessages, ['FlatPlan sync: 3 files']);
      expect(await api.head('alice', 'budget', 'main'), commit);
    });
  });

  group('probeWriteAccess', () {
    test('maps 201, 403 and 409', () async {
      for (final (status, expected) in [
        (201, WriteAccess.granted),
        (403, WriteAccess.denied),
        (409, WriteAccess.unknown),
        (404, WriteAccess.unknown),
        (500, WriteAccess.unknown),
      ]) {
        final r = recording(status: status, body: '{"message": "answer $status"}');

        final access = await bare(r.client).probeWriteAccess('alice', 'budget');

        expect(access, expected, reason: '$status');
        final request = r.requests.single;
        expect(request.method, 'POST');
        expect(request.url.path, '/repos/alice/budget/git/blobs');
        expect(jsonDecode(request.body), {'content': '', 'encoding': 'utf-8'});
      }
    });

    test('a redirect says nothing either', () async {
      for (final status in [301, 307]) {
        final r = recording(status: status, body: '', headers: {'location': '/repositories/7/git/blobs'});

        expect(await bare(r.client).probeWriteAccess('alice', 'budget'), WriteAccess.unknown, reason: '$status');
      }
    });

    test('lets auth and connection failures through', () async {
      await expectLater(
        apiFor(github, token: 'wrong').probeWriteAccess('alice', 'budget'),
        throwsA(isA<RemoteAuthRejected>()),
      );

      github.failWith['POST /repos/'] = (403, 'You have exceeded a secondary rate limit.');
      await expectLater(api.probeWriteAccess('alice', 'budget'), throwsUnreachable(rateLimited));

      github.failWith.clear();
      github.throwOnRequest[''] = const SocketException('connection refused');
      await expectLater(api.probeWriteAccess('alice', 'budget'), throwsUnreachable());
    });

    test('makes no commit and moves no branch', () async {
      final head = github.addCommit('main', {'a.yaml': 'a'});

      expect(await api.probeWriteAccess('alice', 'budget'), WriteAccess.granted);

      expect(github.commitMessages, isEmpty);
      expect(github.head('main'), head);
      expect(github.commits, hasLength(1));
    });

    test('a read-only token is denied and an empty repository is unknown', () async {
      expect(await apiFor(github, token: github.readOnlyToken).probeWriteAccess('alice', 'budget'), WriteAccess.denied);
      expect(await api.probeWriteAccess('alice', 'budget'), WriteAccess.unknown);
    });
  });

  test('reads the token expiry and scopes from the headers', () async {
    const header = '2027-01-09 23:00:00 UTC';
    // The local calendar date of that instant, the date GitHub's form showed.
    final local = DateTime.utc(2027, 1, 9, 23).toLocal();
    final expected = DateTime(local.year, local.month, local.day);
    expect(api.tokenExpiresAt, isNull);
    expect(api.oauthScopes, isNull);

    github
      ..tokenExpiration = header
      ..classicScopes = 'repo, gist';
    await api.repo('alice', 'budget');
    expect(api.tokenExpiresAt, expected);
    expect(api.oauthScopes, ['repo', 'gist']);

    // A refused call keeps the expiry of the last good answer.
    await expectLater(api.readFile('alice', 'budget', 'main', 'a.yaml'), throwsApi(404));
    expect(api.tokenExpiresAt, expected);

    github.classicScopes = '';
    await api.repo('alice', 'budget');
    expect(api.oauthScopes, isEmpty);

    github
      ..tokenExpiration = null
      ..classicScopes = null;
    await api.repo('alice', 'budget');
    expect(api.tokenExpiresAt, isNull);
    expect(api.oauthScopes, isNull);
  });

  test('a header that is not a date gives no expiry', () async {
    final r = recording(body: repoJson, headers: {'github-authentication-token-expiration': 'next Tuesday'});
    final client = bare(r.client);

    await client.repo('alice', 'budget');

    expect(client.tokenExpiresAt, isNull);
  });

  group('maps every status', () {
    test('a socket error becomes RemoteUnreachable', () async {
      github.throwOnRequest['GET /repos/'] = const SocketException('connection refused');
      await expectLater(api.repo('alice', 'budget'), throwsUnreachable());
    });

    test('a ClientException becomes RemoteUnreachable', () async {
      github.throwOnRequest['GET /repos/'] = http.ClientException('connection reset');
      await expectLater(api.repo('alice', 'budget'), throwsUnreachable());
    });

    test('a handshake failure becomes RemoteUnreachable', () async {
      github.throwOnRequest[''] = const HandshakeException('bad cert');
      await expectLater(api.repo('alice', 'budget'), throwsUnreachable());
    });

    test('a 10 ms timeout becomes RemoteUnreachable', () async {
      final slow = GitHubApi(
        client: MockClient((_) => Completer<http.Response>().future),
        token: 't',
        baseUrl: FakeGitHub.baseUrl,
        timeout: const Duration(milliseconds: 10),
      );
      await expectLater(slow.repo('alice', 'budget'), throwsUnreachable());
    });

    for (final status in [502, 503, 504]) {
      test('$status becomes RemoteUnreachable', () async {
        github.failWith['GET /repos/'] = (status, 'Bad gateway');
        await expectLater(api.repo('alice', 'budget'), throwsUnreachable());
      });
    }

    for (final (name, status, headers, body) in <(String, int, Map<String, String>, String)>[
      ('429', 429, {}, '{"message": "Too many requests"}'),
      ('403 with no requests left', 403, {'x-ratelimit-remaining': '0'}, '{"message": "Forbidden"}'),
      ('403 naming the rate limit', 403, {}, '{"message": "API rate limit exceeded for user ID 1."}'),
      (
        '403 naming a secondary rate limit in capitals',
        403,
        {},
        '{"message": "You have exceeded a SECONDARY RATE LIMIT."}',
      ),
    ]) {
      test('$name asks to slow down', () async {
        final r = recording(status: status, body: body, headers: headers);
        await expectLater(bare(r.client).repo('alice', 'budget'), throwsUnreachable(rateLimited));
      });
    }

    test('a 403 that is not a rate limit is an ordinary refusal', () async {
      final r = recording(
        status: 403,
        body: '{"message": "Resource not accessible by personal access token"}',
        headers: {'x-ratelimit-remaining': '4999'},
      );
      await expectLater(
        bare(r.client).repo('alice', 'budget'),
        throwsApi(403, 'Resource not accessible by personal access token'),
      );
    });

    test('a 401 names the provider', () async {
      await expectLater(
        apiFor(github, token: 'wrong').repo('alice', 'budget'),
        throwsA(isA<RemoteAuthRejected>()
            .having((e) => e.provider, 'provider', RemoteProvider.github)
            .having((e) => e.reason, 'reason', isNull)),
      );
    });

    test('the unreachable problems carry the host and the facts, not a sentence', () async {
      final host = Uri.parse(FakeGitHub.baseUrl).host;

      github.failWith['GET /repos/'] = (503, 'Bad gateway');
      await expectLater(
        api.repo('alice', 'budget'),
        throwsA(isA<RemoteUnreachable>()
            .having((e) => e.reason, 'reason', UnreachableReason.busy)
            .having((e) => e.host, 'host', host)
            .having((e) => e.status, 'status', 503)),
      );

      final limited = recording(status: 429, body: '{"message": "Too many requests"}');
      await expectLater(
        bare(limited.client).repo('alice', 'budget'),
        throwsA(isA<RemoteUnreachable>()
            .having((e) => e.reason, 'reason', UnreachableReason.rateLimited)
            .having((e) => e.host, 'host', host)),
      );
    });

    test('401 becomes RemoteAuthRejected', () async {
      await expectLater(
        apiFor(github, token: 'wrong').repo('alice', 'budget'),
        throwsA(
          isA<RemoteAuthRejected>().having(
            (e) => syncProblemText(enL10n, e),
            'text',
            'GitHub rejected the token. Replace it in the vault settings.',
          ),
        ),
      );
    });

    test('a renamed repository becomes RemoteRedirected with the Location', () async {
      github
        ..repoId = 7
        ..renamedTo = 'alice/money';

      await expectLater(
        api.readFile('alice', 'budget', 'main', 'budget'),
        throwsA(
          isA<RemoteRedirected>()
              .having((e) => e.provider, 'provider', RemoteProvider.github)
              .having((e) => e.status, 'status', 301)
              .having((e) => e.location, 'location', 'https://api.github.test/repositories/7/contents/budget'),
        ),
      );
      await expectLater(
        api.createFile('alice', 'budget', 'main', 'budget', 'm', 'x'),
        throwsA(
          isA<RemoteRedirected>()
              .having((e) => e.status, 'status', 307)
              .having((e) => e.location, 'location', 'https://api.github.test/repositories/7/contents/budget'),
        ),
      );
      await expectLater(api.moveBranch('alice', 'budget', 'main', 'c'), throwsA(isA<RemoteRedirected>()));
      expect(github.calls, hasLength(3), reason: 'no redirect was followed');
    });

    test('a redirect reads as where GitHub sent the request, and is not "Needs attention"', () async {
      final r = recording(status: 301, body: '', headers: {'location': '/repositories/7'});
      await expectLater(
        bare(r.client).repo('alice', 'budget'),
        throwsA(
          isA<RemoteRedirected>()
              .having(
                (e) => syncProblemText(enL10n, e),
                'text',
                'GitHub redirects to https://api.github.test/repositories/7.',
              )
              .having((e) => e.needsAttention, 'needsAttention', isFalse),
        ),
      );
    });

    test('a relative Location is resolved against the request', () async {
      final r = recording(status: 301, body: '', headers: {'location': '/repositories/7/contents/budget'});
      await expectLater(
        bare(r.client).repo('alice', 'budget'),
        throwsA(
          isA<RemoteRedirected>().having(
            (e) => e.location,
            'location',
            'https://api.github.test/repositories/7/contents/budget',
          ),
        ),
      );
    });

    test('any 3xx without a Location still becomes RemoteRedirected', () async {
      for (final status in [301, 302, 307, 308]) {
        final r = recording(status: status, body: '');
        await expectLater(
          bare(r.client).repo('alice', 'budget'),
          throwsA(
            isA<RemoteRedirected>()
                .having((e) => e.status, 'status', status)
                .having((e) => e.location, 'location', isNull)
                .having(
                  (e) => syncProblemText(enL10n, e),
                  'text',
                  'GitHub answered HTTP $status without saying where to.',
                ),
          ),
        );
      }
    });

    test('404 becomes RemoteRequestFailed', () async {
      await expectLater(api.repo('alice', 'nope'), throwsApi(404, 'Not Found'));
    });

    test('the message is the JSON message, or the status line', () async {
      for (final (status, body, message) in [
        (409, '{"message": "Git Repository is empty."}', 'Git Repository is empty.'),
        (422, '{"message": ""}', 'HTTP 422'),
        (404, '{"errors": ["x"]}', 'HTTP 404'),
        (422, '{"message": {"nested": true}}', 'HTTP 422'),
        (500, 'Internal Server Error', 'HTTP 500'),
        (500, '', 'HTTP 500'),
      ]) {
        final r = recording(status: status, body: body);
        await expectLater(bare(r.client).repo('alice', 'budget'), throwsApi(status, message), reason: body);
      }
    });

    test('an error without a message carries no detail, one with a message carries it as it came', () async {
      for (final (body, detail) in [
        ('{"message": "Git Repository is empty."}', 'Git Repository is empty.'),
        ('{"message": ""}', null),
        ('{"errors": ["x"]}', null),
        ('{"message": {"nested": true}}', null),
        ('Internal Server Error', null),
        ('', null),
      ]) {
        final r = recording(status: 409, body: body);
        await expectLater(
          bare(r.client).repo('alice', 'budget'),
          throwsA(isA<RemoteRequestFailed>().having((e) => e.detail, 'detail', detail)),
          reason: body,
        );
      }
    });

    test('a malformed 2xx becomes RemoteUnexpectedAnswer', () async {
      final cases = <(int, String, Future<Object?> Function(GitHubApi))>[
        (200, '<html>Sign in</html>', (a) => a.repo('alice', 'budget')),
        (200, '', (a) => a.repo('alice', 'budget')),
        (200, '[]', (a) => a.repo('alice', 'budget')),
        (200, '{"id": "x"}', (a) => a.repoById(1)),
        (200, '{}', (a) => a.listRepos()),
        (200, '[{"id": "x"}]', (a) => a.listRepos()),
        (200, '[]', (a) => a.head('alice', 'budget', 'main')),
        (200, '{"object": {}}', (a) => a.head('alice', 'budget', 'main')),
        (200, '{"tree": "nope", "truncated": false}', (a) => a.folderTree('alice', 'budget', 'c1', 'budget')),
        (200, '{"tree": []}', (a) => a.folderTree('alice', 'budget', 'c1', '')),
        (
          200,
          '{"content": "%%%", "encoding": "base64", "sha": "a"}',
          (a) => a.readFile('alice', 'budget', 'main', 'a'),
        ),
        (
          200,
          '{"content": "/w==", "encoding": "base64", "sha": "a"}',
          (a) => a.readFile('alice', 'budget', 'main', 'a'),
        ),
        (200, '[]', (a) => a.readFile('alice', 'budget', 'main', 'a')),
        (200, '[{"name": 1}]', (a) => a.branches('alice', 'budget')),
        (201, '{}', (a) => a.createTree('alice', 'budget', 'c1', [const TreeChange.delete('a')])),
        (201, '[]', (a) => a.createCommit('alice', 'budget', 'm', 't', 'p')),
        (201, '{"commit": 1}', (a) => a.createFile('alice', 'budget', 'main', 'a', 'm', 'x')),
      ];
      for (final (status, body, call) in cases) {
        final r = recording(status: status, body: body);
        await expectLater(call(bare(r.client)), throwsUnexpectedAnswer(), reason: '$status $body');
      }
    });

    test('a content encoding other than base64 is RemoteUnexpectedAnswer naming it', () async {
      final r = recording(body: '{"content": "abc", "encoding": "hex", "sha": "a"}');

      await expectLater(
        bare(r.client).readFile('alice', 'budget', 'main', 'a'),
        throwsA(
          isA<RemoteUnexpectedAnswer>()
              .having((e) => e.provider, 'provider', RemoteProvider.github)
              .having((e) => e.detail, 'detail', 'unsupported content encoding "hex"')
              .having(
                (e) => syncProblemText(enL10n, e),
                'text',
                'Unexpected answer from GitHub: unsupported content encoding "hex"',
              ),
        ),
      );
    });
  });

  group('FakeGitHub reproduces github.com', () {
    test('an empty repository answers 409 to git requests, 404 to contents and [] to branches', () async {
      expect(await api.branches('alice', 'budget'), isEmpty);
      expect(await api.head('alice', 'budget', 'main'), isNull);
      await expectLater(api.folderTree('alice', 'budget', 'c1', ''), throwsApi(409, 'Git Repository is empty.'));
      await expectLater(
        api.createTree('alice', 'budget', 'c1', [const TreeChange.put('a', 'x')]),
        throwsApi(409, 'Git Repository is empty.'),
      );
      await expectLater(
        api.createCommit('alice', 'budget', 'm', 't', 'c1'),
        throwsApi(409, 'Git Repository is empty.'),
      );
      await expectLater(api.moveBranch('alice', 'budget', 'main', 'c1'), throwsApi(409, 'Git Repository is empty.'));
      await expectLater(api.readFile('alice', 'budget', 'main', 'a.yaml'), throwsApi(404, 'This repository is empty.'));
    });

    test('a stale branch move is 422 not a fast forward, and the branch keeps the other commit', () async {
      final old = github.addCommit('main', {'a.yaml': '1'});
      final tree = await api.createTree('alice', 'budget', old, [const TreeChange.put('b.yaml', '2')]);
      final mine = await api.createCommit('alice', 'budget', 'mine', tree, old);
      final theirs = github.addCommit('main', {'c.yaml': '3'});

      await expectLater(
        api.moveBranch('alice', 'budget', 'main', mine),
        throwsApi(422, 'Update is not a fast forward'),
      );

      expect(github.head('main'), theirs);
    });

    test('a branch moves to a commit built on its head, and to the one it already has', () async {
      final old = github.addCommit('main', {'a.yaml': '1'});
      final tree = await api.createTree('alice', 'budget', old, [const TreeChange.put('b.yaml', '2')]);
      final mine = await api.createCommit('alice', 'budget', 'mine', tree, old);

      await api.moveBranch('alice', 'budget', 'main', mine);
      await api.moveBranch('alice', 'budget', 'main', mine);

      expect(github.head('main'), mine);
    });

    test('a branch move without force false is refused loudly and moves nothing', () async {
      final old = github.addCommit('main', {'a.yaml': '1'});
      final tree = await api.createTree('alice', 'budget', old, [const TreeChange.put('b.yaml', '2')]);
      final mine = await api.createCommit('alice', 'budget', 'mine', tree, old);
      final url = Uri.parse('${FakeGitHub.baseUrl}/repos/alice/budget/git/refs/heads/main');
      final headers = {'authorization': 'Bearer ${github.validToken}'};

      for (final body in [
        {'sha': mine, 'force': true},
        {'sha': mine},
      ]) {
        await expectLater(github.client.patch(url, headers: headers, body: jsonEncode(body)), throwsStateError);
      }

      expect(github.head('main'), old);
    });

    test('fileModes lists executables, symlinks and submodules with their mode and type', () async {
      final commit = github.addCommit('main', {
        'budget/a.yaml': 'a',
        'budget/run.sh': 'x',
        'budget/link.yaml': 'a.yaml',
        'budget/module': 'c0ffee',
        'budget/sub/b.yaml': 'b',
      });
      github.fileModes
        ..['budget/run.sh'] = '100755'
        ..['budget/link.yaml'] = '120000'
        ..['budget/module'] = '160000';

      final tree = await api.folderTree('alice', 'budget', commit, 'budget');

      expect(
        {for (final e in tree.entries) e.name: (e.mode, e.type)},
        {
          'a.yaml': ('100644', 'blob'),
          'link.yaml': ('120000', 'blob'),
          'module': ('160000', 'commit'),
          'run.sh': ('100755', 'blob'),
          'sub': ('040000', 'tree'),
        },
      );
    });

    test('moving a missing branch is 422 reference does not exist', () async {
      final old = github.addCommit('main', {'a.yaml': '1'});

      await expectLater(api.moveBranch('alice', 'budget', 'nope', old), throwsApi(422, 'Reference does not exist'));
    });

    test('a tree with nothing left is 404 Not Found, and a commit may name the empty tree unmade', () async {
      final old = github.addCommit('main', {'a.yaml': '1'});

      await expectLater(api.createTree('alice', 'budget', old, [const TreeChange.delete('a.yaml')]), throwsApi(404));

      final commit = await api.createCommit('alice', 'budget', 'empty', gitEmptyTreeSha, old);
      await api.moveBranch('alice', 'budget', 'main', commit);

      expect(github.head('main'), commit);
      expect(github.commits[commit]!.tree, isEmpty);
      expect(github.commits[commit]!.parent, old);
    });

    test('a tree that deletes a missing path is 422 GitRPC::BadObjectState', () async {
      final old = github.addCommit('main', {'a.yaml': '1'});

      await expectLater(
        api.createTree('alice', 'budget', old, [const TreeChange.delete('missing.yaml')]),
        throwsApi(422, 'GitRPC::BadObjectState'),
      );
    });

    test('an empty tree list is 422 Invalid tree info, which is why createTree never sends one', () async {
      github.addCommit('main', {'a.yaml': '1'});

      final response = await github.client.post(
        Uri.parse('${FakeGitHub.baseUrl}/repos/alice/budget/git/trees'),
        headers: {'authorization': 'Bearer ${github.validToken}'},
        body: jsonEncode({'tree': <Object>[]}),
      );

      expect(response.statusCode, 422);
      expect(jsonDecode(response.body), containsPair('message', 'Invalid tree info'));
    });

    test('createFile on an empty repository creates the branch with a parentless commit', () async {
      final sha = await api.createFile('alice', 'budget', 'main', 'budget/a.yaml', 'FlatPlan sync: 1 file', 'a: 1\n');

      expect(github.head('main'), sha);
      expect(github.commits[sha]!.parent, isNull);
      expect(github.fileOn('main', 'budget/a.yaml'), 'a: 1\n');
      expect(github.commitMessages, ['FlatPlan sync: 1 file']);
      expect(await api.head('alice', 'budget', 'main'), sha);
    });

    test('createFile on an existing branch commits on top of its head', () async {
      final old = github.addCommit('main', {'budget/a.yaml': 'a'});

      final sha = await api.createFile('alice', 'budget', 'main', 'budget/b.yaml', 'm', 'b');

      expect(github.commits[sha]!.parent, old);
      expect(github.commits[sha]!.tree, {'budget/a.yaml': 'a', 'budget/b.yaml': 'b'});
      expect(github.head('main'), sha);
    });

    test('createFile on an existing path is 422 sha was not supplied', () async {
      github.addCommit('main', {'a.yaml': 'a'});

      await expectLater(
        api.createFile('alice', 'budget', 'main', 'a.yaml', 'm', 'b'),
        throwsApi(422, 'Invalid request.\n\n"sha" wasn\'t supplied.'),
      );
      expect(github.fileOn('main', 'a.yaml'), 'a');
    });

    test('createFile on a missing branch of a repository with branches is 404', () async {
      github.addCommit('main', {'a.yaml': 'a'});

      await expectLater(
        api.createFile('alice', 'budget', 'dev', 'b.yaml', 'm', 'b'),
        throwsApi(404, 'Branch dev not found'),
      );
    });

    test('an archived repository reads normally and answers every write with 404', () async {
      final old = github.addCommit('main', {'a.yaml': 'a'});
      github.archived = true;

      expect((await api.repo('alice', 'budget')).archived, isTrue);
      expect((await api.readFile('alice', 'budget', 'main', 'a.yaml')).content, 'a');
      await expectLater(
        api.createTree('alice', 'budget', old, [const TreeChange.put('b', 'b')]),
        throwsApi(404, 'Not Found'),
      );
      await expectLater(api.moveBranch('alice', 'budget', 'main', old), throwsApi(404, 'Not Found'));
      await expectLater(api.createFile('alice', 'budget', 'main', 'b', 'm', 'b'), throwsApi(404, 'Not Found'));
      expect(await api.probeWriteAccess('alice', 'budget'), WriteAccess.unknown);
    });

    test('a read-only token reads, sees push true and is refused every write with 403', () async {
      final old = github.addCommit('main', {'a.yaml': 'a'});
      final readOnly = apiFor(github, token: github.readOnlyToken);

      expect((await readOnly.repo('alice', 'budget')).canPush, isTrue);
      expect((await readOnly.readFile('alice', 'budget', 'main', 'a.yaml')).content, 'a');
      const refused = 'Resource not accessible by personal access token';
      await expectLater(
        readOnly.createTree('alice', 'budget', old, [const TreeChange.put('b', 'b')]),
        throwsApi(403, refused),
      );
      await expectLater(readOnly.moveBranch('alice', 'budget', 'main', old), throwsApi(403, refused));
      await expectLater(readOnly.createFile('alice', 'budget', 'main', 'b', 'm', 'b'), throwsApi(403, refused));
    });

    test('a renamed repository answers at its new name and by id', () async {
      github.renamedTo = 'alice/money';

      expect((await api.repoById(42)).fullName, 'alice/money');
      expect((await api.repo('alice', 'money')).id, 42);
      await expectLater(api.repo('alice', 'budget'), throwsA(isA<RemoteRedirected>()));
      expect((await api.listRepos()).single.fullName, 'alice/money');
    });

    test('a repository recreated at the old path has a new id and is empty', () async {
      github.addCommit('main', {'a.yaml': 'a'});
      github.recreatedId = 99;

      final repo = await api.repo('alice', 'budget');

      expect(repo.id, 99);
      await expectLater(api.repoById(42), throwsApi(404));
      expect(await api.head('alice', 'budget', 'main'), isNull);
      expect(await api.branches('alice', 'budget'), isEmpty);

      await api.createFile('alice', 'budget', 'main', 'b.yaml', 'm', 'b');

      expect(github.fileOn('main', 'b.yaml'), isNull, reason: 'the original repository is untouched');
      expect(github.commitMessages, isEmpty);
    });

    test('other repositories are found by name, ignoring case, and by id', () async {
      github.otherRepos.add(FakeGitHub.repoEntry(id: 7, fullName: 'bob/Shared', private: false));

      expect((await api.repo('BOB', 'shared')).id, 7);
      expect((await api.repoById(7)).fullName, 'bob/Shared');
      expect(await api.head('bob', 'Shared', 'main'), isNull);
      await expectLater(api.repo('bob', 'nope'), throwsApi(404));
    });

    test('truncateTrees cuts the listing short and says so', () async {
      final commit = github.addCommit('main', {'budget/a.yaml': 'a', 'budget/b.yaml': 'b'});
      github.truncateTrees = true;

      final tree = await api.folderTree('alice', 'budget', commit, 'budget');

      expect(tree.truncated, isTrue);
      expect(tree.entries, hasLength(1));
    });

    test('beforeMoveBranch runs before the move is checked', () async {
      final old = github.addCommit('main', {'a.yaml': '1'});
      final tree = await api.createTree('alice', 'budget', old, [const TreeChange.put('b.yaml', '2')]);
      final mine = await api.createCommit('alice', 'budget', 'mine', tree, old);
      github.beforeMoveBranch = () => github.addCommit('main', {'c.yaml': '3'});

      await expectLater(
        api.moveBranch('alice', 'budget', 'main', mine),
        throwsApi(422, 'Update is not a fast forward'),
      );

      expect(github.fileOn('main', 'c.yaml'), '3');
      expect(github.fileOn('main', 'b.yaml'), isNull);
    });

    test('beforeCreateFile runs before the file is placed', () async {
      github.beforeCreateFile = () => github.addCommit('main', {'theirs.yaml': 'theirs'});

      final sha = await api.createFile('alice', 'budget', 'main', 'mine.yaml', 'm', 'mine');

      expect(github.commits[sha]!.tree, {'theirs.yaml': 'theirs', 'mine.yaml': 'mine'});
      expect(github.commits[sha]!.parent, isNotNull);
    });

    test('failWith matches a path or a METHOD path prefix', () async {
      github.addCommit('main', {'a.yaml': 'a'});
      github.failWith['PATCH /repos/alice/budget/git/refs/'] = (403, 'Protected branch update failed');

      expect((await api.readFile('alice', 'budget', 'main', 'a.yaml')).content, 'a');
      await expectLater(
        api.moveBranch('alice', 'budget', 'main', github.head('main')!),
        throwsApi(403, 'Protected branch update failed'),
      );

      github.failWith['/repos/alice/budget/contents/'] = (503, 'Unavailable');
      await expectLater(api.readFile('alice', 'budget', 'main', 'a.yaml'), throwsUnreachable());
    });

    test('throwOnRequest throws before the token is looked at, and the call is still recorded', () async {
      github.throwOnRequest['PATCH /repos/'] = const SocketException('connection reset');
      final old = github.addCommit('main', {'a.yaml': 'a'});

      expect((await api.repo('alice', 'budget')).id, 42);
      await expectLater(apiFor(github, token: 'wrong').moveBranch('alice', 'budget', 'main', old), throwsUnreachable());

      expect(github.calls.last, 'PATCH /repos/alice/budget/git/refs/heads/main');
    });

    test('a bad token is 401 Bad credentials', () async {
      final r = await github.client.get(
        Uri.parse('${FakeGitHub.baseUrl}/user/repos'),
        headers: {'authorization': 'Bearer wrong'},
      );

      expect(r.statusCode, 401);
      expect(jsonDecode(r.body), containsPair('message', 'Bad credentials'));
    });
  });
}
