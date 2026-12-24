@Tags(['integration'])
library;

import 'dart:convert';

import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flatplan/src/sync/webdav/webdav_probe.dart';
import 'package:flatplan/src/sync/webdav/webdav_settings.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/servers.dart';
import 'support/webdav_admin.dart';

/// The WebDAV store and the connect probe against real Nextcloud and Apache
/// servers. The git-shaped `store_contract.dart` (branches, heads, a
/// missing folder that reads as empty) does not apply to WebDAV, so these
/// tests are its own.
void main() {
  final servers = IntegrationServers.load();
  final fingerprint = servers?.fingerprint ?? '';

  group('WebDAV store', skip: skipReason(servers, 'webdav'), () {
    for (final server in serversToDeclare(servers, 'webdav')) {
      group(server.target, () {
        late WebDavAdmin admin;

        setUp(() {
          admin = WebDavAdmin(server, fingerprint);
          addTearDown(admin.close);
        });

        test('an empty vault folder lists empty', () async {
          final settings = await admin.createFolder();

          expect(await admin.store(settings).listTree(), isEmpty);
        });

        test('a folder without the marker is an error', () async {
          final settings = await admin.createFolder(withMarker: false);

          await expectLater(
            admin.store(settings.copyWith(marker: WebDavSettings.markerFor(WebDavAdmin.hex(16)))).listTree(),
            throwsA(isA<WebDavVaultMarkerMissing>()),
          );
        });

        test('a missing folder is an error', () async {
          final settings = admin.settingsFor(admin.newFolderUrl(), marker: WebDavSettings.markerFor(WebDavAdmin.hex(16)));

          await expectLater(admin.store(settings).listTree(), throwsA(isA<WebDavFolderMissing>()));
        });

        test('a file at the address is an error', () async {
          final settings = await admin.createFolder();
          await admin.putFile(settings, 'a.yaml', 'a');
          final atFile = admin.settingsFor(WebDavSettings.normalizeUrl('${settings.url}a.yaml'), marker: settings.marker);

          await expectLater(
            admin.store(atFile).listTree(),
            throwsA(anyOf(isA<RemoteNotAFolder>(), isA<WebDavFolderMissing>())),
          );
        });

        test('files named with a space, #, ?, %, + and Cyrillic round-trip, '
            'with the versions the listing gives', () async {
          final settings = await admin.createFolder();
          final store = admin.store(settings);
          const content = 'note: Café – 5 € · Мой бюджет · ₾ ₴\n';
          const names = ['a b.yaml', '#1.yaml', 'what?.yaml', '100%.yaml', 'c+d.yaml', 'Мой.yaml'];

          final versions = await store.writeBatch([
            for (final name in names) RemotePut(name: name, content: content, expectedVersion: null),
          ]);

          final tree = await store.listTree();
          expect(tree.keys, unorderedEquals(names));
          expect(versions.keys, unorderedEquals(names));
          for (final name in names) {
            expect(versions[name], tree[name], reason: name);
            expect(tree[name], isNot(startsWith('W/')), reason: name);
            final file = await store.read(name);
            expect(file.content, content, reason: name);
            expect(file.version, tree[name], reason: name);
          }
        });

        test('a stale put or delete is a conflict that changes nothing', () async {
          final settings = await admin.createFolder();
          final store = admin.store(settings);
          final versions = await store.writeBatch([
            const RemotePut(name: 'a.yaml', content: 'v1', expectedVersion: null),
            const RemotePut(name: 'b.yaml', content: 'v1', expectedVersion: null),
          ]);
          await admin.putFile(settings, 'a.yaml', 'theirs');
          await admin.putFile(settings, 'b.yaml', 'theirs');

          await expectLater(
            store.writeBatch([RemotePut(name: 'a.yaml', content: 'mine', expectedVersion: versions['a.yaml'])]),
            throwsA(isA<RemoteConflict>()),
          );
          await expectLater(
            store.writeBatch([RemoteDelete(name: 'b.yaml', expectedVersion: versions['b.yaml']!)]),
            throwsA(isA<RemoteConflict>()),
          );
          expect((await store.read('a.yaml')).content, 'theirs');
          expect((await store.read('b.yaml')).content, 'theirs');
        });

        test('the server itself refuses a stale If-Match and a create over a file', () async {
          final settings = await admin.createFolder();
          await admin.putFile(settings, 'a.yaml', 'theirs');
          final api = admin.api();
          final file = settings.fileUri('a.yaml');

          await expectLater(
            api.put(file, utf8.encode('mine'), ifMatch: '"flatplan-stale"'),
            throwsA(isA<RemoteRequestFailed>().having((e) => e.status, 'status', 412)),
          );
          await expectLater(
            api.put(file, utf8.encode('mine'), ifNoneMatch: true),
            throwsA(isA<RemoteRequestFailed>().having((e) => e.status, 'status', 412)),
          );
          await expectLater(
            api.delete(file, ifMatch: '"flatplan-stale"'),
            throwsA(isA<RemoteRequestFailed>().having((e) => e.status, 'status', 412)),
          );
          expect(utf8.decode((await api.get(file)).bytes), 'theirs');
        });

        test('a folder of 120 files lists completely', () async {
          final settings = await admin.createFolder();
          final store = admin.store(settings);
          final names = [for (var i = 0; i < 120; i++) 'p${i.toString().padLeft(3, '0')}.yaml'];

          await store.writeBatch([for (final n in names) RemotePut(name: n, content: n, expectedVersion: null)]);

          expect((await store.listTree()).keys, unorderedEquals(names));
        }, timeout: const Timeout(Duration(minutes: 3)));

        test('subfolders, hidden files and other kinds are ignored', () async {
          final settings = await admin.createFolder();
          await admin.putFile(settings, 'a.yaml', 'a');
          await admin.putFile(settings, '.hidden.yaml', 'h');
          await admin.putFile(settings, 'notes.txt', 'n');
          await admin.makeSubfolder(settings, 'old.yaml');

          expect((await admin.store(settings).listTree()).keys, ['a.yaml']);
        });

        test('a quick second write of one file succeeds', () async {
          final settings = await admin.createFolder();
          final store = admin.store(settings);
          final first = await store.writeBatch([
            const RemotePut(name: 'a.yaml', content: 'v1', expectedVersion: null),
          ]);

          final second = await store.writeBatch([
            RemotePut(name: 'a.yaml', content: 'v2', expectedVersion: first['a.yaml']),
          ]);

          expect(second['a.yaml'], isNotNull);
          expect((await store.read('a.yaml')).content, 'v2');
        });

        if (server.otherUsername != null) {
          test('another user\'s root is an error, never an empty vault', () async {
            final url = server.baseUrl.replaceFirst(RegExp(r'/[^/]+$'), '/${server.otherUsername}');
            final settings = admin.settingsFor(
              WebDavSettings.normalizeUrl(url),
              marker: WebDavSettings.markerFor(WebDavAdmin.hex(16)),
            );

            await expectLater(admin.store(settings).listTree(), throwsA(isA<SyncProblem>()));
          });
        }

        test('the probe passes and leaves nothing behind', () async {
          final settings = await admin.createFolder(withMarker: false);

          final result = await probeWebDavWrites(admin.api(), settings.folderUri, id: WebDavAdmin.hex(8));

          expect(result, isA<WebDavProbePassed>());
          expect(result.leftovers, isEmpty);
          final listing = await admin.api().list(settings.folderUri);
          expect(listing.children, isEmpty);
        });

        if (server.readOnlyUsername != null) {
          test('the probe finds a read-only account read-only', () async {
            final settings = await admin.createFolder(withMarker: false);
            final reader = admin.api(username: server.readOnlyUsername, password: server.readOnlyPassword);

            final result = await probeWebDavWrites(reader, settings.folderUri, id: WebDavAdmin.hex(8));

            expect(result, isA<WebDavProbeReadOnly>());
          });
        }
      });
    }
  });
}
