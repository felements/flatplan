@Tags(['integration'])
library;

import 'package:flatplan/src/components/sync_texts.dart';
import 'package:flatplan/src/sync/github/github_api.dart';
import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flatplan/src/sync/sync_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/localized_app.dart';
import 'support/github.dart';
import 'support/github_admin.dart';
import 'support/sync_device.dart';

/// The engine deletes mirror files it no longer sees on the remote, so a
/// renamed repository must be an error, never an empty tree. These rename a
/// repository the way a user would in the web UI, which takes a repository
/// of its own: they run only with the admin token.
void main() {
  final gitHub = GitHubIntegration.load();

  group('GitHub repository identity', skip: gitHubAdminSkipReason(gitHub), () {
    late GitHubAdmin admin;
    late GitHubRepo repo;

    /// What the repository is called now, which is what gets deleted.
    late String currentName;

    setUp(() async {
      admin = GitHubAdmin(gitHub!);
      addTearDown(admin.close);
      repo = await admin.createRepo();
      currentName = repo.name;
      addTearDown(() => admin.deleteRepo(currentName));
    });

    /// Renames the repository, and returns it under its new name.
    Future<GitHubRepo> rename() async {
      final newName = '${repo.name}-renamed';
      await admin.renameRepo(repo.name, newName);
      currentName = newName;
      return GitHubRepo(
        id: repo.id,
        name: newName,
        fullName: '${repo.owner}/$newName',
        defaultBranch: repo.defaultBranch,
        isPrivate: repo.isPrivate,
        archived: repo.archived,
        canPush: repo.canPush,
      );
    }

    Matcher renamedTo(GitHubRepo moved) => isA<RemoteRepositoryChanged>()
        .having((e) => e.provider, 'provider', RemoteProvider.github)
        .having((e) => e.change, 'change', RepositoryChange.renamed)
        .having(
          (e) => syncProblemText(enL10n, e),
          'text',
          '${repo.fullName} was renamed to ${moved.fullName}. Create a new vault for it.',
        )
        .having((e) => SyncFailure.from(e).needsAttention, 'needsAttention', isTrue);

    test('a renamed repository is an error naming the new path', () async {
      final store = admin.storeOn(repo);
      await store.writeBatch([const RemotePut(name: 'a.yaml', content: 'a', expectedVersion: null)]);
      final moved = await rename();
      final head = await admin.headCommit('main', repo: moved);
      expect(head, isNotNull);

      await expectLater(store.listTree(), throwsA(renamedTo(moved)));
      await expectLater(
        store.writeBatch([const RemotePut(name: 'b.yaml', content: 'b', expectedVersion: null)]),
        throwsA(renamedTo(moved)),
      );
      expect(await admin.headCommit('main', repo: moved), head, reason: 'nothing reached the renamed repository');
    });

    test('the mirror survives a sync against a renamed repository', () async {
      final device = SyncDevice(admin.storeOn(repo));
      await device.app.writeString('2026-09-september.yaml', period('2026-09-01T00:00:00'));
      expect(await device.engine.push(), isNull);
      expect(await device.engine.pull(), isNull);
      final mirror = Map.of(device.files);
      final moved = await rename();
      final head = await admin.headCommit('main', repo: moved);

      final pulled = await device.engine.pull();

      expect(pulled, isNotNull);
      expect(pulled!.needsAttention, isTrue);
      expect(pulled.isOffline, isFalse);
      expect(syncProblemText(enL10n, pulled.problem), contains('was renamed to ${moved.fullName}'));
      expect(device.files, mirror);
      expect(device.journal.baseline.keys, ['2026-09-september.yaml']);

      // A local edit stays local rather than reaching the renamed repository.
      await device.app.writeString('2026-10-october.yaml', period('2026-10-01T00:00:00'));
      final pushed = await device.engine.push();

      expect(pushed, isNotNull);
      expect(pushed!.needsAttention, isTrue);
      expect(syncProblemText(enL10n, pushed.problem), contains('was renamed to ${moved.fullName}'));
      expect(device.files.keys, unorderedEquals(['2026-09-september.yaml', '2026-10-october.yaml']));
      expect(device.journal.dirty, contains('2026-10-october.yaml'));
      expect(await admin.headCommit('main', repo: moved), head, reason: 'nothing reached the renamed repository');
    });
  });
}
