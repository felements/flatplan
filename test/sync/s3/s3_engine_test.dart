import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flatplan/src/sync/conflict_policy.dart';
import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flatplan/src/sync/s3/s3_settings.dart';
import 'package:flatplan/src/sync/sync_engine.dart';
import 'package:flatplan/src/sync/sync_journal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'fake_s3.dart';
import 's3_remote_store_test.dart' show seedVault, storeOn;

final fixedNow = DateTime(2026, 9, 16, 14, 32);

String period(String lastModified, {String note = ''}) =>
    'id: p1\nlast_modified: $lastModified\nnote: $note\n';

/// One device: the app writes through a journal-listened workspace, the
/// engine's mirror is an unlistened one over the same files.
class Device {
  final Map<String, String> files = {};
  final SyncJournal journal = SyncJournal();
  late final MemoryWorkspace app = MemoryWorkspace(
    files: files,
    changeListener: journal,
  );
  late final SyncEngine engine;

  Device(RemoteStore remote) {
    engine = SyncEngine(
      mirror: MemoryWorkspace(files: files),
      remote: remote,
      journal: journal,
      policy: ConflictPolicy(
        timestampOf: periodLastModified,
        derivedFiles: {'current_stats.md'},
        now: () => fixedNow,
      ),
    );
  }
}

void main() {
  for (final mode in EtagMode.values) {
    group('${mode.name} ETags', () {
      late FakeS3 s3;
      late S3Settings settings;

      setUp(() {
        s3 = FakeS3()..etagMode = mode;
        settings = seedVault(s3);
      });

      Device device([S3Settings? using]) =>
          Device(storeOn(s3, using ?? settings));

      test('a push from one device pulls into the other', () async {
        final a = device();
        final b = device();
        await a.app.writeString('2026-09.yaml', period('2026-09-01T00:00:00'));
        await a.app.writeString('current_stats.md', '# stats');

        expect(await a.engine.push(), isNull);
        expect(await b.engine.pull(), isNull);

        expect(b.files, a.files);
        expect(
          s3.objects.keys,
          containsAll(['budget/2026-09.yaml', 'budget/current_stats.md']),
        );
        expect(a.journal.dirty, isEmpty);
      });

      test('an edit and a delete travel', () async {
        final a = device();
        final b = device();
        await a.app.writeString('x.yaml', period('2026-09-01T00:00:00'));
        await a.engine.push();
        await b.engine.pull();

        await b.app.writeString(
          'x.yaml',
          period('2026-09-02T00:00:00', note: 'b'),
        );
        await b.engine.push();
        await a.engine.pull();
        expect(a.files['x.yaml'], contains('note: b'));

        await a.app.delete('x.yaml');
        expect(await a.engine.push(), isNull);
        expect(s3.objects.containsKey('budget/x.yaml'), isFalse);
        await b.engine.pull();
        expect(b.files.containsKey('x.yaml'), isFalse);
      });

      test('concurrent edits keep the newest and a conflict copy', () async {
        final a = device();
        final b = device();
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
        await a.engine.pull();

        expect(b.files['x.yaml'], contains('note: b'));
        final copies = b.files.keys
            .where((n) => n.startsWith('x.conflict-'))
            .toList();
        expect(copies, hasLength(1));
        expect(b.files[copies.single], contains('note: a'));
        expect(a.files, b.files);
      });

      group("a write landing between the listing and this device's write", () {
        late Device b;

        setUp(() async {
          final a = device();
          b = device();
          await a.app.writeString('x.yaml', period('2026-09-01T00:00:00'));
          await a.engine.push();
          await b.engine.pull();
          await b.app.writeString(
            'x.yaml',
            period('2026-09-03T00:00:00', note: 'b'),
          );
          // Another device's update lands just before b's PUT.
          s3.beforeAnswer = (request) {
            if (request.method == 'PUT') {
              s3.beforeAnswer = null;
              s3.put(
                'budget/x.yaml',
                period('2026-09-02T00:00:00', note: 'theirs'),
              );
            }
          };
        });

        test(
          'is caught where the server honours If-Match: both changes survive',
          () async {
            expect(await b.engine.push(), isNull);

            expect(s3.objects['budget/x.yaml'], contains('note: b'));
            final copies = s3.objects.keys.where(
              (k) => k.startsWith('budget/x.conflict-'),
            );
            expect(copies, hasLength(1));
            expect(s3.objects[copies.single], contains('note: theirs'));
          },
        );

        test(
          'is the documented gap where the server ignores it: theirs is overwritten',
          () async {
            s3.conditions = ConditionSupport.ignored;

            expect(await b.engine.push(), isNull);

            expect(s3.objects['budget/x.yaml'], contains('note: b'));
            expect(
              s3.objects.keys.where((k) => k.contains('.conflict-')),
              isEmpty,
            );
          },
        );
      });

      test(
        'a half-done batch followed by an edit leaves a conflict copy of the earlier save',
        () async {
          final a = device();
          await a.app.writeString(
            'x.yaml',
            period('2026-09-01T00:00:00', note: 'first'),
          );
          await a.app.writeString('y.yaml', period('2026-09-01T00:00:00'));
          // x.yaml lands; y.yaml's write fails.
          s3.override = (request) {
            if (request.method == 'PUT' &&
                request.url.path.endsWith('y.yaml')) {
              return http.Response(
                '<Error><Code>InternalError</Code></Error>',
                500,
              );
            }
            return null;
          };
          expect(await a.engine.push(), isNotNull);
          expect(s3.objects['budget/x.yaml'], contains('note: first'));
          s3.override = null;

          // The user saves x.yaml again before the next sync.
          await a.app.writeString(
            'x.yaml',
            period('2026-09-02T00:00:00', note: 'second'),
          );
          expect(await a.engine.push(), isNull);

          expect(s3.objects['budget/x.yaml'], contains('note: second'));
          expect(s3.objects['budget/y.yaml'], isNotNull);
          final copies = a.files.keys
              .where((n) => n.startsWith('x.conflict-'))
              .toList();
          expect(copies, hasLength(1));
          expect(a.files[copies.single], contains('note: first'));
        },
      );

      test(
        'an emptied folder stops sync and the mirror keeps every file',
        () async {
          final a = device();
          await a.app.writeString('x.yaml', period('2026-09-01T00:00:00'));
          await a.engine.push();
          s3.objects.clear();
          s3.etags.clear();

          final failure = await a.engine.pull();

          expect(failure?.problem, isA<S3FolderChanged>());
          expect(a.files.keys, ['x.yaml']);
        },
      );
    });
  }
}
