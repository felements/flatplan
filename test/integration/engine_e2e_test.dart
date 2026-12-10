@Tags(['integration'])
library;

import 'package:flatplan/src/sync/conflict_policy.dart';
import 'package:flatplan/src/sync/gitea/gitea_api.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/gitea_admin.dart';
import 'support/servers.dart';
import 'support/sync_device.dart';

/// Two devices, each with its own mirror, journal and engine, syncing one
/// repository on a real server.
void main() {
  final servers = IntegrationServers.load();
  final fingerprint = servers?.fingerprint ?? '';

  group('engine end to end', skip: servers == null ? integrationSkip : null, () {
    for (final server in serversToDeclare(servers, 'gitea')) {
      group(server.target, () {
        late GiteaAdmin admin;
        late RepoSummary repo;
        late SyncDevice a;
        late SyncDevice b;

        setUp(() async {
          admin = GiteaAdmin(server, fingerprint);
          addTearDown(admin.close);
          repo = await admin.createRepo();
          a = SyncDevice(admin.store(repo));
          b = SyncDevice(admin.store(repo));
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
          expect((await admin.store(repo).listTree()).keys, unorderedEquals(['a.yaml', copy]));
        });
      });
    }
  });
}
