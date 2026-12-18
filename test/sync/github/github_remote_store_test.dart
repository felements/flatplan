import 'dart:io' show SocketException;

import 'package:flatplan/src/components/sync_texts.dart';
import 'package:flatplan/src/sync/git_host/git_blob.dart';
import 'package:flatplan/src/sync/github/github_api.dart';
import 'package:flatplan/src/sync/github/github_remote_store.dart';
import 'package:flatplan/src/sync/github/github_settings.dart';
import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flatplan/src/sync/sync_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../helpers/localized_app.dart';
import 'fake_github.dart';

/// A [RemoteRepositoryChanged] of `alice/budget` on GitHub, of kind [change]
/// (and, for a rename, with [newName]), which the view words as exactly
/// [text] and the engine reports as needing the user's attention.
Matcher throwsRepositoryChanged(RepositoryChange change, String text, {String? newName}) => throwsA(
  isA<RemoteRepositoryChanged>()
      .having((e) => e.provider, 'provider', RemoteProvider.github)
      .having((e) => e.change, 'change', change)
      .having((e) => e.repository, 'repository', 'alice/budget')
      .having((e) => e.newName, 'newName', newName)
      .having((e) => syncProblemText(enL10n, e), 'text', text)
      .having((e) => e.needsAttention, 'needsAttention', isTrue)
      .having((e) => SyncFailure.from(e).needsAttention, 'the engine says so too', isTrue),
);

/// A [RemoteRequestFailed] of GitHub with [status] and the server's own
/// [message] as its detail, passed on as it came.
Matcher throwsApi(int status, String message) => throwsA(
  isA<RemoteRequestFailed>()
      .having((e) => e.provider, 'provider', RemoteProvider.github)
      .having((e) => e.status, 'status', status)
      .having((e) => e.detail, 'detail', message)
      .having((e) => syncProblemText(enL10n, e), 'text', message),
);

/// The branch `main` of `alice/budget` is missing: a plain failure, neither
/// "Needs attention" nor "Offline".
Matcher throwsBranchMissing() => throwsA(
  isA<RemoteBranchMissing>()
      .having((e) => e.branch, 'branch', 'main')
      .having((e) => e.repository, 'repository', 'alice/budget')
      .having((e) => syncProblemText(enL10n, e), 'text', branchMissing)
      .having((e) => SyncFailure.from(e).needsAttention, 'needsAttention', isFalse)
      .having((e) => SyncFailure.from(e).isOffline, 'isOffline', isFalse),
);

/// GitHub's push-refused problem for `main`, with [reason] (the server's
/// message without a trailing full stop) as its detail. A plain "Sync
/// failed": the next retry may work after the user changes the token or the
/// branch, so it is neither "Needs attention" nor "Offline".
Matcher throwsPushRefused(String reason) => throwsA(
  isA<RemotePushRefused>()
      .having((e) => e.provider, 'provider', RemoteProvider.github)
      .having((e) => e.branch, 'branch', 'main')
      .having((e) => e.detail, 'detail', reason)
      .having((e) => syncProblemText(enL10n, e), 'text', pushRefused(reason))
      .having((e) => SyncFailure.from(e).needsAttention, 'needsAttention', isFalse)
      .having((e) => SyncFailure.from(e).isOffline, 'isOffline', isFalse),
);

/// A listing GitHub cut short: [folder] is what was listed (the vault
/// folder, or the repository for the whole tree).
Matcher throwsPartialListing(String folder) => throwsA(
  isA<RemotePartialListing>()
      .having((e) => e.folder, 'folder', folder)
      .having(
        (e) => syncProblemText(enL10n, e),
        'text',
        "GitHub listed '$folder' only in part, so FlatPlan will not sync it.",
      )
      .having((e) => SyncFailure.from(e).needsAttention, 'needsAttention', isFalse)
      .having((e) => SyncFailure.from(e).isOffline, 'isOffline', isFalse),
);

Matcher throwsConflict(List<String> names) => throwsA(isA<RemoteConflict>().having((c) => c.names, 'names', names));

const branchMissing = "Branch 'main' was not found in alice/budget.";

String pushRefused(String message) =>
    "GitHub refused the push to 'main': $message. "
    'Check that the token has Contents: Read and write and the branch is not protected.';

void main() {
  late FakeGitHub github;
  late GitHubRemoteStore store;

  GitHubRemoteStore make({String folder = 'budget', String? token}) => GitHubRemoteStore(
    api: GitHubApi(client: github.client, baseUrl: FakeGitHub.baseUrl, token: token ?? github.validToken),
    settings: GitHubSettings(owner: 'alice', repo: 'budget', repoId: 42, branch: 'main', folder: folder),
  );

  /// Every request that could change the repository: anything but a GET.
  List<String> writes() => [
    for (final c in github.calls)
      if (!c.startsWith('GET ')) c,
  ];

  /// The whole tree at the head of `main`.
  Map<String, String> remote() => github.commits[github.head('main')]?.tree ?? const {};

  setUp(() {
    github = FakeGitHub();
    store = make();
  });

  group('listTree', () {
    test('keeps only regular files', () async {
      final head = github.addCommit('main', {
        'budget/a.yaml': 'a',
        'budget/run.sh': 'x',
        'budget/link.yaml': 'a.yaml',
        'budget/module': 'c0ffee',
        'budget/sub/b.yaml': 'b',
        'README.md': 'hi',
      });
      github.fileModes
        ..['budget/run.sh'] = '100755'
        ..['budget/link.yaml'] = '120000'
        ..['budget/module'] = '160000';

      expect(await store.listTree(), {'a.yaml': gitBlobSha('a'), 'run.sh': gitBlobSha('x')});
      expect(github.calls, [
        'GET /repos/alice/budget',
        'GET /repos/alice/budget/git/ref/heads/main',
        'GET /repos/alice/budget/git/trees/$head:budget',
      ]);
    });

    test('lists the root when the folder is empty', () async {
      final head = github.addCommit('main', {'a.yaml': 'a', 'budget/b.yaml': 'b'});

      expect(await make(folder: '').listTree(), {'a.yaml': gitBlobSha('a')});
      expect(github.calls.last, 'GET /repos/alice/budget/git/trees/$head');
    });

    test('an empty repository lists as empty', () async {
      expect(await store.listTree(), isEmpty);
      expect(github.calls, ['GET /repos/alice/budget', 'GET /repos/alice/budget/git/ref/heads/main']);
    });

    test('a missing folder lists as empty', () async {
      github.addCommit('main', {'README.md': 'hi'});

      expect(await store.listTree(), isEmpty);
      expect(github.calls.last, startsWith('GET /repos/alice/budget/git/trees/'));
    });

    test('a commit with an empty tree lists as empty', () async {
      github.addCommit('main', {});

      expect(await store.listTree(), isEmpty);
      expect(await make(folder: '').listTree(), isEmpty);
    });

    test('a missing branch is an error, never empty', () async {
      github.addCommit('develop', {'budget/a.yaml': 'a'});

      await expectLater(store.listTree(), throwsBranchMissing());
      await expectLater(
        store.writeBatch([const RemotePut(name: 'b.yaml', content: 'b', expectedVersion: null)]),
        throwsBranchMissing(),
      );
      expect(writes(), isEmpty);
      expect(github.refs.keys, ['develop']);
    });

    test('a 409 that is not the empty-repository answer is an error, never empty', () async {
      github.addCommit('main', {'budget/a.yaml': 'a'});
      github.failWith['GET /repos/alice/budget/git/ref/'] = (409, 'Conflict');

      await expectLater(store.listTree(), throwsApi(409, 'Conflict'));
      await expectLater(
        store.writeBatch([const RemotePut(name: 'b.yaml', content: 'b', expectedVersion: null)]),
        throwsApi(409, 'Conflict'),
      );
      expect(writes(), isEmpty);
    });

    test('a listing that fails for another reason is rethrown as it came', () async {
      github.addCommit('main', {'budget/a.yaml': 'a'});
      github.failWith['GET /repos/alice/budget/git/trees/'] = (403, 'forced 403');

      await expectLater(store.listTree(), throwsApi(403, 'forced 403'));
    });

    test('a folder that is a file is an error', () async {
      github.addCommit('main', {'budget': 'not a folder'});

      await expectLater(
        store.listTree(),
        throwsA(
          isA<RemoteNotAFolder>()
              .having((e) => e.path, 'path', 'budget')
              .having((e) => syncProblemText(enL10n, e), 'text', "'budget' is a file, not a folder.")
              .having((e) => SyncFailure.from(e).needsAttention, 'needsAttention', isFalse),
        ),
      );
    });

    test('a truncated tree is an error', () async {
      github.addCommit('main', {'budget/a.yaml': 'a', 'budget/b.yaml': 'b'});
      github.truncateTrees = true;

      await expectLater(store.listTree(), throwsPartialListing('budget'));
      await expectLater(
        store.writeBatch([const RemotePut(name: 'c.yaml', content: 'c', expectedVersion: null)]),
        throwsPartialListing('budget'),
      );
      expect(writes(), isEmpty);
    });
  });

  group('the identity check', () {
    const renamed = 'alice/budget was renamed to alice/money. Create a new vault for it.';
    const moved = 'alice/budget has moved. Create a new vault for it.';
    const different = 'alice/budget is no longer the repository this vault was created with. Create a new vault.';
    const missing =
        'Repository alice/budget was not found, or the token cannot see it. It may have been renamed or deleted.';
    const put = RemotePut(name: 'b.yaml', content: 'b', expectedVersion: null);

    setUp(() => github.addCommit('main', {'budget/a.yaml': 'a'}));

    test('a 301 names the new path', () async {
      github.renamedTo = 'alice/money';
      final renamedError = throwsRepositoryChanged(RepositoryChange.renamed, renamed, newName: 'alice/money');

      await expectLater(store.listTree(), renamedError);
      expect(github.calls, ['GET /repos/alice/budget', 'GET /repositories/42']);
      await expectLater(store.writeBatch([put]), renamedError);
      expect(writes(), isEmpty);
    });

    test('a 301 has moved when repoById fails', () async {
      github.renamedTo = 'alice/money';
      github.failWith['/repositories/'] = (500, 'Server Error');

      await expectLater(store.listTree(), throwsRepositoryChanged(RepositoryChange.moved, moved));
      expect(github.calls.last, 'GET /repositories/42');
      await expectLater(store.writeBatch([put]), throwsRepositoryChanged(RepositoryChange.moved, moved));
      expect(writes(), isEmpty);
    });

    test('a different id gives the different-repository text, even when empty', () async {
      github.recreatedId = 99;

      await expectLater(store.listTree(), throwsRepositoryChanged(RepositoryChange.replaced, different));
      expect(github.calls, ['GET /repos/alice/budget']);
      await expectLater(store.writeBatch([put]), throwsRepositoryChanged(RepositoryChange.replaced, different));
      expect(writes(), isEmpty);
    });

    test('a 404 gives the repository-missing text', () async {
      github.repo = 'savings'; // the only repository left on the account

      await expectLater(store.listTree(), throwsRepositoryChanged(RepositoryChange.missing, missing));
      expect(github.calls, ['GET /repos/alice/budget']);
      await expectLater(store.writeBatch([put]), throwsRepositoryChanged(RepositoryChange.missing, missing));
      expect(writes(), isEmpty);
    });
  });

  group('read', () {
    test('returns the content on the vault branch and its sha as the version', () async {
      github.addCommit('main', {'budget/a.yaml': 'id: p1\nnote: €\n'});

      final file = await store.read('a.yaml');

      expect(file.content, 'id: p1\nnote: €\n');
      expect(file.version, gitBlobSha('id: p1\nnote: €\n'));
      expect(github.calls.single, 'GET /repos/alice/budget/contents/budget/a.yaml?ref=main');
    });
  });

  group('writeBatch', () {
    group('the five stale cases send nothing', () {
      late String head;

      setUp(() => head = github.addCommit('main', {'budget/a.yaml': 'v2', 'budget/other.yaml': 'o'}));

      Future<void> refused(List<RemoteChange> changes, List<String> names) async {
        await expectLater(store.writeBatch(changes), throwsConflict(names));
        expect(writes(), isEmpty);
        expect(github.head('main'), head);
        expect(github.commitMessages, isEmpty);
      }

      test('a create whose name already exists', () async {
        await refused([const RemotePut(name: 'a.yaml', content: 'mine', expectedVersion: null)], ['a.yaml']);
      });

      test('an update whose expected version is stale', () async {
        await refused([RemotePut(name: 'a.yaml', content: 'v3', expectedVersion: gitBlobSha('v1'))], ['a.yaml']);
      });

      test('an update of a file that is gone', () async {
        await refused([RemotePut(name: 'gone.yaml', content: 'x', expectedVersion: gitBlobSha('v1'))], ['gone.yaml']);
      });

      test('a delete of a file that is gone', () async {
        await refused([RemoteDelete(name: 'gone.yaml', expectedVersion: gitBlobSha('v1'))], ['gone.yaml']);
      });

      test('a delete whose expected version is stale', () async {
        await refused([RemoteDelete(name: 'a.yaml', expectedVersion: gitBlobSha('v1'))], ['a.yaml']);
      });

      test('a stale name holds back the fresh ones of its batch', () async {
        await refused(
          [
            const RemotePut(name: 'new.yaml', content: 'n', expectedVersion: null),
            RemotePut(name: 'a.yaml', content: 'v3', expectedVersion: gitBlobSha('v1')),
            RemotePut(name: 'other.yaml', content: 'o2', expectedVersion: gitBlobSha('o')),
          ],
          ['a.yaml'],
        );
      });
    });

    test('an update or a delete is stale in an empty repository', () async {
      await expectLater(
        store.writeBatch([
          RemotePut(name: 'a.yaml', content: 'v2', expectedVersion: gitBlobSha('v1')),
          RemoteDelete(name: 'b.yaml', expectedVersion: gitBlobSha('b')),
        ]),
        throwsConflict(['a.yaml', 'b.yaml']),
      );
      expect(writes(), isEmpty);
      expect(github.refs, isEmpty);
    });

    test('identical puts are dropped and nothing is sent when nothing remains', () async {
      final head = github.addCommit('main', {'budget/same.yaml': 'same', 'budget/diff.yaml': 'one'});

      final unchanged = await store.writeBatch([
        RemotePut(name: 'same.yaml', content: 'same', expectedVersion: gitBlobSha('same')),
      ]);

      expect(unchanged, {'same.yaml': gitBlobSha('same')});
      expect(writes(), isEmpty);
      expect(github.head('main'), head);
      expect(github.commitMessages, isEmpty);

      final versions = await store.writeBatch([
        RemotePut(name: 'same.yaml', content: 'same', expectedVersion: gitBlobSha('same')),
        RemotePut(name: 'diff.yaml', content: 'two', expectedVersion: gitBlobSha('one')),
      ]);

      expect(versions, {'same.yaml': gitBlobSha('same'), 'diff.yaml': gitBlobSha('two')});
      expect(github.commitMessages, ['FlatPlan sync: 1 file']);
      expect(remote(), {'budget/same.yaml': 'same', 'budget/diff.yaml': 'two'});
    });

    test('a push is one tree, one commit and one branch move on the listed head', () async {
      final head = github.addCommit('main', {'budget/old.yaml': 'old', 'budget/gone.yaml': 'gone', 'README.md': 'hi'});

      await store.writeBatch([
        RemotePut(name: 'old.yaml', content: 'changed', expectedVersion: gitBlobSha('old')),
        RemoteDelete(name: 'gone.yaml', expectedVersion: gitBlobSha('gone')),
      ]);

      expect(github.calls, [
        'GET /repos/alice/budget',
        'GET /repos/alice/budget/git/ref/heads/main',
        'GET /repos/alice/budget/git/trees/$head:budget',
        'POST /repos/alice/budget/git/trees',
        'POST /repos/alice/budget/git/commits',
        'PATCH /repos/alice/budget/git/refs/heads/main',
      ]);
      expect(github.commitMessages, ['FlatPlan sync: 2 files']);
      final pushed = github.head('main')!;
      expect(github.commits[pushed]!.parent, head);
      expect(remote(), {'budget/old.yaml': 'changed', 'README.md': 'hi'});
      expect(GitHubRemoteStore.commitMessage(1), 'FlatPlan sync: 1 file');
      expect(GitHubRemoteStore.commitMessage(2), 'FlatPlan sync: 2 files');
    });

    group('deleting the last files', () {
      Future<void> deleteAll(Map<String, String> files) => store.writeBatch([
        for (final name in files.keys) RemoteDelete(name: name, expectedVersion: gitBlobSha(files[name]!)),
      ]);

      test('of a repository that holds nothing else commits git\'s empty tree', () async {
        final head = github.addCommit('main', {'budget/a.yaml': 'a', 'budget/b.yaml': 'b'});

        final versions = await store.writeBatch([
          RemoteDelete(name: 'a.yaml', expectedVersion: gitBlobSha('a')),
          RemoteDelete(name: 'b.yaml', expectedVersion: gitBlobSha('b')),
        ]);

        // github.com answers 404 to a tree with no entries, so no tree is made.
        expect(github.calls, [
          'GET /repos/alice/budget',
          'GET /repos/alice/budget/git/ref/heads/main',
          'GET /repos/alice/budget/git/trees/$head:budget',
          'GET /repos/alice/budget/git/trees/$head?recursive=1',
          'POST /repos/alice/budget/git/commits',
          'PATCH /repos/alice/budget/git/refs/heads/main',
        ]);
        expect(versions, isEmpty);
        expect(github.commitMessages, ['FlatPlan sync: 2 files']);
        final pushed = github.head('main')!;
        expect(pushed, isNot(head));
        expect(github.commits[pushed]!.parent, head);
        expect(github.commits[pushed]!.tree, isEmpty);
        expect(await store.listTree(), isEmpty);
      });

      test('of the folder keeps the rest of the repository, through a tree', () async {
        final head = github.addCommit('main', {'budget/a.yaml': 'a', 'README.md': 'hi'});

        await deleteAll({'a.yaml': 'a'});

        expect(github.calls.where((c) => c.startsWith('POST ')), [
          'POST /repos/alice/budget/git/trees',
          'POST /repos/alice/budget/git/commits',
        ]);
        expect(github.commits[github.head('main')]!.parent, head);
        expect(remote(), {'README.md': 'hi'});
        expect(await store.listTree(), isEmpty);
      });

      test('keeps a symlink the folder listing leaves out', () async {
        github.addCommit('main', {'budget/a.yaml': 'a', 'budget/link.yaml': 'a.yaml'});
        github.fileModes['budget/link.yaml'] = '120000';

        await deleteAll({'a.yaml': 'a'});

        expect(github.calls, contains('POST /repos/alice/budget/git/trees'));
        expect(remote(), {'budget/link.yaml': 'a.yaml'});
      });

      test('stops at a full listing GitHub cut short, and sends no write', () async {
        github.addCommit('main', {'budget/a.yaml': 'a', 'README.md': 'hi'});
        final inner = github.client;
        // Only the recursive listing is cut short: the folder's own is whole.
        final client = MockClient((request) async {
          github.truncateTrees = request.url.queryParameters['recursive'] == '1';
          final copy = http.Request(request.method, request.url)
            ..followRedirects = request.followRedirects
            ..headers.addAll(request.headers)
            ..bodyBytes = request.bodyBytes;
          return http.Response.fromStream(await inner.send(copy));
        });
        final cut = GitHubRemoteStore(
          api: GitHubApi(client: client, baseUrl: FakeGitHub.baseUrl, token: github.validToken),
          settings: const GitHubSettings(owner: 'alice', repo: 'budget', repoId: 42, branch: 'main', folder: 'budget'),
        );

        await expectLater(
          cut.writeBatch([RemoteDelete(name: 'a.yaml', expectedVersion: gitBlobSha('a'))]),
          throwsPartialListing('alice/budget'),
        );

        expect(writes(), isEmpty);
        expect(remote(), {'budget/a.yaml': 'a', 'README.md': 'hi'});
      });

      test('is not looked into when some file of the folder stays or a put is sent', () async {
        github.addCommit('main', {'budget/a.yaml': 'a', 'budget/b.yaml': 'b'});

        await deleteAll({'a.yaml': 'a'});
        github.calls.clear();
        await store.writeBatch([
          RemoteDelete(name: 'b.yaml', expectedVersion: gitBlobSha('b')),
          const RemotePut(name: 'c.yaml', content: 'c', expectedVersion: null),
        ]);

        expect(github.calls.where((c) => c.contains('recursive')), isEmpty);
        expect(remote(), {'budget/c.yaml': 'c'});
      });
    });

    test('returned versions equal gitBlobSha', () async {
      github.addCommit('main', {'budget/old.yaml': 'old'});

      final versions = await store.writeBatch([
        const RemotePut(name: 'new.yaml', content: 'новый\n', expectedVersion: null),
        RemotePut(name: 'old.yaml', content: 'changed €\n', expectedVersion: gitBlobSha('old')),
      ]);

      expect(versions, {'new.yaml': gitBlobSha('новый\n'), 'old.yaml': gitBlobSha('changed €\n')});
      expect(await store.listTree(), versions);
    });

    test('a single-file first push into an empty repository is one createFile', () async {
      final versions = await store.writeBatch([const RemotePut(name: 'a.yaml', content: 'a', expectedVersion: null)]);

      expect(versions, {'a.yaml': gitBlobSha('a')});
      expect(writes(), ['PUT /repos/alice/budget/contents/budget/a.yaml']);
      expect(github.refs.keys, ['main']);
      expect(github.commits[github.head('main')]!.parent, isNull);
      expect(github.commitMessages, ['FlatPlan sync: 1 file']);
      expect(remote(), {'budget/a.yaml': 'a'});
    });

    test('a larger first push stops after createFile with a conflict for the rest', () async {
      await expectLater(
        store.writeBatch([
          const RemotePut(name: 'c.yaml', content: 'c', expectedVersion: null),
          const RemotePut(name: 'a.yaml', content: 'a', expectedVersion: null),
          const RemotePut(name: 'b.yaml', content: 'b', expectedVersion: null),
        ]),
        throwsConflict(['b.yaml', 'c.yaml']),
      );

      expect(writes(), ['PUT /repos/alice/budget/contents/budget/a.yaml']);
      expect(github.commitMessages, ['FlatPlan sync: 1 file']);
      expect(remote(), {'budget/a.yaml': 'a'});
    });

    test('createFile refused with 422 is a conflict for the whole batch', () async {
      github.beforeCreateFile = () => github.addCommit('main', {'budget/a.yaml': 'theirs'});

      await expectLater(
        store.writeBatch([
          const RemotePut(name: 'b.yaml', content: 'b', expectedVersion: null),
          const RemotePut(name: 'a.yaml', content: 'mine', expectedVersion: null),
        ]),
        throwsConflict(['b.yaml', 'a.yaml']),
      );

      expect(writes(), ['PUT /repos/alice/budget/contents/budget/a.yaml']);
      expect(github.commitMessages, isEmpty);
      expect(remote(), {'budget/a.yaml': 'theirs'});
    });

    test('a moved head at the branch move is a conflict for the whole batch', () async {
      github.addCommit('main', {'budget/a.yaml': 'a'});
      late String theirs;
      github.beforeMoveBranch = () => theirs = github.addCommit('main', {'budget/t.yaml': 'theirs'});

      await expectLater(
        store.writeBatch([
          RemotePut(name: 'a.yaml', content: 'mine', expectedVersion: gitBlobSha('a')),
          const RemotePut(name: 'n.yaml', content: 'n', expectedVersion: null),
        ]),
        throwsConflict(['a.yaml', 'n.yaml']),
      );

      expect(github.head('main'), theirs);
      expect(remote(), {'budget/a.yaml': 'a', 'budget/t.yaml': 'theirs'});
    });

    test('a missing branch at the move', () async {
      github.addCommit('main', {'budget/a.yaml': 'a'});
      github.addCommit('develop', {'README.md': 'hi'});
      github.beforeMoveBranch = () => github.refs.remove('main');

      await expectLater(
        store.writeBatch([const RemotePut(name: 'b.yaml', content: 'b', expectedVersion: null)]),
        throwsBranchMissing(),
      );
      expect(github.refs.keys, ['develop']);
    });

    group('a refused push', () {
      const put = RemotePut(name: 'b.yaml', content: 'b', expectedVersion: null);
      late String head;

      setUp(() => head = github.addCommit('main', {'budget/a.yaml': 'a'}));

      test('with 403 at the move', () async {
        github.failWith['PATCH /repos/alice/budget/git/refs/'] = (403, 'Resource not accessible by integration');

        await expectLater(
          store.writeBatch([put]),
          throwsPushRefused('Resource not accessible by integration'),
        );
        expect(github.head('main'), head);
      });

      test('with 422 Protected branch update failed at the move', () async {
        github.failWith['PATCH /repos/alice/budget/git/refs/'] = (
          422,
          'Protected branch update failed for refs/heads/main.',
        );

        await expectLater(
          store.writeBatch([put]),
          throwsPushRefused('Protected branch update failed for refs/heads/main'),
        );
        expect(github.head('main'), head);
      });

      test('with a read-only token, at the first write', () async {
        await expectLater(
          make(token: github.readOnlyToken).writeBatch([put]),
          throwsPushRefused('Resource not accessible by personal access token'),
        );
        expect(writes(), ['POST /repos/alice/budget/git/trees']);
        expect(github.head('main'), head);
      });

      test('with a read-only token, at the first file of an empty repository', () async {
        github.refs.clear();

        await expectLater(
          make(token: github.readOnlyToken).writeBatch([put]),
          throwsPushRefused('Resource not accessible by personal access token'),
        );
        expect(github.refs, isEmpty);
      });

      test('with 422 Protected branch update failed at the first file of an empty repository', () async {
        github.refs.clear();
        github.failWith['PUT /repos/alice/budget/contents/'] = (
          422,
          'Protected branch update failed for refs/heads/main.',
        );

        await expectLater(
          store.writeBatch([put]),
          throwsPushRefused('Protected branch update failed for refs/heads/main'),
        );
        expect(github.refs, isEmpty);
      });

      test('whose answer has no message is worded with the status line', () async {
        github.failWith['PATCH /repos/alice/budget/git/refs/'] = (403, '');

        await expectLater(store.writeBatch([put]), throwsPushRefused('HTTP 403'));
        expect(github.head('main'), head);
      });

      test('a rejected move that is not a refusal is rethrown as it came', () async {
        github.failWith['PATCH /repos/alice/budget/git/refs/'] = (500, 'Server Error');

        await expectLater(
          store.writeBatch([put]),
          throwsA(
            isA<RemoteRequestFailed>()
                .having((e) => e.provider, 'provider', RemoteProvider.github)
                .having((e) => e.status, 'status', 500)
                .having((e) => e.detail, 'detail', 'Server Error')
                .having((e) => e.needsAttention, 'needsAttention', isFalse),
          ),
        );
        expect(github.head('main'), head);
      });
    });

    test('an archived repository refuses before any write', () async {
      final head = github.addCommit('main', {'budget/a.yaml': 'a'});
      github.archived = true;

      expect(await store.listTree(), {'a.yaml': gitBlobSha('a')});
      await expectLater(
        store.writeBatch([RemotePut(name: 'a.yaml', content: 'b', expectedVersion: gitBlobSha('a'))]),
        throwsA(
          isA<RemoteRepositoryArchived>()
              .having((e) => e.repository, 'repository', 'alice/budget')
              .having(
                (e) => syncProblemText(enL10n, e),
                'text',
                'alice/budget is archived on GitHub, so nothing can be pushed to it.',
              )
              .having((e) => e.needsAttention, 'needsAttention', isTrue)
              .having((e) => SyncFailure.from(e).needsAttention, 'the engine says so too', isTrue)
              .having((e) => SyncFailure.from(e).isOffline, 'isOffline', isFalse),
        ),
      );
      expect(writes(), isEmpty);
      expect(github.head('main'), head);
    });

    test('a push cut off before the branch move leaves the branch as it was', () async {
      final before = github.addCommit('main', {'budget/a.yaml': 'v1'});
      final changes = [RemotePut(name: 'a.yaml', content: 'v2', expectedVersion: gitBlobSha('v1'))];
      github.throwOnRequest['PATCH /repos/alice/budget/git/refs/'] = const SocketException('connection reset');

      await expectLater(store.writeBatch(changes), throwsA(isA<RemoteUnreachable>()));

      expect(github.head('main'), before);
      expect(remote(), {'budget/a.yaml': 'v1'});

      github.throwOnRequest.clear();
      final versions = await store.writeBatch(changes);

      final after = github.head('main')!;
      expect(after, isNot(before));
      expect(github.commits[after]!.parent, before, reason: 'exactly one commit ahead');
      expect(remote(), {'budget/a.yaml': 'v2'});
      expect(versions, {'a.yaml': gitBlobSha('v2')});
    });
  });
}
