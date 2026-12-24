import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flatplan/src/sync/conflict_policy.dart';
import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flatplan/src/sync/sync_engine.dart';
import 'package:flatplan/src/sync/sync_journal.dart';
import 'package:flatplan/src/sync/webdav/webdav_api.dart';
import 'package:flatplan/src/sync/webdav/webdav_remote_store.dart';
import 'package:flatplan/src/sync/webdav/webdav_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'fake_webdav.dart';

final fixedNow = DateTime(2026, 12, 24, 14, 32);
const marker = '.flatplan-vault-0123456789abcdef';

String period(String lastModified, {String note = ''}) =>
    'id: p1\nlast_modified: $lastModified\nnote: $note\n';

void main() {
  for (final flavor in WebDavFlavor.values) {
    group(flavor.name, () {
      late FakeWebDav server;
      late Map<String, String> files;
      late MemoryWorkspace app;
      late SyncJournal journal;
      late SyncEngine engine;

      setUp(() {
        server = FakeWebDav(flavor: flavor)..write(marker, 'FlatPlan vault');
        files = {};
        journal = SyncJournal();
        app = MemoryWorkspace(files: files, changeListener: journal);
        engine = SyncEngine(
          mirror: MemoryWorkspace(files: files),
          remote: WebDavRemoteStore(
            api: WebDavApi(client: server.client, username: 'alice', password: 'secret'),
            settings: WebDavSettings(url: server.url, username: 'alice', marker: marker),
            settleDelay: Duration.zero,
          ),
          journal: journal,
          policy: ConflictPolicy(
            timestampOf: periodLastModified,
            derivedFiles: {'current_stats.md'},
            now: () => fixedNow,
          ),
        );
      });

      test('first pull mirrors the folder and leaves other files alone', () async {
        server
          ..write('2026-12-december.yaml', period('2026-12-01T00:00:00'))
          ..write('photo.jpg', 'not text')
          ..write('.DS_Store', 'finder');

        expect(await engine.pull(), isNull);
        expect(files.keys, ['2026-12-december.yaml']);
        expect(journal.baseline['2026-12-december.yaml']!.version, server.etagOf('2026-12-december.yaml'));
      });

      test('a push reaches the server, and an edit updates it in place', () async {
        await app.writeString('a.yaml', period('2026-12-01T00:00:00'));
        expect(await engine.push(), isNull);
        expect(server.content('a.yaml'), period('2026-12-01T00:00:00'));
        expect(journal.dirty, isEmpty);

        await app.writeString('a.yaml', period('2026-12-02T00:00:00'));
        expect(await engine.push(), isNull);
        expect(server.content('a.yaml'), period('2026-12-02T00:00:00'));
        expect(journal.dirty, isEmpty);
      });

      test('a local delete reaches the server', () async {
        await app.writeString('a.yaml', period('2026-12-01T00:00:00'));
        await engine.push();
        await app.delete('a.yaml');

        expect(await engine.push(), isNull);
        expect(server.names, isNot(contains('a.yaml')));
        expect(server.names, contains(marker));
      });

      test('a remote edit is pulled', () async {
        await app.writeString('a.yaml', period('2026-12-01T00:00:00'));
        await engine.push();
        server.write('a.yaml', period('2026-12-03T00:00:00'));

        expect(await engine.pull(), isNull);
        expect(files['a.yaml'], period('2026-12-03T00:00:00'));
      });

      test('concurrent edits keep the newer one and a conflict copy', () async {
        await app.writeString('a.yaml', period('2026-12-01T00:00:00'));
        await engine.push();
        server.write('a.yaml', period('2026-12-05T00:00:00', note: 'theirs'));
        await app.writeString('a.yaml', period('2026-12-04T00:00:00', note: 'mine'));

        expect(await engine.push(), isNull);
        expect(files['a.yaml'], period('2026-12-05T00:00:00', note: 'theirs'));
        final copy = files.keys.singleWhere((n) => n.contains('.conflict-'));
        expect(files[copy], period('2026-12-04T00:00:00', note: 'mine'));
        expect(server.content(copy), period('2026-12-04T00:00:00', note: 'mine'));
      });

      test('a remote delete is pulled', () async {
        await app.writeString('a.yaml', period('2026-12-01T00:00:00'));
        await engine.push();
        server.remove('a.yaml');

        expect(await engine.pull(), isNull);
        expect(files, isEmpty);
      });

      test('a partial push is healed by the next pull', () async {
        server.answerOverride = (request) =>
            request.method == 'PUT' && request.url.pathSegments.last == 'b.yaml'
            ? http.Response('', 500)
            : null;
        await app.writeString('a.yaml', period('2026-12-01T00:00:00'));
        await app.writeString('b.yaml', period('2026-12-01T00:00:00'));

        expect(await engine.push(), isNotNull);
        expect(server.content('a.yaml'), isNotNull);
        expect(journal.dirty, {'a.yaml', 'b.yaml'});

        server.answerOverride = null;
        expect(await engine.push(), isNull);
        expect(journal.dirty, isEmpty);
        expect(files.keys.where((n) => n.contains('.conflict-')), isEmpty);
        expect(server.content('b.yaml'), period('2026-12-01T00:00:00'));
      });

      test('a partial push, then an edit of a file that landed, keeps a '
          'conflict copy and loses nothing', () async {
        server.answerOverride = (request) =>
            request.method == 'PUT' && request.url.pathSegments.last == 'b.yaml'
            ? http.Response('', 500)
            : null;
        await app.writeString('a.yaml', period('2026-12-01T00:00:00', note: 'first'));
        await app.writeString('b.yaml', period('2026-12-01T00:00:00'));
        await engine.push();
        await app.writeString('a.yaml', period('2026-12-02T00:00:00', note: 'second'));

        server.answerOverride = null;
        expect(await engine.push(), isNull);

        expect(files['a.yaml'], period('2026-12-02T00:00:00', note: 'second'));
        expect(server.content('a.yaml'), period('2026-12-02T00:00:00', note: 'second'));
        final copy = files.keys.singleWhere((n) => n.startsWith('a.conflict-'));
        expect(files[copy], period('2026-12-01T00:00:00', note: 'first'));
      });

      test('an emptied folder keeps the mirror and a pending edit', () async {
        await app.writeString('a.yaml', period('2026-12-01T00:00:00'));
        await app.writeString('b.yaml', period('2026-12-01T00:00:00'));
        await engine.push();
        // The disk is unmounted: the folder answers, empty.
        for (final name in server.names.toList()) {
          server.remove(name);
        }
        await app.writeString('a.yaml', period('2026-12-02T00:00:00'));

        final failure = await engine.push();

        expect(failure?.problem, isA<WebDavVaultMarkerMissing>());
        expect(failure!.needsAttention, isTrue);
        expect(files.keys, unorderedEquals(['a.yaml', 'b.yaml']));
        expect(files['a.yaml'], period('2026-12-02T00:00:00'));
        expect(journal.dirty, {'a.yaml'});
        expect(server.names, isEmpty);
      });

      test('a missing folder keeps the mirror', () async {
        await app.writeString('a.yaml', period('2026-12-01T00:00:00'));
        await engine.push();
        server.folderExists = false;

        final failure = await engine.pull();

        expect(failure?.problem, isA<WebDavFolderMissing>());
        expect(files.keys, ['a.yaml']);
      });

      group('on a server that keeps a file\'s tag for a rewrite within the '
          'same second', () {
        SyncEngine deviceOn(Map<String, String> files, SyncJournal journal) => SyncEngine(
          mirror: MemoryWorkspace(files: files),
          remote: WebDavRemoteStore(
            api: WebDavApi(client: server.client, username: 'alice', password: 'secret'),
            settings: WebDavSettings(url: server.url, username: 'alice', marker: marker),
            // 1.2 s of the server's clock, which runs 20 times faster.
            settleDelay: const Duration(milliseconds: 60),
          ),
          journal: journal,
          policy: ConflictPolicy(timestampOf: periodLastModified, now: () => fixedNow),
        );

        setUp(() {
          server
            ..clock = FakeWebDav.fastClock(start: DateTime.utc(2026, 12, 24, 10))
            ..keepsTagWithinSecond = true;
        });

        test('an edit pushed right after the first push reaches the other device', () async {
          final otherFiles = <String, String>{};
          final otherJournal = SyncJournal();
          final first = deviceOn(files, journal);
          final other = deviceOn(otherFiles, otherJournal);

          await app.writeString('a.yaml', period('2026-12-01T00:00:00'));
          expect(await first.push(), isNull);
          expect(await other.pull(), isNull);
          await app.writeString('a.yaml', period('2026-12-02T00:00:00', note: 'edited'));
          expect(await first.push(), isNull);
          expect(await other.pull(), isNull);

          expect(otherFiles['a.yaml'], period('2026-12-02T00:00:00', note: 'edited'));
        });

        test('another client\'s write in the second of a push is kept as well '
            'as the push', () async {
          var clientWrote = false;
          server.beforeAnswer = (request) {
            // Right after the PUT: the marker check of the create.
            if (clientWrote || request.method != 'PROPFIND' || request.headers['Depth'] != '0') return;
            clientWrote = true;
            server.write('a.yaml', period('2026-12-03T00:00:00', note: 'theirs'));
          };
          final device = deviceOn(files, journal);

          await app.writeString('a.yaml', period('2026-12-02T00:00:00', note: 'mine'));
          await device.push();
          await device.push();

          expect(clientWrote, isTrue);
          final contents = files.values.toList();
          expect(contents, contains(period('2026-12-02T00:00:00', note: 'mine')));
          expect(contents, contains(period('2026-12-03T00:00:00', note: 'theirs')));
        });
      });

      test('an update whose read-back shows another client\'s write under '
          'the kept tag keeps both versions', () async {
        final t0 = DateTime.utc(2026, 12, 24, 10, 0, 5);
        var now = t0;
        server
          ..clock = (() => now)
          ..keepsTagWithinSecond = true;
        await app.writeString('a.yaml', period('2026-12-01T00:00:00'));
        expect(await engine.push(), isNull);

        // A server whose clock stands still for the write: the listing sees
        // the file settled, the PUT lands in the second of the first write
        // and keeps its tag, and another client writes in that same second
        // before the read-back.
        var clientWrote = false;
        server.beforeAnswer = (request) {
          now = request.method == 'PROPFIND' ? t0.add(const Duration(seconds: 5)) : t0;
          if (request.method == 'GET' && !clientWrote) {
            clientWrote = true;
            server.write('a.yaml', period('2026-12-03T00:00:00', note: 'theirs'));
          }
        };
        await app.writeString('a.yaml', period('2026-12-02T00:00:00', note: 'mine'));
        expect(await engine.push(), isNull);
        server.beforeAnswer = (_) => now = t0.add(const Duration(seconds: 10));
        expect(await engine.push(), isNull);

        expect(clientWrote, isTrue);
        final contents = files.values.toList();
        expect(contents, contains(period('2026-12-02T00:00:00', note: 'mine')));
        expect(contents, contains(period('2026-12-03T00:00:00', note: 'theirs')));
        expect(
          [for (final n in server.names) server.content(n)],
          containsAll([
            period('2026-12-02T00:00:00', note: 'mine'),
            period('2026-12-03T00:00:00', note: 'theirs'),
          ]),
        );
      });

      test('weak tags settle within one push', () async {
        server.weakAnswers = 1;
        await app.writeString('a.yaml', period('2026-12-01T00:00:00'));
        expect(await engine.push(), isNull);
        expect(journal.dirty, isEmpty);

        await app.writeString('a.yaml', period('2026-12-02T00:00:00'));
        expect(await engine.push(), isNull);
        expect(server.content('a.yaml'), period('2026-12-02T00:00:00'));
        expect(journal.dirty, isEmpty);
        expect(files.keys.where((n) => n.contains('.conflict-')), isEmpty);
      });
    });
  }
}
