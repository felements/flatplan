@Tags(['integration'])
library;

import 'package:flatplan/src/sync/conflict_policy.dart';
import 'package:flatplan/src/sync/github/github_api.dart';
import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/gitea_admin.dart';
import 'support/github.dart';
import 'support/github_admin.dart';
import 'support/gitlab_admin.dart';
import 'support/servers.dart';
import 'support/sync_device.dart';

/// Two devices, each with its own mirror, journal and engine, syncing one
/// repository on a real server.
void main() {
  final servers = IntegrationServers.load();
  final fingerprint = servers?.fingerprint ?? '';
  final gitHub = GitHubIntegration.load();

  /// The tests, each on a repository of its own: [newRepository] makes one
  /// and returns how to open a store on it.
  void engineTests(Future<RemoteStore Function()> Function() newRepository) {
    late RemoteStore Function() storeOnRepository;
    late SyncDevice a;
    late SyncDevice b;

    setUp(() async {
      storeOnRepository = await newRepository();
      a = SyncDevice(storeOnRepository());
      b = SyncDevice(storeOnRepository());
    });

    test('a push from one device pulls into another', () async {
      await a.app.writeString('2026-09-september.yaml', period('2026-09-01T00:00:00', note: 'Café – 5 €'));
      await a.app.writeString('2026-10-october.yaml', period('2026-10-01T00:00:00'));
      expect(await a.engine.push(), isNull);

      expect(await b.engine.pull(), isNull);
      expect(b.files, a.files);

      await a.app.writeString('2026-09-september.yaml', period('2026-09-02T00:00:00', note: 'edited'));
      await a.app.delete('2026-10-october.yaml');
      expect(await a.engine.push(), isNull);

      expect(await b.engine.pull(), isNull);
      expect(b.files, {'2026-09-september.yaml': period('2026-09-02T00:00:00', note: 'edited')});
      expect(a.journal.dirty, isEmpty);
      expect(b.journal.dirty, isEmpty);
    });

    test('concurrent edits keep the newest and a conflict copy', () async {
      await a.app.writeString('a.yaml', period('2026-09-01T00:00:00', note: 'base'));
      expect(await a.engine.push(), isNull);
      expect(await b.engine.pull(), isNull);

      final older = period('2026-09-03T00:00:00', note: 'older edit on A');
      final newer = period('2026-09-05T00:00:00', note: 'newer edit on B');
      await a.app.writeString('a.yaml', older);
      await b.app.writeString('a.yaml', newer);
      expect(await a.engine.push(), isNull);
      // B pulls A's edit first, keeps its own newer one and pushes A's
      // as the conflict copy.
      expect(await b.engine.push(), isNull);
      expect(await a.engine.pull(), isNull);

      final copy = conflictFileName('a.yaml', SyncDevice.now);
      for (final (label, device) in [('A', a), ('B', b)]) {
        expect(device.files, {'a.yaml': newer, copy: older}, reason: label);
        expect(device.journal.dirty, isEmpty, reason: label);
      }
      expect((await storeOnRepository().listTree()).keys, unorderedEquals(['a.yaml', copy]));
    });
  }

  group('engine end to end', () {
    for (final server in serversToDeclare(servers, 'gitea')) {
      group(server.target, skip: skipReason(servers, 'gitea'), () {
        late GiteaAdmin admin;

        setUp(() {
          admin = GiteaAdmin(server, fingerprint);
          addTearDown(admin.close);
        });

        engineTests(() async {
          final repo = await admin.createRepo();
          return () => admin.store(repo);
        });
      });
    }

    for (final server in serversToDeclare(servers, 'gitlab')) {
      group(server.target, skip: skipReason(servers, 'gitlab'), () {
        late GitLabAdmin admin;

        setUp(() {
          admin = GitLabAdmin(server, fingerprint);
          addTearDown(admin.close);
        });

        engineTests(() async {
          final project = await admin.createProject();
          return () => admin.store(project);
        });
      });
    }

    // On a new branch of the probe repository with no files, in place of a
    // new repository: `main` is never written.
    group('github', skip: gitHubSkipReason(gitHub), () {
      late GitHubAdmin admin;

      setUp(() {
        admin = GitHubAdmin(gitHub!);
        addTearDown(admin.close);
      });

      engineTests(() async {
        final branch = await admin.createEmptyBranch();
        addTearDown(() => admin.deleteBranch(branch));
        return () => admin.store(branch: branch);
      });
    });

    // A new, empty repository takes a first sync of several files in two
    // commits: the first file by name through the contents API, the rest on
    // the engine's retry.
    group('github fresh repository', skip: gitHubAdminSkipReason(gitHub), () {
      late GitHubAdmin admin;
      late GitHubRepo repo;

      setUp(() async {
        admin = GitHubAdmin(gitHub!);
        addTearDown(admin.close);
        repo = await admin.createRepo();
        addTearDown(() => admin.deleteRepo(repo.name));
      });

      test('a first sync of three files takes two commits and reaches another device', () async {
        final a = SyncDevice(admin.storeOn(repo));
        final b = SyncDevice(admin.storeOn(repo));
        const names = ['2026-09-september.yaml', '2026-10-october.yaml', '2026-11-november.yaml'];
        for (final name in names.reversed) {
          await a.app.writeString(name, period('2026-09-01T00:00:00', note: name));
        }

        expect(await a.engine.push(), isNull);

        expect(await admin.commitMessages('main', repo: repo), ['FlatPlan sync: 1 file', 'FlatPlan sync: 2 files']);
        expect((await admin.storeOn(repo).listTree()).keys, unorderedEquals(names));
        expect(await admin.storeOn(repo, folder: '').listTree(), isEmpty, reason: 'nothing outside the folder');
        for (final (label, files) in [('remote', (await admin.storeOn(repo).listTree()).keys), ('A', a.files.keys)]) {
          expect(files.where((name) => name.contains('.conflict-')), isEmpty, reason: label);
        }
        expect(a.journal.dirty, isEmpty);

        expect(await b.engine.pull(), isNull);

        expect(b.files, a.files);
        expect(b.files.keys, unorderedEquals(names));
        expect(b.journal.dirty, isEmpty);
      });
    });
  });
}
