import 'dart:io';

import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flatplan/src/sync/s3/s3_api.dart';
import 'package:flatplan/src/sync/s3/s3_provider.dart';
import 'package:flatplan/src/sync/s3/s3_remote_store.dart';
import 'package:flatplan/src/sync/s3/s3_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'fake_s3.dart';

const markerId = '0123456789abcdef0123456789abcdef';

/// A vault folder on [s3] with its marker, and the settings of a vault
/// created on it.
S3Settings seedVault(
  FakeS3 s3, {
  String folder = 'budget',
  S3Condition conditions = S3Condition.honoured,
}) {
  final settings = S3Settings(
    endpoint: FakeS3.endpoint,
    region: FakeS3.region,
    bucket: s3.bucket,
    folder: folder,
    addressing: S3Addressing.path,
    accessKeyId: s3.accessKeyId,
    markerId: markerId,
    putIfMatch: conditions,
    putIfNoneMatch: conditions,
    deleteIfMatch: conditions,
  );
  final etag = s3.put(settings.markerKey, '$markerId\n');
  return settings.copyWith(markerEtag: etag);
}

S3RemoteStore storeOn(FakeS3 s3, S3Settings settings) => S3RemoteStore(
  api: S3Api(
    client: s3.client,
    settings: settings,
    secretAccessKey: s3.secretAccessKey,
  ),
);

void main() {
  for (final mode in EtagMode.values) {
    group('${mode.name} ETags', () => _storeTests(mode));
  }

  group('s3StoreFactory', () {
    late FakeS3 s3;
    setUp(() => s3 = FakeS3());

    RemoteVaultLocation location() => RemoteVaultLocation(
      kind: S3Settings.kind,
      settings: seedVault(s3).toSettings(),
      secretNames: const [S3Settings.secretName],
    );

    test('needs the secret key', () async {
      await expectLater(s3StoreFactory(location(), const {}), throwsStateError);
    });

    test('builds a store that opens no connection until asked', () async {
      // The factory builds its own client, so the fake sees nothing; every
      // connection the real one opens is counted here instead.
      final network = _CountingConnections();
      await HttpOverrides.runWithHttpOverrides(() async {
        final store = await s3StoreFactory(location(), {
          S3Settings.secretName: 'x',
        });
        expect(store, isA<S3RemoteStore>());
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(network.connections, 0);

        // The count is live: the first request does connect.
        await expectLater(store.listTree(), throwsA(anything));
        expect(network.connections, greaterThan(0));
      }, network);
    });
  });

  test('isS3SyncedName', () {
    for (final name in [
      'a.yaml',
      'current_stats.md',
      'a b.yaml',
      'мой.yaml',
      'x.conflict-1.yaml',
    ]) {
      expect(isS3SyncedName(name), isTrue, reason: name);
    }
    for (final name in [
      '',
      '.',
      '..',
      '.flatplan-vault',
      '.DS_Store',
      r'a\b.yaml',
      'a/b.yaml',
    ]) {
      expect(isS3SyncedName(name), isFalse, reason: name);
    }
  });
}

/// Counts the connections every [HttpClient] made in its zone tries to open,
/// and refuses them.
class _CountingConnections extends HttpOverrides {
  int connections = 0;

  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      super.createHttpClient(context)
        ..connectionFactory = (uri, proxyHost, proxyPort) {
          connections++;
          return Future.error(const SocketException('no network in tests'));
        };
}

void _storeTests(EtagMode mode) {
  late FakeS3 s3;
  late S3Settings settings;
  late S3RemoteStore store;

  setUp(() {
    s3 = FakeS3()..etagMode = mode;
    settings = seedVault(s3);
    store = storeOn(s3, settings);
  });

  group('listTree', () {
    test(
      'lists the files directly in the folder with their ETags, the marker hidden',
      () async {
        final a = s3.put('budget/2026-09-september.yaml', 'a');
        final stats = s3.put('budget/current_stats.md', 's');

        expect(await store.listTree(), {
          '2026-09-september.yaml': a,
          'current_stats.md': stats,
        });
      },
    );

    test(
      'skips the folder marker, subfolders, other folders and names it cannot sync',
      () async {
        final a = s3.put('budget/a.yaml', 'a');
        s3.put('budget/', '');
        s3.put('budget/old/b.yaml', 'b');
        s3.put('budget2/c.yaml', 'c');
        s3.put('budget/..', 'x');
        s3.put('budget/.DS_Store', 'x');
        s3.put('budget/.flatplan-probe-0011223344556677', '');
        s3.put(r'budget/a\b.yaml', 'x');

        expect(await store.listTree(), {'a.yaml': a});
      },
    );

    test('a folder with only its marker is empty', () async {
      expect(await store.listTree(), isEmpty);
    });

    test('the bucket root works the same', () async {
      final rootSettings = seedVault(s3, folder: '');
      final root = storeOn(s3, rootSettings);
      final a = s3.put('a.yaml', 'a');
      expect(await root.listTree(), {'a.yaml': a});
      expect(s3.requests.last.url.queryParameters['prefix'], '');
    });

    test('a missing bucket is never an empty folder', () async {
      s3.bucketExists = false;
      await expectLater(store.listTree(), throwsA(isA<S3BucketMissing>()));
    });

    group('the marker', () {
      test('gone: the folder was emptied, and nothing is listed', () async {
        s3.put('budget/a.yaml', 'a');
        s3.objects.clear();
        s3.etags.clear();
        await expectLater(
          store.listTree(),
          throwsA(
            isA<S3FolderChanged>()
                .having((e) => e.change, 'change', S3FolderChange.markerMissing)
                .having((e) => e.bucket, 'bucket', 'family-budget')
                .having((e) => e.folder, 'folder', 'budget'),
          ),
        );
      });

      test("another vault's: replaced", () async {
        s3.put(settings.markerKey, 'ffffffffffffffffffffffffffffffff\n');
        await expectLater(
          store.listTree(),
          throwsA(
            isA<S3FolderChanged>().having(
              (e) => e.change,
              'change',
              S3FolderChange.markerReplaced,
            ),
          ),
        );
      });

      test(
        'a new ETag over the same content is the same vault, read once',
        () async {
          s3.etagMode = EtagMode.unique;
          s3.put(settings.markerKey, '$markerId\n');
          final a = s3.put('budget/a.yaml', 'a');

          expect(await store.listTree(), {'a.yaml': a});
          expect(await store.listTree(), {'a.yaml': a});
          expect(
            s3.requests.where(
              (r) =>
                  r.method == 'GET' && r.url.path.endsWith('.flatplan-vault'),
            ),
            hasLength(1),
          );
        },
      );

      test('a vault without a marker id never syncs', () async {
        final bare = storeOn(
          s3,
          S3Settings.fromSettings(settings.toSettings()..remove('marker_id')),
        );
        await expectLater(bare.listTree(), throwsA(isA<S3FolderChanged>()));
      });

      test('far too long to be a marker: another vault\'s, and not read to its end', () async {
        s3.put(settings.markerKey, 'other content first');
        const chunk = 16 * 1024;
        var read = 0;
        Stream<List<int>> endless() async* {
          for (; read < 100; read++) {
            yield List.filled(chunk, 0x78);
          }
        }

        final client = MockClient.streaming((request, _) async {
          if (request.method == 'GET' &&
              request.url.path.endsWith('.flatplan-vault')) {
            return http.StreamedResponse(endless(), 200);
          }
          return s3.client.send(
            http.Request(request.method, request.url)
              ..headers.addAll(request.headers),
          );
        });
        await expectLater(
          S3RemoteStore(
            api: S3Api(
              client: client,
              settings: settings,
              secretAccessKey: s3.secretAccessKey,
            ),
          ).listTree(),
          throwsA(
            isA<S3FolderChanged>().having(
              (e) => e.change,
              'change',
              S3FolderChange.markerReplaced,
            ),
          ),
        );
        expect(read, inInclusiveRange(1, s3MaxMarkerBytes ~/ chunk + 2));
      });

      test('deleted between the listing and its read: gone', () async {
        s3.put(settings.markerKey, 'other content first');
        s3.beforeAnswer = (request) {
          if (request.method == 'GET' &&
              request.url.path.endsWith('.flatplan-vault')) {
            s3.objects.remove(settings.markerKey);
            s3.etags.remove(settings.markerKey);
          }
        };
        await expectLater(
          store.listTree(),
          throwsA(
            isA<S3FolderChanged>().having(
              (e) => e.change,
              'change',
              S3FolderChange.markerMissing,
            ),
          ),
        );
      });
    });

    test(
      'an object too large to be a period stops sync and names it',
      () async {
        s3.put('budget/photos.zip', 'x' * (s3MaxObjectBytes + 1));
        await expectLater(
          store.listTree(),
          throwsA(
            isA<S3ObjectTooLarge>()
                .having((e) => e.key, 'key', 'budget/photos.zip')
                .having((e) => e.size, 'size', s3MaxObjectBytes + 1),
          ),
        );
      },
    );

    test('a large object under a dot name is skipped, not refused', () async {
      s3.put('budget/.big', 'x' * (s3MaxObjectBytes + 1));
      expect(await store.listTree(), isEmpty);
    });
  });

  group('read', () {
    test('returns the content and its ETag', () async {
      final etag = s3.put('budget/a.yaml', 'hello');
      final file = await store.read('a.yaml');
      expect(file.content, 'hello');
      expect(file.version, etag);
    });

    test('an object that is not text is a problem naming it', () async {
      s3.binary['budget/receipt.jpg'] = [0xff, 0xd8, 0xff, 0xe0];
      await expectLater(
        store.read('receipt.jpg'),
        throwsA(
          isA<S3ObjectNotText>().having(
            (e) => e.key,
            'key',
            'budget/receipt.jpg',
          ),
        ),
      );
    });

    test('a file deleted since the listing is retried, not an error', () async {
      await expectLater(
        store.read('gone.yaml'),
        throwsA(isA<SyncKeptChanging>()),
      );
    });
  });

  group('writeBatch', () {
    test(
      'creates with If-None-Match, updates with If-Match and returns the new ETags',
      () async {
        final old = s3.put('budget/b.yaml', 'b0');

        final versions = await store.writeBatch([
          const RemotePut(name: 'a.yaml', content: 'a1', expectedVersion: null),
          RemotePut(name: 'b.yaml', content: 'b1', expectedVersion: old),
        ]);

        expect(s3.objects['budget/a.yaml'], 'a1');
        expect(s3.objects['budget/b.yaml'], 'b1');
        expect(versions, {
          'a.yaml': s3.etags['budget/a.yaml'],
          'b.yaml': s3.etags['budget/b.yaml'],
        });
        final puts = s3.writes.toList();
        expect(puts[0].headers['if-none-match'], '*');
        expect(puts[0].headers.containsKey('if-match'), isFalse);
        expect(puts[1].headers['if-match'], '"$old"');
      },
    );

    test('a change to a name the vault never syncs is not sent, so a '
        'buggy caller cannot write over the marker', () async {
      final markerEtag = s3.etags[settings.markerKey];
      final versions = await store.writeBatch([
        const RemotePut(
          name: '.flatplan-vault',
          content: 'not the marker',
          expectedVersion: null,
        ),
        const RemoteDelete(name: '.DS_Store', expectedVersion: 'e'),
        const RemotePut(name: 'a.yaml', content: 'a', expectedVersion: null),
      ]);

      expect(versions.keys, ['a.yaml']);
      expect(s3.writes.map((r) => r.url.path), [
        '/family-budget/budget/a.yaml',
      ]);
      expect(s3.etags[settings.markerKey], markerEtag);

      s3.requests.clear();
      expect(
        await store.writeBatch([
          const RemoteDelete(name: '.flatplan-vault', expectedVersion: 'e'),
        ]),
        isEmpty,
      );
      expect(s3.requests, isEmpty);
    });

    test('writes other files, then period files, then deletes', () async {
      final old = s3.put('budget/old.yaml', 'o');

      final versions = await store.writeBatch([
        RemoteDelete(name: 'old.yaml', expectedVersion: old),
        const RemotePut(name: 'new.yaml', content: 'n', expectedVersion: null),
        const RemotePut(
          name: 'current_stats.md',
          content: 's',
          expectedVersion: null,
        ),
      ]);

      expect(s3.writes.map((r) => '${r.method} ${r.url.path}'), [
        'PUT /family-budget/budget/current_stats.md',
        'PUT /family-budget/budget/new.yaml',
        'DELETE /family-budget/budget/old.yaml',
      ]);
      expect(s3.writes.last.headers['if-match'], '"$old"');
      expect(s3.objects.containsKey('budget/old.yaml'), isFalse);
      expect(versions.keys, unorderedEquals(['new.yaml', 'current_stats.md']));
    });

    test('a changed folder sends nothing', () async {
      s3.objects.remove(settings.markerKey);
      s3.etags.remove(settings.markerKey);
      await expectLater(
        store.writeBatch([
          const RemotePut(name: 'a.yaml', content: 'a', expectedVersion: null),
        ]),
        throwsA(isA<S3FolderChanged>()),
      );
      expect(s3.writes, isEmpty);
    });

    group('stale versions send nothing', () {
      test('a new file that exists', () async {
        s3.put('budget/a.yaml', 'theirs');
        await expectLater(
          store.writeBatch([
            const RemotePut(
              name: 'a.yaml',
              content: 'mine',
              expectedVersion: null,
            ),
          ]),
          throwsA(
            isA<RemoteConflict>().having((c) => c.names, 'names', ['a.yaml']),
          ),
        );
        expect(s3.writes, isEmpty);
      });

      test('an update of a changed or deleted file', () async {
        s3.put('budget/a.yaml', 'theirs');
        await expectLater(
          store.writeBatch([
            const RemotePut(
              name: 'a.yaml',
              content: 'mine',
              expectedVersion: 'old',
            ),
            const RemotePut(
              name: 'gone.yaml',
              content: 'mine',
              expectedVersion: 'old',
            ),
          ]),
          throwsA(
            isA<RemoteConflict>().having((c) => c.names, 'names', [
              'a.yaml',
              'gone.yaml',
            ]),
          ),
        );
        expect(s3.writes, isEmpty);
      });

      test('a delete of a changed or deleted file', () async {
        s3.put('budget/a.yaml', 'theirs');
        await expectLater(
          store.writeBatch([
            const RemoteDelete(name: 'a.yaml', expectedVersion: 'old'),
            const RemoteDelete(name: 'gone.yaml', expectedVersion: 'old'),
          ]),
          throwsA(
            isA<RemoteConflict>().having((c) => c.names, 'names', [
              'a.yaml',
              'gone.yaml',
            ]),
          ),
        );
        expect(s3.writes, isEmpty);
      });
    });

    group('a change between the listing and the write', () {
      void changeOnFirst(String method, void Function() change) {
        s3.beforeAnswer = (request) {
          if (request.method == method) {
            s3.beforeAnswer = null;
            change();
          }
        };
      }

      test(
        'is a conflict where the server checks conditions, and is not overwritten',
        () async {
          final old = s3.put('budget/a.yaml', 'base');
          changeOnFirst('PUT', () => s3.put('budget/a.yaml', 'theirs'));

          await expectLater(
            store.writeBatch([
              RemotePut(name: 'a.yaml', content: 'mine', expectedVersion: old),
            ]),
            throwsA(
              isA<RemoteConflict>().having((c) => c.names, 'names', ['a.yaml']),
            ),
          );
          expect(s3.objects['budget/a.yaml'], 'theirs');
        },
      );

      test('a file created in between is not overwritten', () async {
        changeOnFirst('PUT', () => s3.put('budget/a.yaml', 'theirs'));
        await expectLater(
          store.writeBatch([
            const RemotePut(
              name: 'a.yaml',
              content: 'mine',
              expectedVersion: null,
            ),
          ]),
          throwsA(isA<RemoteConflict>()),
        );
        expect(s3.objects['budget/a.yaml'], 'theirs');
      });

      test('a file deleted in between is not written back', () async {
        final old = s3.put('budget/a.yaml', 'base');
        changeOnFirst('PUT', () {
          s3.objects.remove('budget/a.yaml');
          s3.etags.remove('budget/a.yaml');
        });
        await expectLater(
          store.writeBatch([
            RemotePut(name: 'a.yaml', content: 'mine', expectedVersion: old),
          ]),
          throwsA(isA<RemoteConflict>()),
        );
        expect(s3.objects.containsKey('budget/a.yaml'), isFalse);
      });

      test(
        'a delete of a file changed in between is a conflict and keeps it',
        () async {
          final old = s3.put('budget/a.yaml', 'base');
          changeOnFirst('DELETE', () => s3.put('budget/a.yaml', 'theirs'));
          await expectLater(
            store.writeBatch([
              RemoteDelete(name: 'a.yaml', expectedVersion: old),
            ]),
            throwsA(isA<RemoteConflict>()),
          );
          expect(s3.objects['budget/a.yaml'], 'theirs');
        },
      );

      test(
        'what the batch wrote before the conflict stays written, and nothing after is sent',
        () async {
          final old = s3.put('budget/b.yaml', 'base');
          s3.beforeAnswer = (request) {
            if (request.method == 'PUT' &&
                request.url.path.endsWith('b.yaml')) {
              s3.beforeAnswer = null;
              s3.put('budget/b.yaml', 'theirs');
            }
          };
          await expectLater(
            store.writeBatch([
              const RemotePut(
                name: 'a.yaml',
                content: 'a',
                expectedVersion: null,
              ),
              RemotePut(name: 'b.yaml', content: 'mine', expectedVersion: old),
              const RemotePut(
                name: 'c.yaml',
                content: 'c',
                expectedVersion: null,
              ),
            ]),
            throwsA(
              isA<RemoteConflict>().having((c) => c.names, 'names', ['b.yaml']),
            ),
          );
          expect(s3.objects['budget/a.yaml'], 'a');
          expect(s3.objects['budget/b.yaml'], 'theirs');
          expect(s3.objects.containsKey('budget/c.yaml'), isFalse);
        },
      );
    });

    test(
      'a server that ignores conditions is still checked against the fresh listing',
      () async {
        s3.conditions = ConditionSupport.ignored;
        final old = s3.put('budget/a.yaml', 'base');
        s3.put('budget/a.yaml', 'theirs');

        await expectLater(
          store.writeBatch([
            RemotePut(name: 'a.yaml', content: 'mine', expectedVersion: old),
          ]),
          throwsA(isA<RemoteConflict>()),
        );
        expect(s3.objects['budget/a.yaml'], 'theirs');
      },
    );

    test('a server that ignores conditions still gets them', () async {
      s3.conditions = ConditionSupport.ignored;
      final ignoring = storeOn(
        s3,
        seedVault(s3, conditions: S3Condition.ignored),
      );
      await ignoring.writeBatch([
        const RemotePut(name: 'a.yaml', content: 'a', expectedVersion: null),
      ]);
      expect(s3.writes.single.headers['if-none-match'], '*');
    });

    test('a condition the probe found refused is never sent', () async {
      s3.conditions = ConditionSupport.refused;
      final refusing = storeOn(
        s3,
        seedVault(s3, conditions: S3Condition.refused),
      );
      final old = s3.put('budget/a.yaml', 'base');
      await refusing.writeBatch([
        RemotePut(name: 'a.yaml', content: 'one', expectedVersion: old),
        const RemotePut(name: 'b.yaml', content: 'b', expectedVersion: null),
      ]);
      expect(s3.writes, hasLength(2));
      expect(
        s3.writes.every(
          (r) =>
              !r.headers.containsKey('if-match') &&
              !r.headers.containsKey('if-none-match'),
        ),
        isTrue,
      );
      expect(s3.objects['budget/a.yaml'], 'one');
    });

    test(
      'a 501 turns off only its own condition, for the rest of the store',
      () async {
        s3.conditions = ConditionSupport.refused;
        final old = s3.put('budget/a.yaml', 'base');

        final first = await store.writeBatch([
          RemotePut(name: 'a.yaml', content: 'one', expectedVersion: old),
        ]);
        await store.writeBatch([
          RemotePut(
            name: 'a.yaml',
            content: 'two',
            expectedVersion: first['a.yaml'],
          ),
        ]);
        await store.writeBatch([
          const RemotePut(name: 'n.yaml', content: 'n', expectedVersion: null),
        ]);

        expect(s3.objects['budget/a.yaml'], 'two');
        final puts = s3.writes.toList();
        expect(puts.map((r) => r.headers['if-match']), [
          '"$old"',
          null,
          null,
          null,
          null,
        ]);
        // If-None-Match was still on until its own 501.
        expect(puts[3].headers['if-none-match'], '*');
        expect(puts[4].headers['if-none-match'], isNull);
      },
    );

    test("a DELETE's 501 leaves the PUT conditions on", () async {
      s3.refuseDeleteConditions = true;
      final old = s3.put('budget/a.yaml', 'a');
      final b = s3.put('budget/b.yaml', 'b');

      await store.writeBatch([
        RemoteDelete(name: 'a.yaml', expectedVersion: old),
      ]);
      await store.writeBatch([
        RemotePut(name: 'b.yaml', content: 'b2', expectedVersion: b),
      ]);

      expect(s3.objects.containsKey('budget/a.yaml'), isFalse);
      expect(s3.writes.last.headers['if-match'], '"$b"');
    });

    test(
      'a put whose answer has no ETag is left out of the versions',
      () async {
        s3.omitPutEtag = true;
        final versions = await store.writeBatch([
          const RemotePut(name: 'a.yaml', content: 'a', expectedVersion: null),
        ]);
        expect(versions, isEmpty);
        expect(s3.objects['budget/a.yaml'], 'a');
      },
    );

    test('a denied write is a problem, not a conflict', () async {
      s3.denied['write'] = {'budget/'};
      await expectLater(
        store.writeBatch([
          const RemotePut(name: 'a.yaml', content: 'a', expectedVersion: null),
        ]),
        throwsA(
          isA<S3AccessDenied>().having(
            (e) => e.operation,
            'operation',
            S3Operation.write,
          ),
        ),
      );
    });
  });
}
