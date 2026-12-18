@Tags(['integration'])
library;

import 'package:flatplan/src/components/sync_texts.dart';
import 'package:flatplan/src/sync/gitea/gitea_api.dart';
import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flatplan/src/sync/sync_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/localized_app.dart';
import 'support/gitea_admin.dart';
import 'support/servers.dart';
import 'support/sync_device.dart';

/// The engine deletes mirror files it no longer sees on the remote, so a
/// renamed or recreated repository must be an error, never an empty tree.
/// These rename and recreate repositories the way a user would in the web
/// UI.
void main() {
  final servers = IntegrationServers.load();
  final fingerprint = servers?.fingerprint ?? '';

  group('Gitea repository identity', skip: skipReason(servers, 'gitea'), () {
    for (final server in serversToDeclare(servers, 'gitea')) {
      group(server.target, () {
        late GiteaAdmin admin;

        setUp(() {
          admin = GiteaAdmin(server, fingerprint);
          addTearDown(admin.close);
        });

        Matcher repositoryChanged(RepositoryChange change, String text) => isA<RemoteRepositoryChanged>()
            .having((e) => e.provider, 'provider', RemoteProvider.gitea)
            .having((e) => e.change, 'change', change)
            .having((e) => syncProblemText(enL10n, e), 'text', text)
            .having((e) => SyncFailure.from(e).needsAttention, 'needsAttention', isTrue);

        Matcher renamed(RepoSummary repo, String newName) => repositoryChanged(
          RepositoryChange.renamed,
          '${repo.fullName} was renamed to ${server.username}/$newName. Create a new vault for it.',
        );

        Matcher noLongerTheRepository(RepoSummary repo) => repositoryChanged(
          RepositoryChange.replaced,
          '${repo.fullName} is no longer the repository this vault was created with. Create a new vault.',
        );

        const put = RemotePut(name: 'b.yaml', content: 'b', expectedVersion: null);

        test('a renamed repository is an error naming the new path', () async {
          final repo = await admin.createRepo();
          final store = admin.store(repo);
          await store.writeBatch([const RemotePut(name: 'a.yaml', content: 'a', expectedVersion: null)]);
          final newName = '${repo.name}-renamed';
          await admin.renameRepo(repo.name, newName);
          final head = await admin.headCommit(newName, 'main');

          await expectLater(store.listTree(), throwsA(renamed(repo, newName)));
          await expectLater(store.writeBatch([put]), throwsA(renamed(repo, newName)));
          expect(await admin.headCommit(newName, 'main'), head);
        });

        test('a repository recreated at the old name is an error', () async {
          final repo = await admin.createRepo();
          final store = admin.store(repo);
          await store.writeBatch([const RemotePut(name: 'a.yaml', content: 'a', expectedVersion: null)]);
          await admin.renameRepo(repo.name, '${repo.name}-renamed');
          final recreated = await admin.createRepo(name: repo.name);
          expect(recreated.id, isNot(repo.id));
          expect(recreated.empty, isTrue);

          await expectLater(store.listTree(), throwsA(noLongerTheRepository(repo)));
          await expectLater(store.writeBatch([put]), throwsA(noLongerTheRepository(repo)));
          expect(await admin.headCommit(repo.name, 'main'), isNull, reason: 'nothing reached the new repository');
        });

        test('the engine keeps the mirror when the repository changed', () async {
          final repo = await admin.createRepo();
          final device = SyncDevice(admin.store(repo));
          await device.app.writeString('2026-09-september.yaml', period('2026-09-01T00:00:00'));
          expect(await device.engine.push(), isNull);
          expect(await device.engine.pull(), isNull);

          final newName = '${repo.name}-renamed';
          await admin.renameRepo(repo.name, newName);
          final afterRename = await device.engine.pull();

          expect(afterRename, isNotNull);
          expect(afterRename!.needsAttention, isTrue);
          expect(afterRename.isOffline, isFalse);
          expect(syncProblemText(enL10n, afterRename.problem), contains('was renamed to ${server.username}/$newName'));
          expect(device.files.keys, ['2026-09-september.yaml']);
          expect(device.journal.baseline.keys, ['2026-09-september.yaml']);

          await admin.createRepo(name: repo.name);
          final afterRecreate = await device.engine.pull();

          expect(afterRecreate, isNotNull);
          expect(afterRecreate!.needsAttention, isTrue);
          expect(syncProblemText(enL10n, afterRecreate.problem), contains('is no longer the repository this vault was created with'));
          expect(device.files.keys, ['2026-09-september.yaml']);
          expect(device.journal.baseline.keys, ['2026-09-september.yaml']);

          // A local edit stays local rather than seeding the new repository.
          await device.app.writeString('2026-10-october.yaml', period('2026-10-01T00:00:00'));
          final pushed = await device.engine.push();

          expect(pushed!.needsAttention, isTrue);
          expect(device.files.keys, unorderedEquals(['2026-09-september.yaml', '2026-10-october.yaml']));
          expect(device.journal.dirty, contains('2026-10-october.yaml'));
          expect(await admin.headCommit(repo.name, 'main'), isNull);
        });
      });
    }
  });
}
