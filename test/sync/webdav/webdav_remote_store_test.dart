import 'dart:convert';

import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flatplan/src/sync/webdav/webdav_api.dart';
import 'package:flatplan/src/sync/webdav/webdav_remote_store.dart';
import 'package:flatplan/src/sync/webdav/webdav_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'fake_webdav.dart';

const marker = '.flatplan-vault-0123456789abcdef';

/// A store over [server], its vault folder holding the marker.
WebDavRemoteStore storeFor(
  FakeWebDav server, {
  bool withMarker = true,
  Duration settleDelay = Duration.zero,
}) {
  if (withMarker) server.write(marker, 'FlatPlan vault');
  return WebDavRemoteStore(
    api: WebDavApi(client: server.client, username: 'alice', password: 'secret'),
    settings: WebDavSettings(url: server.url, username: 'alice', marker: marker),
    settleDelay: settleDelay,
  );
}

/// A second of the server's clock, for tests that set [FakeWebDav.clock].
final t0 = DateTime.utc(2026, 12, 24, 10, 0, 5);

void main() {
  for (final flavor in WebDavFlavor.values) {
    group(flavor.name, () {
      late FakeWebDav server;
      late WebDavRemoteStore store;

      setUp(() {
        server = FakeWebDav(flavor: flavor);
        store = storeFor(server);
      });

      group('listTree', () {
        test('lists .yaml and .md files with their tags and ignores hidden '
            'files, other kinds and folders', () async {
          server
            ..write('2026-01-january.yaml', 'a')
            ..write('current_stats.md', 'b')
            ..write('.DS_Store', 'x')
            ..writeBytes('photo.jpg', [0xff, 0xd8])
            ..write('notes.txt', 'n')
            ..subfolders.add('old.yaml');

          final tree = await store.listTree();

          expect(tree, {
            '2026-01-january.yaml': server.etagOf('2026-01-january.yaml'),
            'current_stats.md': server.etagOf('current_stats.md'),
          });
          expect(server.sent('GET'), isEmpty);
        });

        test('an empty vault folder lists empty', () async {
          expect(await store.listTree(), isEmpty);
        });

        test('a folder without the marker is WebDavVaultMarkerMissing, even '
            'when empty', () async {
          server.remove(marker);

          await expectLater(
            store.listTree(),
            throwsA(isA<WebDavVaultMarkerMissing>().having((e) => e.marker, 'marker', marker)),
          );
          server.write('2026-01-january.yaml', 'a');
          await expectLater(store.listTree(), throwsA(isA<WebDavVaultMarkerMissing>()));
        });

        test('another user\'s Nextcloud root is WebDavVaultMarkerMissing', () async {
          server.foreignRoot = true;

          await expectLater(store.listTree(), throwsA(isA<WebDavVaultMarkerMissing>()));
        });

        test('a missing folder is WebDavFolderMissing', () async {
          server.folderExists = false;

          await expectLater(
            store.listTree(),
            throwsA(
              isA<WebDavFolderMissing>().having((e) => e.folder, 'folder', 'nas.local · dav/Мой бюджет'),
            ),
          );
        });

        test('a file without an ETag is WebDavVersionMissing', () async {
          server
            ..write('a.yaml', 'a')
            ..noEtagFor.add('a.yaml');

          await expectLater(
            store.listTree(),
            throwsA(isA<WebDavVersionMissing>().having((e) => e.name, 'name', 'a.yaml')),
          );
        });

        test('a file over 4 MiB is WebDavFileUnusable(tooLarge)', () async {
          server.writeBytes('big.yaml', List.filled(WebDavRemoteStore.maxFileBytes + 1, 0x61));

          await expectLater(
            store.listTree(),
            throwsA(
              isA<WebDavFileUnusable>()
                  .having((e) => e.name, 'name', 'big.yaml')
                  .having((e) => e.reason, 'reason', WebDavFileProblem.tooLarge),
            ),
          );
        });

        test('a file listed without a length that reads past 4 MiB is '
            'WebDavFileUnusable(tooLarge)', () async {
          server
            ..omitsLength = true
            ..writeBytes('big.yaml', List.filled(WebDavRemoteStore.maxFileBytes + 1, 0x61));
          expect((await store.listTree()).keys, contains('big.yaml'));

          await expectLater(
            store.read('big.yaml'),
            throwsA(
              isA<WebDavFileUnusable>()
                  .having((e) => e.name, 'name', 'big.yaml')
                  .having((e) => e.reason, 'reason', WebDavFileProblem.tooLarge),
            ),
          );
        });

        test('a name the mirror cannot hold is WebDavFileUnusable(badName)', () async {
          server.write(r'a\b.yaml', 'a');

          await expectLater(
            store.listTree(),
            throwsA(
              isA<WebDavFileUnusable>()
                  .having((e) => e.name, 'name', r'a\b.yaml')
                  .having((e) => e.reason, 'reason', WebDavFileProblem.badName),
            ),
          );
        });

        test('a weak tag is listed again after the settle delay', () async {
          server
            ..weakAnswers = 1
            ..write('a.yaml', 'a');

          final tree = await store.listTree();

          expect(tree['a.yaml'], server.etagOf('a.yaml'));
          expect(server.sent('PROPFIND'), hasLength(2));
        });

        test('a tag still weak after two more listings keeps W/', () async {
          server
            ..weakAnswers = 5
            ..write('a.yaml', 'a');

          final tree = await store.listTree();

          expect(tree['a.yaml'], 'W/${server.etagOf('a.yaml')}');
          expect(server.sent('PROPFIND'), hasLength(3));
        });

        test('a file changed less than two seconds before the listing is '
            'listed again until it is older', () async {
          var now = t0;
          server
            ..clock = (() => now)
            ..write('a.yaml', 'a');
          var listings = 0;
          server.beforeAnswer = (request) {
            if (request.method != 'PROPFIND') return;
            now = t0.add(Duration(seconds: listings++ == 0 ? 1 : 2));
          };

          final tree = await store.listTree();

          expect(tree, {'a.yaml': server.etagOf('a.yaml')});
          expect(server.sent('PROPFIND'), hasLength(2));
        });

        test('a file still that fresh after two more listings is handed out '
            'weak, so it never equals its settled tag', () async {
          server
            ..clock = (() => t0)
            ..write('a.yaml', 'a');

          final tree = await store.listTree();

          expect(tree, {'a.yaml': 'W/${server.etagOf('a.yaml')}'});
          expect(server.sent('PROPFIND'), hasLength(3));
        });

        test('a file dated after the server\'s Date counts as fresh', () async {
          var now = t0.add(const Duration(seconds: 30));
          server
            ..clock = (() => now)
            ..write('a.yaml', 'a');
          now = t0;

          expect(await store.listTree(), {'a.yaml': 'W/${server.etagOf('a.yaml')}'});
        });

        test('a file two seconds old is taken as listed', () async {
          var now = t0;
          server
            ..clock = (() => now)
            ..write('a.yaml', 'a');
          now = t0.add(const Duration(seconds: 2));

          expect(await store.listTree(), {'a.yaml': server.etagOf('a.yaml')});
          expect(server.sent('PROPFIND'), hasLength(1));
        });

        test('a weak tag on a file the store ignores causes no wait', () async {
          server
            ..weakAnswers = 5
            ..write('notes.txt', 'n')
            ..write('.hidden.yaml', 'h');

          await store.listTree();

          expect(server.sent('PROPFIND'), hasLength(1));
        });
      });

      group('read', () {
        test('decodes strict UTF-8 and gives the ETag', () async {
          server.write('a.yaml', 'name: é');

          final file = await store.read('a.yaml');

          expect(file.content, 'name: é');
          expect(file.version, server.etagOf('a.yaml'));
        });

        test('a file that is not text is WebDavFileUnusable(notText)', () async {
          server.writeBytes('a.yaml', [0x61, 0xff, 0xfe]);

          await expectLater(
            store.read('a.yaml'),
            throwsA(
              isA<WebDavFileUnusable>()
                  .having((e) => e.name, 'name', 'a.yaml')
                  .having((e) => e.reason, 'reason', WebDavFileProblem.notText),
            ),
          );
        });

        test('a GET without an ETag is WebDavVersionMissing', () async {
          server.write('a.yaml', 'a');
          server.answerOverride = (request) =>
              request.method == 'GET' ? http.Response('a', 200) : null;

          await expectLater(store.read('a.yaml'), throwsA(isA<WebDavVersionMissing>()));
        });

        test('a missing file is RemoteRequestFailed(404)', () async {
          await expectLater(
            store.read('a.yaml'),
            throwsA(isA<RemoteRequestFailed>().having((e) => e.status, 'status', 404)),
          );
        });
      });

      group('writeBatch', () {
        group('a stale batch sends nothing', () {
          Future<void> expectStale(List<RemoteChange> changes, List<String> names) async {
            await expectLater(
              store.writeBatch(changes),
              throwsA(isA<RemoteConflict>().having((e) => e.names, 'names', names)),
            );
            expect(server.sent('PUT'), isEmpty);
            expect(server.sent('DELETE'), isEmpty);
          }

          test('a create of a file that exists', () async {
            server.write('a.yaml', 'theirs');
            await expectStale([const RemotePut(name: 'a.yaml', content: 'mine', expectedVersion: null)], ['a.yaml']);
          });

          test('an update of a file that is gone', () async {
            await expectStale([const RemotePut(name: 'a.yaml', content: 'mine', expectedVersion: '"e9"')], ['a.yaml']);
          });

          test('an update of a file that changed', () async {
            server.write('a.yaml', 'theirs');
            await expectStale([const RemotePut(name: 'a.yaml', content: 'mine', expectedVersion: '"old"')], ['a.yaml']);
          });

          test('a delete of a file that changed', () async {
            server.write('a.yaml', 'theirs');
            await expectStale([const RemoteDelete(name: 'a.yaml', expectedVersion: '"old"')], ['a.yaml']);
          });

          test('a delete of a file that is gone', () async {
            await expectStale([const RemoteDelete(name: 'a.yaml', expectedVersion: '"e9"')], ['a.yaml']);
          });
        });

        test('create sends If-None-Match: *, update and delete send If-Match '
            'without W/', () async {
          server
            ..write('b.yaml', 'b')
            ..write('c.yaml', 'c');
          final b = server.etagOf('b.yaml')!;
          final c = server.etagOf('c.yaml')!;

          await store.writeBatch([
            const RemotePut(name: 'a.yaml', content: 'a', expectedVersion: null),
            RemotePut(name: 'b.yaml', content: 'b2', expectedVersion: b),
            RemoteDelete(name: 'c.yaml', expectedVersion: c),
          ]);

          final puts = server.sent('PUT');
          expect(puts[0].headers['If-None-Match'], '*');
          expect(puts[1].headers['If-Match'], b);
          expect(server.sent('DELETE').single.headers['If-Match'], c);
          expect(server.content('a.yaml'), 'a');
          expect(server.content('b.yaml'), 'b2');
          expect(server.names, isNot(contains('c.yaml')));
        });

        test('412 on a put is a RemoteConflict for that name', () async {
          server.write('a.yaml', 'a');
          final a = server.etagOf('a.yaml')!;
          // Another device writes between the listing and the PUT.
          server.beforeAnswer = (request) {
            if (request.method == 'PUT') server.write('a.yaml', 'theirs');
          };

          await expectLater(
            store.writeBatch([RemotePut(name: 'a.yaml', content: 'mine', expectedVersion: a)]),
            throwsA(isA<RemoteConflict>().having((e) => e.names, 'names', ['a.yaml'])),
          );
          expect(server.content('a.yaml'), 'theirs');
        });

        test('404 on a delete is a RemoteConflict for that name', () async {
          server.write('a.yaml', 'a');
          final a = server.etagOf('a.yaml')!;
          server.beforeAnswer = (request) {
            if (request.method == 'DELETE') server.remove('a.yaml');
          };
          server.answerOverride = (request) =>
              request.method == 'DELETE' ? http.Response('', 404) : null;

          await expectLater(
            store.writeBatch([RemoteDelete(name: 'a.yaml', expectedVersion: a)]),
            throwsA(isA<RemoteConflict>().having((e) => e.names, 'names', ['a.yaml'])),
          );
        });

        test('a put into a folder that went away is WebDavFolderMissing', () async {
          server.beforeAnswer = (request) {
            if (request.method == 'PUT') server.folderExists = false;
          };

          await expectLater(
            store.writeBatch([const RemotePut(name: 'a.yaml', content: 'a', expectedVersion: null)]),
            throwsA(isA<WebDavFolderMissing>()),
          );
        });

        test('a refused write is WebDavWriteRefused', () async {
          server.readOnly = true;

          await expectLater(
            store.writeBatch([const RemotePut(name: 'a.yaml', content: 'a', expectedVersion: null)]),
            throwsA(
              isA<WebDavWriteRefused>().having(
                (e) => e.status,
                'status',
                flavor == WebDavFlavor.apache ? 401 : 403,
              ),
            ),
          );
        });

        test('the version of a put is the strong tag a read-back of the same '
            'body gives', () async {
          final versions = await store.writeBatch([
            const RemotePut(name: 'a.yaml', content: 'a', expectedVersion: null),
          ]);

          expect(versions, {'a.yaml': server.etagOf('a.yaml')});
          expect(server.sent('GET'), hasLength(1));
        });

        test('the read-back waits the settle delay after the last write', () async {
          store = storeFor(server, withMarker: false, settleDelay: const Duration(milliseconds: 40));
          DateTime? lastPut;
          DateTime? firstGet;
          server.beforeAnswer = (request) {
            if (request.method == 'PUT') lastPut = DateTime.now();
            if (request.method == 'GET') firstGet ??= DateTime.now();
          };

          await store.writeBatch([
            const RemotePut(name: 'a.yaml', content: 'a', expectedVersion: null),
            const RemotePut(name: 'b.yaml', content: 'b', expectedVersion: null),
          ]);

          expect(server.sent('PUT'), hasLength(2));
          expect(
            firstGet!.difference(lastPut!),
            greaterThanOrEqualTo(const Duration(milliseconds: 40)),
          );
        });

        test('a write another client overwrote within the same second, under '
            'the same tag, gives no version', () async {
          server
            ..clock = (() => t0)
            ..keepsTagWithinSecond = true;
          String? ours;
          server.beforeAnswer = (request) {
            if (request.method != 'GET') return;
            ours ??= server.etagOf('a.yaml');
            server.write('a.yaml', 'theirs');
          };

          final versions = await store.writeBatch([
            const RemotePut(name: 'a.yaml', content: 'mine', expectedVersion: null),
          ]);

          expect(server.etagOf('a.yaml'), ours);
          expect(versions, isEmpty);
        });

        test('an update the server gave the tag it replaced gives no version', () async {
          var now = t0;
          server
            ..clock = (() => now)
            ..keepsTagWithinSecond = true
            ..write('a.yaml', 'v1');
          final v1 = server.etagOf('a.yaml')!;
          // A server whose clock stands still for the write: the listing and
          // the read-back see the file settled, the PUT keeps its tag.
          server.beforeAnswer = (request) =>
              now = request.method == 'PUT' ? t0 : t0.add(const Duration(seconds: 5));

          final versions = await store.writeBatch([
            RemotePut(name: 'a.yaml', content: 'v2', expectedVersion: v1),
          ]);

          expect(server.content('a.yaml'), 'v2');
          expect(server.etagOf('a.yaml'), v1);
          expect(versions, isEmpty);
        });

        test('without an ETag from the PUT the version comes from a GET of the '
            'same body, after the tag settles', () async {
          if (flavor != WebDavFlavor.apache) return;
          server.weakAnswers = 1;

          final versions = await store.writeBatch([
            const RemotePut(name: 'a.yaml', content: 'é', expectedVersion: null),
          ]);

          expect(versions, {'a.yaml': server.etagOf('a.yaml')});
          expect(server.sent('GET'), hasLength(2));
        });

        test('a GET that shows another body gives no version', () async {
          server.beforeAnswer = (request) {
            if (request.method == 'GET') server.write('a.yaml', 'theirs');
          };

          final versions = await store.writeBatch([
            const RemotePut(name: 'a.yaml', content: 'mine', expectedVersion: null),
          ]);

          expect(versions, isEmpty);
        });

        test('a GET still weak after one settle gives no version', () async {
          if (flavor != WebDavFlavor.apache) return;
          server.weakAnswers = 5;

          final versions = await store.writeBatch([
            const RemotePut(name: 'a.yaml', content: 'a', expectedVersion: null),
          ]);

          expect(versions, isEmpty);
          expect(server.sent('GET'), hasLength(2));
        });

        test('a failed GET gives no version and the batch still returns', () async {
          server.answerOverride = (request) =>
              request.method == 'GET' ? http.Response('', 500) : null;

          final versions = await store.writeBatch([
            const RemotePut(name: 'a.yaml', content: 'a', expectedVersion: null),
            const RemotePut(name: 'b.yaml', content: 'b', expectedVersion: null),
          ]);

          expect(versions, isEmpty);
          expect(server.content('a.yaml'), 'a');
          expect(server.content('b.yaml'), 'b');
        });

        test('an update of a file still weak is WebDavVersionsWeak, nothing sent', () async {
          server
            ..weakAnswers = 9
            ..write('a.yaml', 'a');
          final weak = 'W/${server.etagOf('a.yaml')}';

          await expectLater(
            store.writeBatch([RemotePut(name: 'a.yaml', content: 'b', expectedVersion: weak)]),
            throwsA(isA<WebDavVersionsWeak>().having((e) => e.name, 'name', 'a.yaml')),
          );
          expect(server.sent('PUT'), isEmpty);
        });

        test('a create checks the marker afterwards', () async {
          // The disk is unmounted while the PUT is on its way: the file lands
          // in the bare mount point, which has no marker.
          server.beforeAnswer = (request) {
            if (request.method == 'PUT') server.remove(marker);
          };

          await expectLater(
            store.writeBatch([const RemotePut(name: 'a.yaml', content: 'a', expectedVersion: null)]),
            throwsA(isA<WebDavVaultMarkerMissing>()),
          );
        });

        test('a batch without a create does not check the marker', () async {
          server.write('a.yaml', 'a');
          final a = server.etagOf('a.yaml')!;
          final before = server.sent('PROPFIND').length;

          await store.writeBatch([RemotePut(name: 'a.yaml', content: 'b', expectedVersion: a)]);

          expect(server.sent('PROPFIND').length - before, 1);
        });

        test('a name the store does not sync is not sent and gets no version', () async {
          final versions = await store.writeBatch([
            const RemotePut(name: '.hidden.yaml', content: 'h', expectedVersion: null),
            const RemotePut(name: 'notes.txt', content: 'n', expectedVersion: null),
          ]);

          expect(versions, isEmpty);
          expect(server.sent('PUT'), isEmpty);
        });

        test('requests that landed before a failure stay landed', () async {
          server.answerOverride = (request) =>
              request.method == 'PUT' && request.url.pathSegments.last == 'b.yaml'
              ? http.Response('', 500)
              : null;

          await expectLater(
            store.writeBatch([
              const RemotePut(name: 'a.yaml', content: 'a', expectedVersion: null),
              const RemotePut(name: 'b.yaml', content: 'b', expectedVersion: null),
            ]),
            throwsA(isA<RemoteRequestFailed>().having((e) => e.status, 'status', 500)),
          );
          expect(server.content('a.yaml'), 'a');
          expect(server.names, isNot(contains('b.yaml')));
        });

        test('sends the content as UTF-8', () async {
          await store.writeBatch([
            const RemotePut(name: 'a.yaml', content: 'Мой бюджет', expectedVersion: null),
          ]);

          expect(server.sent('PUT').single.bodyBytes, utf8.encode('Мой бюджет'));
        });
      });
    });
  }
}
