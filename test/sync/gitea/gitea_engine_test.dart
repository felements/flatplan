import 'dart:io' show SocketException;

import 'package:flatplan/src/components/sync_texts.dart';
import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flatplan/src/sync/conflict_policy.dart';
import 'package:flatplan/src/sync/gitea/gitea_api.dart';
import 'package:flatplan/src/sync/gitea/gitea_remote_store.dart';
import 'package:flatplan/src/sync/gitea/gitea_settings.dart';
import 'package:flatplan/src/sync/sync_engine.dart';
import 'package:flatplan/src/sync/sync_journal.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/localized_app.dart';
import 'fake_gitea.dart';

final fixedNow = DateTime(2026, 9, 16, 14, 32);

String period(String lastModified, {String note = ''}) =>
    'id: p1\nlast_modified: $lastModified\nnote: $note\n';

void main() {
  for (final flavor in GiteaFlavor.values) {
    group(flavor.name, () {
      late FakeGitea gitea;
      late Map<String, String> files;
      late MemoryWorkspace app;
      late SyncJournal journal;
      late SyncEngine engine;

      setUp(() {
        gitea = FakeGitea(flavor: flavor);
        files = {};
        journal = SyncJournal();
        app = MemoryWorkspace(files: files, changeListener: journal);
        final store = GiteaRemoteStore(
          api: GiteaApi(client: gitea.client, baseUrl: FakeGitea.baseUrl, token: gitea.validToken),
          settings: const GiteaSettings(
            baseUrl: FakeGitea.baseUrl,
            owner: 'alice',
            repo: 'budget',
            repoId: 42,
            branch: 'main',
            folder: 'budget',
          ),
        );
        engine = SyncEngine(
          mirror: MemoryWorkspace(files: files),
          remote: store,
          journal: journal,
          policy: ConflictPolicy(
            timestampOf: periodLastModified,
            derivedFiles: {'current_stats.md'},
            now: () => fixedNow,
          ),
        );
      });

      test('first pull mirrors the folder and ignores other paths', () async {
        gitea.files['budget/a.yaml'] = period('2026-09-01T00:00:00');
        gitea.files['README.md'] = 'not a period';

        expect(await engine.pull(), isNull);
        expect(files.keys, ['a.yaml']);
        expect(journal.baseline['a.yaml'], isNotNull);
      });

      test('a push creates the folder in an empty repository', () async {
        gitea.empty = true;
        await app.writeString('a.yaml', period('2026-09-01T00:00:00'));

        expect(await engine.push(), isNull);
        expect(gitea.files.keys, ['budget/a.yaml']);
        expect(gitea.branches, ['main']);
        expect(journal.dirty, isEmpty);
      });

      test('a second push after a local edit updates in place', () async {
        await app.writeString('a.yaml', period('2026-09-01T00:00:00'));
        await engine.push();
        await app.writeString('a.yaml', period('2026-09-02T00:00:00'));

        expect(await engine.push(), isNull);
        expect(gitea.files['budget/a.yaml'], period('2026-09-02T00:00:00'));
        expect(journal.dirty, isEmpty);
      });

      test('a local delete reaches the remote', () async {
        await app.writeString('a.yaml', 'x');
        await engine.push();
        await app.delete('a.yaml');

        expect(await engine.push(), isNull);
        expect(gitea.files, isEmpty);
      });

      test('a remote edit that is newer wins and keeps a side file', () async {
        await app.writeString('a.yaml', period('2026-09-01T00:00:00', note: 'mine'));
        await engine.push();
        gitea.files['budget/a.yaml'] = period('2026-09-05T00:00:00', note: 'theirs');
        await app.writeString('a.yaml', period('2026-09-03T00:00:00', note: 'mine2'));

        expect(await engine.push(), isNull);
        expect(files['a.yaml'], contains('theirs'));
        expect(files.keys.any((k) => k.contains('.conflict-')), isTrue);
        expect(gitea.files.keys.any((k) => k.contains('.conflict-')), isTrue);
      });

      test('a rejected token is an error, not offline', () async {
        gitea.validToken = 'rotated';
        await app.writeString('a.yaml', 'x');

        final failure = await engine.push();
        expect(failure, isNotNull);
        expect(failure!.isOffline, isFalse);
        expect(syncProblemText(enL10n, failure.problem), contains('rejected the token'));
        expect(journal.dirty, contains('a.yaml'));
      });

      test('a dropped connection is offline and keeps everything dirty', () async {
        gitea.throwOnRequest = const SocketException('connection refused');
        await app.writeString('a.yaml', 'x');

        final failure = await engine.push();
        expect(failure!.isOffline, isTrue);
        expect(journal.dirty, contains('a.yaml'));
      });

      test('a renamed repository fails the pull and keeps the mirror', () async {
        gitea.files['budget/a.yaml'] = period('2026-09-01T00:00:00');
        expect(await engine.pull(), isNull);
        gitea.renamedTo = 'alice/money';

        final failure = await engine.pull();

        expect(failure, isNotNull);
        expect(failure!.needsAttention, isTrue);
        expect(failure.isOffline, isFalse);
        expect(syncProblemText(enL10n, failure.problem), 'alice/budget was renamed to alice/money. Create a new vault for it.');
        expect(files.keys, ['a.yaml']);
        expect(journal.baseline.keys, ['a.yaml']);
      });

      test('a repository recreated at the same path fails the pull and keeps the mirror', () async {
        gitea.files['budget/a.yaml'] = period('2026-09-01T00:00:00');
        expect(await engine.pull(), isNull);
        gitea.recreatedId = 99;

        final failure = await engine.pull();

        expect(failure, isNotNull);
        expect(failure!.needsAttention, isTrue);
        expect(
          syncProblemText(enL10n, failure.problem),
          'alice/budget is no longer the repository this vault was created with. Create a new vault.',
        );
        expect(files.keys, ['a.yaml']);
        expect(journal.baseline.keys, ['a.yaml']);

        await app.writeString('b.yaml', period('2026-09-02T00:00:00'));
        final pushed = await engine.push();

        expect(pushed!.needsAttention, isTrue);
        expect(gitea.recreatedCommits, isEmpty);
        expect(files.keys, unorderedEquals(['a.yaml', 'b.yaml']));
        expect(journal.dirty, contains('b.yaml'));
      });
    });
  }
}
