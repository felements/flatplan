@Tags(['integration'])
library;

import 'package:flatplan/src/sync/git_host/git_blob.dart';
import 'package:flatplan/src/sync/github/github_api.dart';
import 'package:flatplan/src/sync/github/github_remote_store.dart';
import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/github.dart';
import 'support/github_admin.dart';
import 'support/store_contract.dart';

/// Answers every head lookup with one captured earlier, so the store builds
/// its push on a head that has since moved and only GitHub's fast-forward
/// check can catch it.
class _StaleHeadApi extends GitHubApi {
  final String staleHead;

  _StaleHeadApi(GitHubApi live, this.staleHead)
    : super(client: live.client, token: live.token, baseUrl: live.baseUrl, timeout: live.timeout);

  @override
  Future<String?> head(String owner, String repo, String branch) async => staleHead;
}

void main() {
  final gitHub = GitHubIntegration.load();

  group('GitHub store', skip: gitHubSkipReason(gitHub), () {
    // Each test on a new branch of the probe repository with no files, in
    // place of `main`, which is never written.
    runStoreContract('github', () async {
      final admin = GitHubAdmin(gitHub!);
      final String testBranch;
      try {
        testBranch = await admin.createEmptyBranch();
      } on Object {
        admin.close();
        rethrow;
      }
      return StoreHarness(
        store: admin.store(branch: testBranch),
        storeFor: ({String folder = 'budget', String branch = 'main'}) =>
            admin.store(branch: branch == 'main' ? testBranch : branch, folder: folder),
        putRemote: (path, content) => admin.putFile(testBranch, path, content),
        head: () => admin.headCommit(testBranch),
        startsWithoutCommits: false,
        dispose: () async {
          try {
            await admin.deleteBranch(testBranch);
          } finally {
            admin.close();
          }
        },
      );
    });

    // Each test on a new, empty repository, as a vault on a repository made
    // for it starts out.
    runStoreContract('github fresh repository', skip: gitHubAdminSkipReason(gitHub), () async {
      final admin = GitHubAdmin(gitHub!);
      final GitHubRepo repo;
      try {
        repo = await admin.createRepo();
      } on Object {
        admin.close();
        rethrow;
      }
      return StoreHarness(
        store: admin.storeOn(repo),
        storeFor: ({String folder = 'budget', String branch = 'main'}) =>
            admin.storeOn(repo, folder: folder, branch: branch),
        putRemote: (path, content) => admin.putFile('main', path, content, repo: repo),
        head: () => admin.headCommit('main', repo: repo),
        firstPushLandsOneFile: true,
        dispose: () async {
          try {
            await admin.deleteRepo(repo.name);
          } finally {
            admin.close();
          }
        },
      );
    });

    // The first push into an empty repository lands the first file by name
    // and leaves the rest to the engine's retry (spec §4, step 6). The
    // contract above writes its multi-file batches through that retry.
    group('github fresh repository first push', skip: gitHubAdminSkipReason(gitHub), () {
      late GitHubAdmin admin;
      late GitHubRepo repo;

      setUp(() async {
        admin = GitHubAdmin(gitHub!);
        addTearDown(admin.close);
        repo = await admin.createRepo();
        addTearDown(() => admin.deleteRepo(repo.name));
      });

      test('a multi-file push lands the first file in one commit and conflicts for the rest', () async {
        final store = admin.storeOn(repo);

        await expectLater(
          store.writeBatch([
            const RemotePut(name: 'c.yaml', content: 'c', expectedVersion: null),
            const RemotePut(name: 'a.yaml', content: 'a', expectedVersion: null),
            const RemotePut(name: 'b.yaml', content: 'b', expectedVersion: null),
          ]),
          throwsA(isA<RemoteConflict>().having((c) => c.names, 'names', ['b.yaml', 'c.yaml'])),
        );

        expect(await store.listTree(), {'a.yaml': gitBlobSha('a')});
        final head = (await admin.headCommit('main', repo: repo))!;
        expect(
          (await admin.commitInfo(head, repo: repo)).parents,
          isEmpty,
          reason: 'one commit, the first of the branch',
        );
        expect(await admin.commitMessages('main', repo: repo), ['FlatPlan sync: 1 file']);
      });
    });

    // GitHub refuses a tree with no entries (422 for an empty list, 404 when a
    // delete takes the last file), so the push that deletes the last files of
    // the repository commits git's empty tree instead. The contract does not
    // cover it: its tests leave other files, or none to delete.
    group('github last file', () {
      late GitHubAdmin admin;
      late String branch;

      setUp(() async {
        admin = GitHubAdmin(gitHub!);
        addTearDown(admin.close);
        branch = await admin.createEmptyBranch();
        addTearDown(() => admin.deleteBranch(branch));
      });

      test('deleting the only file of the repository commits the empty tree, one commit per write', () async {
        final store = admin.store(branch: branch);
        final start = (await admin.headCommit(branch))!;

        final created = await store.writeBatch([const RemotePut(name: 'a.yaml', content: 'a', expectedVersion: null)]);
        final afterPut = (await admin.headCommit(branch))!;
        expect(created, {'a.yaml': gitBlobSha('a')});
        expect(await store.listTree(), {'a.yaml': gitBlobSha('a')});
        expect((await admin.commitInfo(afterPut)).parents, [start]);

        final deleted = await store.writeBatch([RemoteDelete(name: 'a.yaml', expectedVersion: created['a.yaml']!)]);
        final afterDelete = (await admin.headCommit(branch))!;

        expect(deleted, isEmpty);
        expect(await store.listTree(), isEmpty);
        final last = await admin.commitInfo(afterDelete);
        expect(last.parents, [afterPut]);
        expect(last.tree, gitEmptyTreeSha);
      });

      test('deleting the last file of the folder keeps a file elsewhere, through an ordinary tree', () async {
        await admin.putFile(branch, 'keep.txt', 'k');
        final store = admin.store(branch: branch);
        final created = await store.writeBatch([const RemotePut(name: 'a.yaml', content: 'a', expectedVersion: null)]);
        final afterPut = (await admin.headCommit(branch))!;

        await store.writeBatch([RemoteDelete(name: 'a.yaml', expectedVersion: created['a.yaml']!)]);

        expect(await store.listTree(), isEmpty);
        final last = await admin.commitInfo((await admin.headCommit(branch))!);
        expect(last.parents, [afterPut]);
        expect(last.tree, isNot(gitEmptyTreeSha));
      });
    });

    group('github moved head', () {
      late GitHubAdmin admin;
      late String branch;

      setUp(() async {
        admin = GitHubAdmin(gitHub!);
        addTearDown(admin.close);
        branch = await admin.createEmptyBranch();
        addTearDown(() => admin.deleteBranch(branch));
      });

      test('the server refuses a push built on a moved head', () async {
        final store = admin.store(branch: branch);
        final versions = await store.writeBatch([
          const RemotePut(name: 'a.yaml', content: 'v1', expectedVersion: null),
        ]);
        final stale = await admin.headCommit(branch);
        await admin.putFile(branch, 'budget/a.yaml', 'theirs');
        final moved = await admin.headCommit(branch);
        expect(moved, isNot(stale));
        final staleStore = GitHubRemoteStore(api: _StaleHeadApi(store.api, stale!), settings: store.settings);

        await expectLater(
          staleStore.writeBatch([
            RemotePut(name: 'a.yaml', content: 'mine', expectedVersion: versions['a.yaml']),
            const RemotePut(name: 'n.yaml', content: 'n', expectedVersion: null),
          ]),
          throwsA(isA<RemoteConflict>().having((c) => c.names, 'names', ['a.yaml', 'n.yaml'])),
        );
        // GitHub refused to move the branch: nothing of the batch landed.
        expect(await admin.headCommit(branch), moved);
        expect(await store.listTree(), {'a.yaml': gitBlobSha('theirs')});
      });
    });
  });
}
