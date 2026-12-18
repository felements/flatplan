import 'dart:async';
import 'dart:convert';
import 'dart:io' show HandshakeException, SocketException;

import 'package:flatplan/src/components/sync_texts.dart';
import 'package:flatplan/src/sync/git_host/git_blob.dart';
import 'package:flatplan/src/sync/gitea/gitea_api.dart';
import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../helpers/localized_app.dart';
import 'fake_gitea.dart';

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

FileChange create(String path) => FileChange(operation: 'create', path: path, content: 'new');

/// A [RemoteRequestFailed] of Gitea / Forgejo with [status], which the view
/// words as [text] (the server's own message, or the status line without
/// one).
Matcher throwsApi(int status, [Object? text]) => throwsA(
  isA<RemoteRequestFailed>()
      .having((e) => e.provider, 'provider', RemoteProvider.gitea)
      .having((e) => e.status, 'status', status)
      .having((e) => syncProblemText(enL10n, e), 'text', text ?? anything),
);

/// A [RemoteRedirected] of Gitea / Forgejo with [status] and [location].
Matcher throwsRedirect(int status, Object? location, [Object? text]) => throwsA(
  isA<RemoteRedirected>()
      .having((e) => e.provider, 'provider', RemoteProvider.gitea)
      .having((e) => e.status, 'status', status)
      .having((e) => e.location, 'location', location)
      .having((e) => syncProblemText(enL10n, e), 'text', text ?? anything),
);

/// A [RemoteUnexpectedAnswer] of Gitea / Forgejo whose carried detail (what
/// the parser reported) satisfies [detail] and is put into the sentence as it
/// came.
Matcher throwsUnexpectedAnswer(Object? detail) => throwsA(
  isA<RemoteUnexpectedAnswer>()
      .having((e) => e.provider, 'provider', RemoteProvider.gitea)
      .having((e) => e.detail, 'detail', allOf(isNotEmpty, detail))
      .having(
        (e) => syncProblemText(enL10n, e) == 'Unexpected answer from the server: ${e.detail}',
        'reads as the sentence with its detail in it',
        isTrue,
      ),
);

void main() {
  late FakeGitea gitea;
  late GiteaApi api;

  GiteaApi apiFor(
    FakeGitea server, {
    String? token,
    Duration timeout = const Duration(seconds: 30),
    CertificateRejected? Function()? takeRejectedCertificate,
  }) => GiteaApi(
    client: server.client,
    baseUrl: FakeGitea.baseUrl,
    token: token ?? server.validToken,
    timeout: timeout,
    takeRejectedCertificate: takeRejectedCertificate,
  );

  setUp(() {
    gitea = FakeGitea();
    api = apiFor(gitea);
  });

  test('sends the token and JSON accept headers', () async {
    final r = recording(body: '{"version": "28.4.0"}');
    await GiteaApi(client: r.client, baseUrl: FakeGitea.baseUrl, token: 'gitea-secret').version();

    final headers = r.requests.single.headers;
    expect(headers['authorization'], 'token gitea-secret');
    expect(headers['accept'], 'application/json');
  });

  test('does not follow redirects', () async {
    final r = recording(body: '{"version": "28.4.0"}');
    await GiteaApi(client: r.client, baseUrl: FakeGitea.baseUrl, token: 't').version();

    expect(r.requests.single.followRedirects, isFalse);
  });

  test('builds URLs under a path prefix', () async {
    final r = recording(body: '{"version": "28.4.0"}');
    final version = await GiteaApi(client: r.client, baseUrl: 'https://example.com/git', token: 't').version();

    expect(version, '28.4.0');
    expect(r.requests.single.url.toString(), 'https://example.com/git/api/v1/version');
  });

  test('encodes each path segment and keeps the slashes', () async {
    gitea.files['budget/2026-09-september.yaml'] = 'id: p1\n';
    gitea.files['мой бюджет/a b.yaml'] = 'id: p2\n';

    expect((await api.readFile('alice', 'budget', 'main', 'budget/2026-09-september.yaml')).content, 'id: p1\n');
    expect((await api.readFile('alice', 'budget', 'main', 'мой бюджет/a b.yaml')).content, 'id: p2\n');

    expect(gitea.calls, [
      'GET /api/v1/repos/alice/budget/contents/budget/2026-09-september.yaml?ref=main',
      'GET /api/v1/repos/alice/budget/contents/'
          '%D0%BC%D0%BE%D0%B9%20%D0%B1%D1%8E%D0%B4%D0%B6%D0%B5%D1%82/a%20b.yaml?ref=main',
    ]);
  });

  test('lists the root without a trailing segment', () async {
    gitea.files['README.md'] = 'hi';
    gitea.files['budget/2026-09-september.yaml'] = 'id: p1\n';

    final entries = await api.list('alice', 'budget', 'main', '');

    final call = Uri.parse('${FakeGitea.baseUrl}${gitea.calls.single.substring('GET '.length)}');
    expect(call.path, '/api/v1/repos/alice/budget/contents');
    expect(call.query, 'ref=main');
    expect([for (final e in entries) '${e.type} ${e.path}'], ['file README.md', 'dir budget']);
    expect(entries.first.isFile, isTrue);
    expect(entries.first.sha, gitBlobSha('hi'));
    expect(entries.last.isFile, isFalse);
  });

  test('a listing that is an object names the folder as a file', () async {
    gitea.files['budget'] = 'not a folder';

    await expectLater(
      api.list('alice', 'budget', 'main', 'budget'),
      throwsA(isA<RemoteNotAFolder>()
          .having((e) => e.path, 'path', 'budget')
          .having((e) => syncProblemText(enL10n, e), 'text', "'budget' is a file, not a folder.")),
    );
  });

  test('readFile decodes base64 with line breaks and multi-byte UTF-8', () async {
    const content = 'note: Café – 5 €\n';
    final sha = gitBlobSha(content);
    final encoded = base64.encode(utf8.encode(content));
    final wrapped = '${encoded.substring(0, 12)}\n${encoded.substring(12)}\n';
    final r = recording(body: jsonEncode({'type': 'file', 'encoding': 'base64', 'content': wrapped, 'sha': sha}));

    final file = await GiteaApi(client: r.client, baseUrl: FakeGitea.baseUrl, token: 't')
        .readFile('alice', 'budget', 'main', 'budget/a.yaml');

    expect(file.content, content);
    expect(file.sha, sha);
  });

  test('searchRepos with an empty query asks for private repositories only', () async {
    gitea.otherRepos.add(FakeGitea.repoEntry(id: 7, fullName: 'bob/shared', private: false));

    final repos = await api.searchRepos('');

    expect(repos.map((r) => r.fullName), ['alice/budget']);
    final query = Uri.parse(gitea.calls.single.substring('GET '.length)).queryParameters;
    expect(query, {'q': '', 'limit': '50', 'sort': 'updated', 'order': 'desc', 'is_private': 'true'});
  });

  test('searchRepos with a query merges private and public results without duplicates', () async {
    gitea.otherRepos
      ..add(FakeGitea.repoEntry(id: 7, fullName: 'bob/budget-shared', private: false))
      ..add(FakeGitea.repoEntry(id: 8, fullName: 'alice/budget-old'));

    final repos = await api.searchRepos('budget');

    expect(repos.map((r) => r.id), [42, 8, 7]);
    expect(gitea.calls, hasLength(2));
    expect(gitea.calls.first, contains('is_private=true'));
    expect(gitea.calls.last, isNot(contains('is_private')));
    expect(gitea.calls.last, contains('q=budget'));
  });

  test('searchRepos drops repositories it cannot push to and archived ones', () async {
    gitea.otherRepos
      ..add(FakeGitea.repoEntry(id: 7, fullName: 'alice/read-only', canPush: false))
      ..add(FakeGitea.repoEntry(id: 8, fullName: 'alice/archived', archived: true))
      ..add(FakeGitea.repoEntry(id: 9, fullName: 'alice/notes', empty: true, defaultBranch: 'trunk'));

    final repos = await api.searchRepos('');

    expect(repos.map((r) => r.fullName), ['alice/budget', 'alice/notes']);
    final notes = repos.last;
    expect(notes.owner, 'alice');
    expect(notes.name, 'notes');
    expect(notes.empty, isTrue);
    expect(notes.defaultBranch, 'trunk');
    expect(notes.canPush, isTrue);
    expect(notes.archived, isFalse);
  });

  test('branches treats null as none and follows pages', () async {
    gitea.empty = true;
    expect(await api.branches('alice', 'budget'), isEmpty);
    expect(gitea.calls.single, 'GET /api/v1/repos/alice/budget/branches?page=1&limit=50');

    gitea
      ..empty = false
      ..calls.clear()
      ..branches.clear()
      ..branches.addAll([for (var i = 0; i < 120; i++) 'b$i']);

    expect(await api.branches('alice', 'budget'), [for (var i = 0; i < 120; i++) 'b$i']);
    expect(gitea.calls, [
      for (var page = 1; page <= 4; page++) 'GET /api/v1/repos/alice/budget/branches?page=$page&limit=50',
    ]);
  });

  test('branches reads until an empty page when the server caps the page size', () async {
    // `[api] MAX_RESPONSE_ITEMS` below the 50 asked for shortens every page.
    gitea
      ..maxResponseItems = 30
      ..branches.clear()
      ..branches.addAll([for (var i = 0; i < 70; i++) 'b$i']);

    expect(await api.branches('alice', 'budget'), [for (var i = 0; i < 70; i++) 'b$i']);
    expect(gitea.calls, [
      for (var page = 1; page <= 4; page++) 'GET /api/v1/repos/alice/budget/branches?page=$page&limit=50',
    ]);
  });

  test('branches stops after 100 pages of a server that never answers an empty one', () async {
    final r = recording(body: '[{"name": "main"}]');

    final names = await GiteaApi(client: r.client, baseUrl: FakeGitea.baseUrl, token: 't').branches('alice', 'budget');

    expect(names, ['main']);
    expect(r.requests, hasLength(100));
  });

  test('branchExists is true for a branch and false on 404', () async {
    gitea.branches.add('feature/x');

    expect(await api.branchExists('alice', 'budget', 'feature/x'), isTrue);
    expect(await api.branchExists('alice', 'budget', 'missing'), isFalse);
    expect(gitea.calls.first, 'GET /api/v1/repos/alice/budget/branches/feature/x');

    gitea.failWith['/api/v1/repos/alice/budget/branches/'] = 403;
    await expectLater(api.branchExists('alice', 'budget', 'main'), throwsApi(403));
  });

  test('repo and repoById read the repository', () async {
    final repo = await api.repo('alice', 'budget');
    expect(repo.id, 42);
    expect(repo.fullName, 'alice/budget');
    expect(repo.defaultBranch, 'main');
    expect(repo.canPush, isTrue);

    expect((await api.repoById(42)).fullName, 'alice/budget');
    expect(gitea.calls.last, 'GET /api/v1/repositories/42');
  });

  test('changeFiles sends base64 content and sha per operation', () async {
    final r = recording(status: 201);
    final client = GiteaApi(client: r.client, baseUrl: FakeGitea.baseUrl, token: 't');
    await client.changeFiles('alice', 'budget', 'main', 'FlatPlan sync: 2 files', [
      const FileChange(operation: 'update', path: 'budget/a.yaml', content: 'x', sha: 'abc'),
      const FileChange(operation: 'delete', path: 'budget/b.yaml', sha: 'def'),
    ]);

    final request = r.requests.single;
    expect(request.method, 'POST');
    expect(request.url.path, '/api/v1/repos/alice/budget/contents');
    expect(request.headers['content-type'], startsWith('application/json'));
    final body = jsonDecode(request.body) as Map<String, dynamic>;
    expect(body['branch'], 'main');
    expect(body['message'], 'FlatPlan sync: 2 files');
    expect(body['files'], [
      {'operation': 'update', 'path': 'budget/a.yaml', 'content': base64.encode(utf8.encode('x')), 'sha': 'abc'},
      {'operation': 'delete', 'path': 'budget/b.yaml', 'sha': 'def'},
    ]);
  });

  test('changeFiles refuses an empty list without a request', () async {
    await expectLater(api.changeFiles('alice', 'budget', 'main', 'FlatPlan sync: 0 files', []), throwsArgumentError);
    expect(gitea.calls, isEmpty);
  });

  test('probeWriteAccess omits files', () async {
    for (final (status, expected) in [
      (422, WriteAccess.granted),
      (403, WriteAccess.denied),
      (500, WriteAccess.unknown),
    ]) {
      final r = recording(status: status, body: '{"message": "answer $status"}');
      final access = await GiteaApi(client: r.client, baseUrl: FakeGitea.baseUrl, token: 't')
          .probeWriteAccess('alice', 'budget', 'main');

      expect(access, expected, reason: '$status');
      final request = r.requests.single;
      expect(request.method, 'POST');
      expect(request.url.path, '/api/v1/repos/alice/budget/contents');
      expect(jsonDecode(request.body), {'branch': 'main', 'message': 'FlatPlan write check'});
    }
  });

  test('probeWriteAccess lets auth, connection and certificate failures through', () async {
    await expectLater(
      apiFor(gitea, token: 'wrong').probeWriteAccess('alice', 'budget', 'main'),
      throwsA(isA<RemoteAuthRejected>()),
    );

    gitea.throwOnRequest = const SocketException('connection refused');
    await expectLater(api.probeWriteAccess('alice', 'budget', 'main'), throwsA(isA<RemoteUnreachable>()));

    const rejected = CertificateRejected(host: 'git.test', subject: 'CN=git.test', fingerprint: 'AA:BB');
    gitea.throwOnRequest = const HandshakeException('bad cert');
    final pinned = apiFor(gitea, takeRejectedCertificate: () => rejected);
    await expectLater(pinned.probeWriteAccess('alice', 'budget', 'main'), throwsA(same(rejected)));
  });

  group('maps every status', () {
    test('a socket error becomes RemoteUnreachable', () async {
      gitea.throwOnRequest = const SocketException('connection refused');
      await expectLater(api.version(), throwsA(isA<RemoteUnreachable>()));
    });

    test('a ClientException becomes RemoteUnreachable', () async {
      gitea.throwOnRequest = http.ClientException('connection reset');
      await expectLater(api.version(), throwsA(isA<RemoteUnreachable>()));
    });

    for (final status in [429, 502, 503, 504]) {
      test('$status becomes RemoteUnreachable', () async {
        gitea.failWith['/api/v1/version'] = status;
        await expectLater(api.version(), throwsA(isA<RemoteUnreachable>()));
      });
    }

    test('the unreachable problems carry the host and the facts, not a sentence', () async {
      final host = Uri.parse(FakeGitea.baseUrl).host;

      gitea.failWith['/api/v1/version'] = 503;
      await expectLater(
        api.version(),
        throwsA(isA<RemoteUnreachable>()
            .having((e) => e.reason, 'reason', UnreachableReason.busy)
            .having((e) => e.host, 'host', host)
            .having((e) => e.status, 'status', 503)),
      );

      gitea.failWith.clear();
      gitea.throwOnRequest = const SocketException('connection refused');
      await expectLater(
        api.version(),
        throwsA(isA<RemoteUnreachable>()
            .having((e) => e.reason, 'reason', UnreachableReason.network)
            .having((e) => e.host, 'host', host)
            .having((e) => e.detail, 'detail', 'connection refused')),
      );

      gitea.throwOnRequest = const HandshakeException('bad cert');
      await expectLater(
        apiFor(gitea, takeRejectedCertificate: () => null).version(),
        throwsA(isA<RemoteUnreachable>()
            .having((e) => e.reason, 'reason', UnreachableReason.tls)
            .having((e) => e.detail, 'detail', 'bad cert')),
      );

      gitea.throwOnRequest = null;
      gitea.pauseSearch = Completer<void>();
      await expectLater(
        apiFor(gitea, timeout: const Duration(milliseconds: 10)).searchRepos(''),
        throwsA(isA<RemoteUnreachable>()
            .having((e) => e.reason, 'reason', UnreachableReason.timeout)
            .having((e) => e.seconds, 'seconds', 0)),
      );
    });

    test('a 401 names the provider', () async {
      await expectLater(
        apiFor(gitea, token: 'wrong').repo('alice', 'budget'),
        throwsA(isA<RemoteAuthRejected>()
            .having((e) => e.provider, 'provider', RemoteProvider.gitea)
            .having((e) => e.reason, 'reason', isNull)),
      );
    });

    test('401 becomes RemoteAuthRejected', () async {
      await expectLater(
        apiFor(gitea, token: 'wrong').repo('alice', 'budget'),
        throwsA(isA<RemoteAuthRejected>().having(
          (e) => syncProblemText(enL10n, e),
          'text',
          'The server rejected the token. Replace it in the vault settings.',
        )),
      );
    });

    test('301 becomes RemoteRedirected with the Location', () async {
      gitea.renamedTo = 'alice/money';
      await expectLater(
        api.repo('alice', 'budget'),
        throwsRedirect(
          301,
          'https://git.test/api/v1/repos/alice/money',
          'The server redirects to https://git.test/api/v1/repos/alice/money.',
        ),
      );
    });

    test('a relative Location is resolved against the request', () async {
      final r = recording(status: 301, body: '', headers: {'location': '/git/api/v1/repos/alice/money'});
      await expectLater(
        GiteaApi(client: r.client, baseUrl: 'https://example.com/git', token: 't').repo('alice', 'budget'),
        throwsRedirect(301, 'https://example.com/git/api/v1/repos/alice/money'),
      );
    });

    test('a 3xx without a Location still becomes RemoteRedirected', () async {
      final r = recording(status: 302, body: '');
      await expectLater(
        GiteaApi(client: r.client, baseUrl: FakeGitea.baseUrl, token: 't').version(),
        throwsRedirect(302, isNull, 'The server answered HTTP 302 without saying where to.'),
      );
    });

    test('404 becomes RemoteRequestFailed', () async {
      await expectLater(api.repo('alice', 'nope'), throwsApi(404));
    });

    test('a 10 ms timeout becomes RemoteUnreachable', () async {
      gitea.pauseSearch = Completer<void>();
      final slow = apiFor(gitea, timeout: const Duration(milliseconds: 10));
      await expectLater(slow.searchRepos(''), throwsA(isA<RemoteUnreachable>()));
    });

    test('a handshake failure with a recorded offer becomes CertificateRejected', () async {
      const rejected = CertificateRejected(host: 'git.test', subject: 'CN=git.test', fingerprint: 'AA:BB');
      gitea.throwOnRequest = const HandshakeException('bad cert');
      final pinned = apiFor(gitea, takeRejectedCertificate: () => rejected);
      await expectLater(pinned.version(), throwsA(same(rejected)));
    });

    test('a handshake failure without an offer becomes RemoteUnreachable', () async {
      gitea.throwOnRequest = const HandshakeException('bad cert');
      final pinned = apiFor(gitea, takeRejectedCertificate: () => null);
      await expectLater(pinned.version(), throwsA(isA<RemoteUnreachable>()));
    });

    test('a malformed 2xx becomes RemoteUnexpectedAnswer carrying what the parser reported', () async {
      final cases = <(String, Future<Object?> Function(GiteaApi), Matcher)>[
        // Not JSON: a FormatException.
        ('<html>Sign in</html>', (a) => a.version(), contains('Unexpected character')),
        // The wrong shape: a TypeError.
        ('{"ok": true, "data": "nope"}', (a) => a.searchRepos(''), contains('is not a subtype of type')),
        // Bad base64: a FormatException.
        ('{"content": "%%%", "sha": "a"}', (a) => a.readFile('alice', 'budget', 'main', 'a'), contains('Invalid')),
        ('[{"name": 1}]', (a) => a.branches('alice', 'budget'), contains('is not a subtype of type')),
      ];
      for (final (body, call, detail) in cases) {
        final r = recording(body: body);
        await expectLater(
          call(GiteaApi(client: r.client, baseUrl: FakeGitea.baseUrl, token: 't')),
          throwsUnexpectedAnswer(detail),
          reason: body,
        );
      }
    });
  });

  test('joins Forgejo errors into the message', () async {
    final forgejo = FakeGitea(flavor: GiteaFlavor.forgejo);
    forgejo.files['budget/a.yaml'] = 'a';

    await expectLater(
      apiFor(forgejo).list('alice', 'budget', 'main', 'other'),
      throwsApi(404, 'GetContentsOrList: object does not exist [id: , rel_path: other]'),
    );
  });

  test('an error equal to the message is not repeated, and no message carries no detail', () async {
    for (final (status, body, detail) in [
      (409, '{"message": "sha does not match", "errors": ["sha does not match"]}', 'sha does not match'),
      (422, '{"message": "[Files]: Required", "errors": []}', '[Files]: Required'),
      (404, '{"errors": ["object does not exist"]}', 'object does not exist'),
      (500, 'Internal Server Error', null),
    ]) {
      final r = recording(status: status, body: body);
      await expectLater(
        GiteaApi(client: r.client, baseUrl: FakeGitea.baseUrl, token: 't').version(),
        throwsA(isA<RemoteRequestFailed>()
            .having((e) => e.status, 'status', status)
            .having((e) => e.detail, 'detail', detail)
            .having((e) => syncProblemText(enL10n, e), 'text', detail ?? 'HTTP $status')),
      );
    }
  });

  test('an error and its details are joined into the detail', () async {
    final r = recording(status: 422, body: '{"message": "validation failed", "errors": ["name is taken", "x"]}');
    await expectLater(
      GiteaApi(client: r.client, baseUrl: FakeGitea.baseUrl, token: 't').version(),
      throwsA(isA<RemoteRequestFailed>()
          .having((e) => e.detail, 'detail', 'validation failed: name is taken')
          .having((e) => syncProblemText(enL10n, e), 'text', 'validation failed: name is taken')),
    );
  });

  group('FakeGitea reproduces the live servers', () {
    late FakeGitea forgejo;

    setUp(() => forgejo = FakeGitea(flavor: GiteaFlavor.forgejo));

    test('version is per flavor', () async {
      expect(await api.version(), '28.4.0');
      expect(await apiFor(forgejo).version(), '16.0.7+gitea-1.22.0');
    });

    for (final (flavor, status) in [(GiteaFlavor.gitea, 422), (GiteaFlavor.forgejo, 409)]) {
      test('a stale sha is $status on ${flavor.name} and the batch changes nothing', () async {
        final server = FakeGitea(flavor: flavor);
        server.files
          ..['budget/a.yaml'] = 'a'
          ..['budget/b.yaml'] = 'b';

        await expectLater(
          apiFor(server).changeFiles('alice', 'budget', 'main', 'm', [
            FileChange(operation: 'update', path: 'budget/a.yaml', content: 'a2', sha: gitBlobSha('a')),
            const FileChange(operation: 'delete', path: 'budget/b.yaml', sha: 'stale'),
          ]),
          throwsApi(status, contains('sha does not match')),
        );
        expect(server.files, {'budget/a.yaml': 'a', 'budget/b.yaml': 'b'});
        expect(server.commitMessages, isEmpty);
      });
    }

    test('create on an existing path is 422 already exists', () async {
      gitea.files['budget/a.yaml'] = 'a';
      await expectLater(
        api.changeFiles('alice', 'budget', 'main', 'm', [
          const FileChange(operation: 'create', path: 'budget/a.yaml', content: 'b'),
        ]),
        throwsApi(422, contains('already exists')),
      );
    });

    test('an update without sha passes on Gitea and is refused on Forgejo', () async {
      gitea.files['a.yaml'] = 'a';
      const update = FileChange(operation: 'update', path: 'a.yaml', content: 'b');
      await api.changeFiles('alice', 'budget', 'main', 'm', [update]);
      expect(gitea.files['a.yaml'], 'b');

      forgejo.files['a.yaml'] = 'a';
      await expectLater(
        apiFor(forgejo).changeFiles('alice', 'budget', 'main', 'm', [update]),
        throwsApi(422),
      );
    });

    test('deleting a missing file is 404 on Gitea and 500 on Forgejo', () async {
      const delete = FileChange(operation: 'delete', path: 'gone.yaml', sha: 'abc');
      await expectLater(api.changeFiles('alice', 'budget', 'main', 'm', [delete]), throwsApi(404));
      await expectLater(apiFor(forgejo).changeFiles('alice', 'budget', 'main', 'm', [delete]), throwsApi(500));
    });

    test('an empty repository lists as 404 on Gitea and [] on Forgejo, with no branches', () async {
      gitea.empty = true;
      forgejo.empty = true;

      await expectLater(api.list('alice', 'budget', 'main', ''), throwsApi(404));
      expect(await apiFor(forgejo).list('alice', 'budget', 'main', ''), isEmpty);
      expect(await apiFor(forgejo).branches('alice', 'budget'), isEmpty);
      expect(await api.branchExists('alice', 'budget', 'main'), isFalse);
    });

    test('committing to an empty repository creates the branch', () async {
      gitea.empty = true;

      await api.changeFiles('alice', 'budget', 'main', 'FlatPlan sync: 1 file', [
        const FileChange(operation: 'create', path: 'budget/a.yaml', content: 'a'),
      ]);

      expect(gitea.empty, isFalse);
      expect(gitea.branches, ['main']);
      expect(gitea.files, {'budget/a.yaml': 'a'});
      expect(gitea.commitMessages, ['FlatPlan sync: 1 file']);
      expect((await api.repo('alice', 'budget')).empty, isFalse);
    });

    test('committing to a missing branch is 404 branch does not exist', () async {
      gitea.files['a.yaml'] = 'a';
      await expectLater(
        api.changeFiles('alice', 'budget', 'dev', 'm', [create('b.yaml')]),
        throwsApi(404, contains('branch does not exist')),
      );
    });

    test('the write probe makes no commit, and files: [] makes an empty one', () async {
      expect(await api.probeWriteAccess('alice', 'budget', 'main'), WriteAccess.granted);
      expect(gitea.commitMessages, isEmpty);

      final response = await gitea.client.post(
        Uri.parse('${FakeGitea.baseUrl}/api/v1/repos/alice/budget/contents'),
        headers: {'authorization': 'token gitea-secret', 'content-type': 'application/json'},
        body: jsonEncode({'branch': 'main', 'message': 'empty', 'files': <Object>[]}),
      );
      expect(response.statusCode, 201);
      expect(gitea.emptyCommits, 1);
      expect(gitea.commitMessages, ['empty']);
    });

    test('a read-only token gets 403 on the probe', () async {
      gitea.writeScope = false;
      expect(await api.probeWriteAccess('alice', 'budget', 'main'), WriteAccess.denied);
    });

    test('a renamed repository answers 301 on GET and POST and is found by id', () async {
      gitea.renamedTo = 'alice/money';

      await expectLater(api.list('alice', 'budget', 'main', 'budget'), throwsRedirect(301, anything));
      await expectLater(
        api.changeFiles('alice', 'budget', 'main', 'm', [create('a')]),
        throwsRedirect(301, 'https://git.test/api/v1/repos/alice/money/contents'),
      );
      expect((await api.repoById(42)).fullName, 'alice/money');
      expect((await api.repo('alice', 'money')).id, 42);
    });

    test('the write probe cannot tell when the repository answers with a redirect', () async {
      gitea.renamedTo = 'alice/money';

      expect(await api.probeWriteAccess('alice', 'budget', 'main'), WriteAccess.unknown);
    });

    test('branchExists rethrows a redirect', () async {
      gitea.renamedTo = 'alice/money';

      await expectLater(api.branchExists('alice', 'budget', 'main'), throwsRedirect(301, anything));
    });

    test('a repository recreated at the old path has a new id and is empty', () async {
      gitea.recreatedId = 99;

      final repo = await api.repo('alice', 'budget');

      expect(repo.id, 99);
      expect(repo.empty, isTrue);
      await expectLater(api.repoById(42), throwsApi(404));
    });

    test('a recreated repository answers like an empty one and keeps its commits apart', () async {
      for (final server in [gitea, forgejo]) {
        server
          ..recreatedId = 99
          ..files['budget/a.yaml'] = 'a';
      }
      final onForgejo = apiFor(forgejo);

      expect(await onForgejo.list('alice', 'budget', 'main', 'budget'), isEmpty);
      expect(await onForgejo.branches('alice', 'budget'), isEmpty);
      expect(await onForgejo.branchExists('alice', 'budget', 'main'), isFalse);
      await expectLater(api.list('alice', 'budget', 'main', 'budget'), throwsApi(404));
      expect(await api.branches('alice', 'budget'), isEmpty);

      await onForgejo.changeFiles('alice', 'budget', 'main', 'FlatPlan sync: 1 file', [create('budget/a.yaml')]);

      expect(forgejo.recreatedCommits, ['FlatPlan sync: 1 file']);
      expect(forgejo.commitMessages, isEmpty);
      expect(forgejo.files, {'budget/a.yaml': 'a'});
      expect(forgejo.calls.last, 'POST /api/v1/repos/alice/budget/contents');
    });

    test('beforeCommit runs before the files are checked', () async {
      gitea.files['a.yaml'] = 'a';
      gitea.beforeCommit = () => gitea.files['a.yaml'] = 'changed elsewhere';

      await expectLater(
        api.changeFiles('alice', 'budget', 'main', 'm', [
          FileChange(operation: 'update', path: 'a.yaml', content: 'b', sha: gitBlobSha('a')),
        ]),
        throwsApi(422, contains('sha does not match')),
      );
      expect(gitea.files['a.yaml'], 'changed elsewhere');
    });

    test('failWith matches a path or a METHOD path prefix', () async {
      gitea.files['budget/a.yaml'] = 'a';
      gitea.failWith['POST /api/v1/repos/alice/budget/contents'] = 500;

      expect(await api.list('alice', 'budget', 'main', 'budget'), hasLength(1));
      await expectLater(
        api.changeFiles('alice', 'budget', 'main', 'm', [create('b')]),
        throwsApi(500),
      );

      gitea.failWith['/api/v1/repos/alice/budget/contents'] = 503;
      await expectLater(api.list('alice', 'budget', 'main', 'budget'), throwsA(isA<RemoteUnreachable>()));
    });

    test('redirects answer 301 with the given Location', () async {
      gitea.redirects['/api/v1'] = 'https://git.test/api/v1/version';
      await expectLater(
        api.version(),
        throwsRedirect(301, 'https://git.test/api/v1/version'),
      );
    });

    test('pauseList holds a listing until released', () async {
      gitea.files['budget/a.yaml'] = 'a';
      gitea.pauseList = Completer<void>();

      var done = false;
      final listing = api.list('alice', 'budget', 'main', 'budget').whenComplete(() => done = true);
      await Future<void>.delayed(Duration.zero);
      expect(done, isFalse);
      expect((await api.readFile('alice', 'budget', 'main', 'budget/a.yaml')).content, 'a');

      gitea.pauseList!.complete();
      expect(await listing, hasLength(1));
    });
  });
}
