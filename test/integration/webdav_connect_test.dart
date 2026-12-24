@Tags(['integration'])
library;

import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/providers/remote_connect.dart';
import 'package:flatplan/src/providers/webdav_connect_controller.dart';
import 'package:flatplan/src/sync/webdav/webdav_provider.dart';
import 'package:flatplan/src/sync/webdav/webdav_settings.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/servers.dart';
import 'support/sync_device.dart';
import 'support/webdav_admin.dart';

/// The connect wizard and two syncing devices against real Nextcloud and
/// Apache servers, through the production API factory and its certificate
/// pin.
void main() {
  final servers = IntegrationServers.load();
  final fingerprint = servers?.fingerprint ?? '';

  group('WebDAV connect and sync', skip: skipReason(servers, 'webdav'), () {
    for (final server in serversToDeclare(servers, 'webdav')) {
      group(server.target, () {
        late WebDavAdmin admin;

        setUp(() {
          admin = WebDavAdmin(server, fingerprint);
          addTearDown(admin.close);
        });

        WebDavConnectController controller() {
          final c = WebDavConnectController(
            apiFactory: ({required settings, required password}) =>
                webDavApiFor(settings: settings, password: password),
          );
          addTearDown(c.dispose);
          return c;
        }

        test('connecting offers the certificate, then probes and makes a marker', () async {
          final settings = await admin.createFolder(withMarker: false);
          final c = controller();

          await c.connect(settings.url, server.username, server.password);
          expect(c.pendingCertificate?.fingerprint, fingerprint);

          await c.trustCertificate();

          expect(c.connectError, isNull);
          expect(c.canSave, isTrue);
          final saved = c.toSettings();
          expect(saved.certFingerprint, fingerprint);
          final listing = await admin.api().list(settings.folderUri);
          expect(listing.children.map((e) => e.name), [saved.marker]);
          // The store opens it as the vault would.
          final store = await webDavStoreFactory(
            VaultLocation.remote(
                  kind: WebDavSettings.kind,
                  settings: saved.toSettings(),
                  secretNames: const [WebDavSettings.secretName],
                )
                as RemoteVaultLocation,
            {WebDavSettings.secretName: server.password},
          );
          expect(await store.listTree(), isEmpty);
        });

        test('a missing folder is created on request', () async {
          final url = admin.newFolderUrl();
          final c = controller();
          await c.connect(url, server.username, server.password);
          await c.trustCertificate();
          expect(c.folder?.kind, WebDavFolderKind.missing);

          await c.createFolder();

          expect(c.connectError, isNull);
          expect(c.step, ConnectStep.target);
          expect(c.canSave, isTrue);
        });

        test('a wrong password is rejected', () async {
          final settings = await admin.createFolder(withMarker: false);
          final c = controller();
          await c.connect(settings.url, server.username, 'wrong-password');
          await c.trustCertificate();

          expect(c.connectError, isNotNull);
          expect(c.canSave, isFalse);
        });

        test('a push from one device pulls into another', () async {
          final settings = await admin.createFolder();
          final a = SyncDevice(admin.store(settings));
          final b = SyncDevice(admin.store(settings));

          await a.app.writeString('2026-12-december.yaml', period('2026-12-01T00:00:00', note: 'Café – 5 €'));
          await a.app.writeString('2026-11-november.yaml', period('2026-11-01T00:00:00'));
          expect(await a.engine.push(), isNull);
          expect(await b.engine.pull(), isNull);
          expect(b.files, a.files);

          await a.app.writeString('2026-12-december.yaml', period('2026-12-02T00:00:00', note: 'edited'));
          await a.app.delete('2026-11-november.yaml');
          expect(await a.engine.push(), isNull);
          expect(await b.engine.pull(), isNull);

          expect(b.files, {'2026-12-december.yaml': period('2026-12-02T00:00:00', note: 'edited')});
          expect(a.journal.dirty, isEmpty);
          expect(b.journal.dirty, isEmpty);
        });

        test('concurrent edits keep the newest and a conflict copy', () async {
          final settings = await admin.createFolder();
          final a = SyncDevice(admin.store(settings));
          final b = SyncDevice(admin.store(settings));
          await a.app.writeString('a.yaml', period('2026-12-01T00:00:00', note: 'base'));
          expect(await a.engine.push(), isNull);
          expect(await b.engine.pull(), isNull);

          final older = period('2026-12-03T00:00:00', note: 'older edit on A');
          final newer = period('2026-12-05T00:00:00', note: 'newer edit on B');
          await a.app.writeString('a.yaml', older);
          await b.app.writeString('a.yaml', newer);
          expect(await b.engine.push(), isNull);
          expect(await a.engine.push(), isNull);
          expect(await b.engine.pull(), isNull);

          for (final device in [a, b]) {
            expect(device.files['a.yaml'], newer);
            final copy = device.files.keys.singleWhere((n) => n.contains('.conflict-'));
            expect(device.files[copy], older);
          }
        });
      });
    }
  });
}
