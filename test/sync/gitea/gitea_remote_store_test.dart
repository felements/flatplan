import 'package:flatplan/src/components/sync_texts.dart';
import 'package:flatplan/src/sync/git_host/git_blob.dart';
import 'package:flatplan/src/sync/gitea/gitea_api.dart';
import 'package:flatplan/src/sync/gitea/gitea_remote_store.dart';
import 'package:flatplan/src/sync/gitea/gitea_settings.dart';
import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flatplan/src/sync/sync_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../helpers/localized_app.dart';
import 'fake_gitea.dart';

/// A [RemoteRepositoryChanged] of `alice/budget` on Gitea / Forgejo, of kind
/// [change] (and, for a rename, with [newName]), which the view words as
/// exactly [text] and the engine reports as needing the user's attention.
Matcher throwsRepositoryChanged(RepositoryChange change, String text, {String? newName}) => throwsA(
  isA<RemoteRepositoryChanged>()
      .having((e) => e.provider, 'provider', RemoteProvider.gitea)
      .having((e) => e.change, 'change', change)
      .having((e) => e.repository, 'repository', 'alice/budget')
      .having((e) => e.newName, 'newName', newName)
      .having((e) => syncProblemText(enL10n, e), 'text', text)
      .having((e) => e.needsAttention, 'needsAttention', isTrue)
      .having((e) => SyncFailure.from(e).needsAttention, 'the engine says so too', isTrue),
);

/// The branch `main` of `alice/budget` is missing: a plain failure, neither
/// "Needs attention" nor "Offline".
Matcher throwsBranchMissing() => throwsA(
  isA<RemoteBranchMissing>()
      .having((e) => e.branch, 'branch', 'main')
      .having((e) => e.repository, 'repository', 'alice/budget')
      .having((e) => syncProblemText(enL10n, e), 'text', "Branch 'main' was not found in alice/budget.")
      .having((e) => SyncFailure.from(e).needsAttention, 'needsAttention', isFalse)
      .having((e) => SyncFailure.from(e).isOffline, 'isOffline', isFalse),
);

Matcher throwsConflict(List<String> names) =>
    throwsA(isA<RemoteConflict>().having((c) => c.names, 'names', names));

void main() {
  for (final flavor in GiteaFlavor.values) {
    group(flavor.name, () {
      late FakeGitea gitea;
      late GiteaRemoteStore store;

      GiteaRemoteStore make({String folder = 'budget'}) => GiteaRemoteStore(
        api: GiteaApi(client: gitea.client, baseUrl: FakeGitea.baseUrl, token: gitea.validToken),
        settings: GiteaSettings(
          baseUrl: FakeGitea.baseUrl,
          owner: 'alice',
          repo: 'budget',
          repoId: 42,
          branch: 'main',
          folder: folder,
        ),
      );

      List<String> posts() => [for (final c in gitea.calls) if (c.startsWith('POST')) c];

      setUp(() {
        gitea = FakeGitea(flavor: flavor);
        store = make();
      });

      group('listTree', () {
        test('keeps only files directly in the folder', () async {
          gitea.files['budget/a.yaml'] = 'a';
          gitea.files['budget/sub/b.yaml'] = 'b';
          gitea.files['README.md'] = 'hi';

          expect(await store.listTree(), {'a.yaml': gitBlobSha('a')});
        });

        test('lists the root when the folder is empty', () async {
          gitea.files['a.yaml'] = 'a';
          gitea.files['budget/b.yaml'] = 'b';

          expect(await make(folder: '').listTree(), {'a.yaml': gitBlobSha('a')});
          expect(gitea.calls.last, 'GET /api/v1/repos/alice/budget/contents?ref=main');
        });

        test('checks the repository before listing', () async {
          gitea.files['budget/a.yaml'] = 'a';

          await store.listTree();

          expect(gitea.calls.first, startsWith('GET /api/v1/repos/alice/budget'));
          expect(gitea.calls, [
            'GET /api/v1/repos/alice/budget',
            'GET /api/v1/repos/alice/budget/contents/budget?ref=main',
          ]);
        });

        test('an empty repository is empty', () async {
          gitea.empty = true;

          expect(await store.listTree(), isEmpty);
          expect(gitea.calls, ['GET /api/v1/repos/alice/budget']);
        });

        test('a missing folder on an existing branch is empty', () async {
          gitea.files['README.md'] = 'hi';

          expect(await store.listTree(), isEmpty);
          expect(gitea.calls.last, 'GET /api/v1/repos/alice/budget/branches/main');
        });

        test('a missing branch is an error', () async {
          gitea.files['README.md'] = 'hi';
          gitea.branches
            ..clear()
            ..add('develop');

          await expectLater(store.listTree(), throwsBranchMissing());
        });

        test('a listing that fails for another reason is rethrown as it came', () async {
          gitea.files['budget/a.yaml'] = 'a';
          gitea.failWith['/api/v1/repos/alice/budget/contents/'] = 403;

          await expectLater(
            store.listTree(),
            throwsA(isA<RemoteRequestFailed>()
                .having((e) => e.status, 'status', 403)
                .having((e) => e.detail, 'detail', 'forced 403')),
          );
        });

        test('a renamed repository is an error naming the new path', () async {
          gitea.files['budget/a.yaml'] = 'a';
          gitea.renamedTo = 'alice/money';

          await expectLater(
            store.listTree(),
            throwsRepositoryChanged(
              RepositoryChange.renamed,
              'alice/budget was renamed to alice/money. Create a new vault for it.',
              newName: 'alice/money',
            ),
          );
          expect(gitea.calls, ['GET /api/v1/repos/alice/budget', 'GET /api/v1/repositories/42']);
        });

        test('a renamed repository whose new name cannot be found has moved', () async {
          gitea.files['budget/a.yaml'] = 'a';
          gitea.renamedTo = 'alice/money';
          gitea.failWith['/api/v1/repositories/'] = 500;

          await expectLater(
            store.listTree(),
            throwsRepositoryChanged(RepositoryChange.moved, 'alice/budget has moved. Create a new vault for it.'),
          );
          expect(gitea.calls.last, 'GET /api/v1/repositories/42');
        });

        test('a different repository at the same path is an error, even when empty', () async {
          gitea.files['budget/a.yaml'] = 'a';
          gitea.recreatedId = 99;

          await expectLater(
            store.listTree(),
            throwsRepositoryChanged(
              RepositoryChange.replaced,
              'alice/budget is no longer the repository this vault was created with. Create a new vault.',
            ),
          );
          expect(gitea.calls, ['GET /api/v1/repos/alice/budget']);
        });

        test('a missing repository is an error', () async {
          gitea.files['budget/a.yaml'] = 'a';
          gitea.repo = 'savings'; // the only repository left on the server

          await expectLater(
            store.listTree(),
            throwsRepositoryChanged(
              RepositoryChange.missing,
              'Repository alice/budget was not found. It may have been renamed or deleted.',
            ),
          );
          expect(gitea.calls, ['GET /api/v1/repos/alice/budget']);
        });

        test('a 120-file folder lists completely', () async {
          final names = [for (var i = 0; i < 120; i++) 'period-${i.toString().padLeft(3, '0')}.yaml'];
          for (final name in names) {
            gitea.files['budget/$name'] = 'id: $name\n';
          }

          final tree = await store.listTree();

          expect(tree, hasLength(120));
          expect(tree, {for (final name in names) name: gitBlobSha('id: $name\n')});
        });
      });

      group('read', () {
        test('returns the content and its sha as the version', () async {
          gitea.files['budget/a.yaml'] = 'id: p1\n';

          final file = await store.read('a.yaml');

          expect(file.content, 'id: p1\n');
          expect(file.version, gitBlobSha('id: p1\n'));
        });
      });

      group('writeBatch', () {
        test('maps creates, updates and deletes with their sha', () async {
          gitea.files['budget/old.yaml'] = 'old';
          gitea.files['budget/gone.yaml'] = 'gone';

          await store.writeBatch([
            const RemotePut(name: 'new.yaml', content: 'new', expectedVersion: null),
            RemotePut(name: 'old.yaml', content: 'changed', expectedVersion: gitBlobSha('old')),
            RemoteDelete(name: 'gone.yaml', expectedVersion: gitBlobSha('gone')),
          ]);

          expect(posts(), ['POST /api/v1/repos/alice/budget/contents']);
          expect(gitea.commitBodies.single['branch'], 'main');
          expect(gitea.commitBodies.single['files'], [
            {'operation': 'create', 'path': 'budget/new.yaml', 'content': 'bmV3'},
            {'operation': 'update', 'path': 'budget/old.yaml', 'content': 'Y2hhbmdlZA==', 'sha': gitBlobSha('old')},
            {'operation': 'delete', 'path': 'budget/gone.yaml', 'sha': gitBlobSha('gone')},
          ]);
          expect(gitea.files, {'budget/new.yaml': 'new', 'budget/old.yaml': 'changed'});
        });

        test('a create whose name already exists is a conflict', () async {
          gitea.files['budget/a.yaml'] = 'theirs';

          await expectLater(
            store.writeBatch([const RemotePut(name: 'a.yaml', content: 'mine', expectedVersion: null)]),
            throwsConflict(['a.yaml']),
          );
          expect(posts(), isEmpty);
          expect(gitea.files['budget/a.yaml'], 'theirs');
        });

        test('an update whose expected version is stale is a conflict', () async {
          gitea.files['budget/a.yaml'] = 'v2';

          await expectLater(
            store.writeBatch([RemotePut(name: 'a.yaml', content: 'v3', expectedVersion: gitBlobSha('v1'))]),
            throwsConflict(['a.yaml']),
          );
          expect(posts(), isEmpty);
        });

        test('an update of a file that is gone is a conflict', () async {
          gitea.files['budget/other.yaml'] = 'o';

          await expectLater(
            store.writeBatch([RemotePut(name: 'a.yaml', content: 'x', expectedVersion: gitBlobSha('v1'))]),
            throwsConflict(['a.yaml']),
          );
          expect(posts(), isEmpty);
        });

        test('a delete of a file that is gone is a conflict', () async {
          gitea.files['budget/other.yaml'] = 'o';

          await expectLater(
            store.writeBatch([RemoteDelete(name: 'a.yaml', expectedVersion: gitBlobSha('v1'))]),
            throwsConflict(['a.yaml']),
          );
          expect(posts(), isEmpty);
        });

        test('a delete whose expected version is stale is a conflict', () async {
          gitea.files['budget/a.yaml'] = 'v2';

          await expectLater(
            store.writeBatch([RemoteDelete(name: 'a.yaml', expectedVersion: gitBlobSha('v1'))]),
            throwsConflict(['a.yaml']),
          );
          expect(posts(), isEmpty);
          expect(gitea.files['budget/a.yaml'], 'v2');
        });

        test('drops puts whose content is already there', () async {
          gitea.files['budget/same.yaml'] = 'same';
          gitea.files['budget/diff.yaml'] = 'one';

          final versions = await store.writeBatch([
            RemotePut(name: 'same.yaml', content: 'same', expectedVersion: gitBlobSha('same')),
            RemotePut(name: 'diff.yaml', content: 'two', expectedVersion: gitBlobSha('one')),
          ]);

          expect(versions, {'same.yaml': gitBlobSha('same'), 'diff.yaml': gitBlobSha('two')});
          expect(
            [for (final f in gitea.commitBodies.single['files'] as List) (f as Map)['path']],
            ['budget/diff.yaml'],
          );
          expect(gitea.files, {'budget/same.yaml': 'same', 'budget/diff.yaml': 'two'});
        });

        test('an all-identical batch sends nothing', () async {
          gitea.files['budget/same.yaml'] = 'same';

          final versions = await store.writeBatch([
            RemotePut(name: 'same.yaml', content: 'same', expectedVersion: gitBlobSha('same')),
          ]);

          expect(versions, {'same.yaml': gitBlobSha('same')});
          expect(posts(), isEmpty);
          expect(gitea.emptyCommits, 0);
          expect(gitea.commitMessages, isEmpty);
        });

        test('the first commit into an empty repository creates the branch', () async {
          gitea.empty = true;

          await store.writeBatch([const RemotePut(name: 'a.yaml', content: 'a', expectedVersion: null)]);

          expect(gitea.empty, isFalse);
          expect(gitea.branches, ['main']);
          expect(gitea.files, {'budget/a.yaml': 'a'});
        });

        test('a stale sha refused by the server is a conflict', () async {
          gitea.files['budget/a.yaml'] = 'v1';
          gitea.files['budget/c.yaml'] = 'c';
          gitea.beforeCommit = () => gitea.files['budget/a.yaml'] = 'theirs';

          await expectLater(
            store.writeBatch([
              const RemotePut(name: 'n.yaml', content: 'n', expectedVersion: null),
              RemotePut(name: 'a.yaml', content: 'mine', expectedVersion: gitBlobSha('v1')),
              RemoteDelete(name: 'c.yaml', expectedVersion: gitBlobSha('c')),
            ]),
            throwsConflict(['a.yaml', 'c.yaml']),
          );
          expect(posts(), hasLength(1));
          expect(gitea.files, {'budget/a.yaml': 'theirs', 'budget/c.yaml': 'c'});
        });

        test('an already-existing create refused by the server is a conflict', () async {
          gitea.files['budget/a.yaml'] = 'v1';
          gitea.beforeCommit = () => gitea.files['budget/n.yaml'] = 'theirs';

          await expectLater(
            store.writeBatch([
              const RemotePut(name: 'n.yaml', content: 'mine', expectedVersion: null),
              RemotePut(name: 'a.yaml', content: 'v2', expectedVersion: gitBlobSha('v1')),
            ]),
            throwsConflict(['n.yaml']),
          );
          expect(gitea.files, {'budget/a.yaml': 'v1', 'budget/n.yaml': 'theirs'});
        });

        test('a branch removed mid-push is named', () async {
          gitea.files['README.md'] = 'hi';
          gitea.branches.add('develop');
          gitea.beforeCommit = () => gitea.branches.remove('main');

          await expectLater(
            store.writeBatch([const RemotePut(name: 'a.yaml', content: 'a', expectedVersion: null)]),
            throwsBranchMissing(),
          );
          expect(posts(), hasLength(1));
        });

        test('a refused push is RemotePushRefused, with what to check in its text', () async {
          gitea.writeScope = false;
          Object? caught;
          try {
            await store.writeBatch([const RemotePut(name: 'a.yaml', content: 'a', expectedVersion: null)]);
          } catch (e) {
            caught = e;
          }

          const reason = 'token does not have at least one of required scope(s), required=[write:repository]';
          expect(
            caught,
            isA<RemotePushRefused>()
                .having((e) => e.provider, 'provider', RemoteProvider.gitea)
                .having((e) => e.branch, 'branch', 'main')
                .having((e) => e.detail, 'detail', reason),
          );
          expect(
            syncProblemText(enL10n, caught! as RemotePushRefused),
            "The server refused the push to 'main': $reason. "
            'Check that the token has write:repository and the branch is not protected.',
          );
          // A refused push is a plain "Sync failed": the next retry may work
          // after the user changes the branch or the token, so it is neither
          // "Needs attention" nor "Offline".
          final failure = SyncFailure.from(caught);
          expect(failure.needsAttention, isFalse);
          expect(failure.isOffline, isFalse);
        });

        test('a refused push whose answer has no message is worded with the status', () async {
          final refusing = GiteaRemoteStore(
            api: GiteaApi(
              client: MockClient((request) async {
                if (request.method == 'POST') return http.Response('', 403);
                final copy = http.Request(request.method, request.url)
                  ..headers.addAll(request.headers)
                  ..bodyBytes = request.bodyBytes;
                return http.Response.fromStream(await gitea.client.send(copy));
              }),
              baseUrl: FakeGitea.baseUrl,
              token: gitea.validToken,
            ),
            settings: const GiteaSettings(
              baseUrl: FakeGitea.baseUrl,
              owner: 'alice',
              repo: 'budget',
              repoId: 42,
              branch: 'main',
              folder: 'budget',
            ),
          );
          Object? caught;
          try {
            await refusing.writeBatch([const RemotePut(name: 'a.yaml', content: 'a', expectedVersion: null)]);
          } catch (e) {
            caught = e;
          }

          expect(caught, isA<RemotePushRefused>().having((e) => e.detail, 'detail', 'HTTP 403'));
          expect(
            syncProblemText(enL10n, caught! as RemotePushRefused),
            "The server refused the push to 'main': HTTP 403. "
            'Check that the token has write:repository and the branch is not protected.',
          );
        });

        test('a rejected commit that is not a refusal is rethrown as it came', () async {
          gitea.failWith['POST /api/v1/repos/alice/budget/contents'] = 500;

          await expectLater(
            store.writeBatch([const RemotePut(name: 'a.yaml', content: 'a', expectedVersion: null)]),
            throwsA(isA<RemoteRequestFailed>()
                .having((e) => e.provider, 'provider', RemoteProvider.gitea)
                .having((e) => e.status, 'status', 500)
                .having((e) => e.needsAttention, 'needsAttention', isFalse)),
          );
        });

        test('a push never reaches a renamed repository', () async {
          gitea.files['budget/a.yaml'] = 'a';
          gitea.renamedTo = 'alice/money';

          await expectLater(
            store.writeBatch([RemotePut(name: 'a.yaml', content: 'b', expectedVersion: gitBlobSha('a'))]),
            throwsRepositoryChanged(
              RepositoryChange.renamed,
              'alice/budget was renamed to alice/money. Create a new vault for it.',
              newName: 'alice/money',
            ),
          );
          expect(posts(), isEmpty);
          expect(gitea.files, {'budget/a.yaml': 'a'});
        });

        test('a push never reaches a repository recreated at the same path', () async {
          gitea.recreatedId = 99;

          await expectLater(
            store.writeBatch([const RemotePut(name: 'a.yaml', content: 'a', expectedVersion: null)]),
            throwsRepositoryChanged(
              RepositoryChange.replaced,
              'alice/budget is no longer the repository this vault was created with. Create a new vault.',
            ),
          );
          expect(posts(), isEmpty);
          expect(gitea.recreatedCommits, isEmpty);
        });

        test('returns gitBlobSha versions', () async {
          gitea.files['budget/old.yaml'] = 'old';

          final versions = await store.writeBatch([
            const RemotePut(name: 'new.yaml', content: 'новый\n', expectedVersion: null),
            RemotePut(name: 'old.yaml', content: 'changed\n', expectedVersion: gitBlobSha('old')),
          ]);

          expect(versions, {'new.yaml': gitBlobSha('новый\n'), 'old.yaml': gitBlobSha('changed\n')});
          expect(await store.listTree(), versions);
        });

        test('commit message counts files', () async {
          gitea.files['budget/same.yaml'] = 'same';

          await store.writeBatch([const RemotePut(name: 'a.yaml', content: 'a', expectedVersion: null)]);
          await store.writeBatch([
            const RemotePut(name: 'b.yaml', content: 'b', expectedVersion: null),
            const RemotePut(name: 'c.yaml', content: 'c', expectedVersion: null),
            RemotePut(name: 'same.yaml', content: 'same', expectedVersion: gitBlobSha('same')),
          ]);

          expect(gitea.commitMessages, ['FlatPlan sync: 1 file', 'FlatPlan sync: 2 files']);
          expect(GiteaRemoteStore.commitMessage(1), 'FlatPlan sync: 1 file');
          expect(GiteaRemoteStore.commitMessage(2), 'FlatPlan sync: 2 files');
        });
      });
    });
  }
}
