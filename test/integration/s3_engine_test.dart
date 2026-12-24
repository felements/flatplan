@Tags(['integration'])
library;

import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flatplan/src/sync/s3/s3_settings.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/s3_servers.dart';
import 'support/sync_device.dart';

/// Two devices syncing one S3 folder through the real engine and servers.
void main() {
  final servers = S3IntegrationServers.load();

  group('S3 engine end to end', skip: s3SkipReason(servers), () {
    for (final server in s3ServersToDeclare(servers)) {
      group(server.target, () {
        late S3Settings settings;
        late SyncDevice a;
        late SyncDevice b;

        setUp(() async {
          final secret = secretOf(server);
          settings = await createVault(
            s3SettingsFor(server, servers!, folder: freshFolder()),
            secret,
          );
          a = SyncDevice(realStore(settings, secret));
          b = SyncDevice(realStore(settings, secret));
        });

        test(
          'a push from one device pulls into the other, edits and deletes included',
          () async {
            await a.app.writeString(
              '2026-09.yaml',
              period('2026-09-01T00:00:00'),
            );
            await a.app.writeString('current_stats.md', '# stats\n');
            expect(await a.engine.push(), isNull);
            expect(await b.engine.pull(), isNull);
            expect(b.files, a.files);

            await b.app.writeString(
              '2026-09.yaml',
              period('2026-09-02T00:00:00', note: 'b'),
            );
            expect(await b.engine.push(), isNull);
            expect(await a.engine.pull(), isNull);
            expect(a.files['2026-09.yaml'], contains('note: b'));

            await a.app.delete('2026-09.yaml');
            expect(await a.engine.push(), isNull);
            expect(await b.engine.pull(), isNull);
            expect(b.files.keys, ['current_stats.md']);
          },
        );

        test(
          'concurrent edits keep the newest and a conflict copy of the other',
          () async {
            await a.app.writeString('x.yaml', period('2026-09-01T00:00:00'));
            await a.engine.push();
            await b.engine.pull();

            await a.app.writeString(
              'x.yaml',
              period('2026-09-02T00:00:00', note: 'a'),
            );
            await b.app.writeString(
              'x.yaml',
              period('2026-09-03T00:00:00', note: 'b'),
            );
            expect(await a.engine.push(), isNull);
            expect(await b.engine.push(), isNull);
            expect(await a.engine.pull(), isNull);

            expect(a.files['x.yaml'], contains('note: b'));
            final copies = a.files.keys
                .where((n) => n.startsWith('x.conflict-'))
                .toList();
            expect(copies, hasLength(1));
            expect(a.files[copies.single], contains('note: a'));
            expect(b.files, a.files);
          },
        );

        test(
          'a deleted marker stops sync and the mirror keeps its files',
          () async {
            await a.app.writeString('x.yaml', period('2026-09-01T00:00:00'));
            await a.engine.push();
            await realApi(
              settings,
              secretOf(server),
            ).deleteObject(settings.markerKey);

            final failure = await a.engine.pull();

            expect(failure?.problem, isA<S3FolderChanged>());
            expect(a.files.keys, ['x.yaml']);
          },
        );
      });
    }
  });
}
