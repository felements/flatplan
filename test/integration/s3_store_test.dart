@Tags(['integration'])
library;

import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flatplan/src/sync/s3/s3_api.dart';
import 'package:flatplan/src/sync/s3/s3_probe.dart';
import 'package:flatplan/src/sync/s3/s3_provider.dart';
import 'package:flatplan/src/sync/s3/s3_remote_store.dart';
import 'package:flatplan/src/sync/s3/s3_settings.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/s3_servers.dart';

/// Answers every listing with one captured earlier, so the store's own
/// stale check passes and only the server can catch a stale write.
class _CapturedListingApi extends S3Api {
  final S3Listing captured;

  _CapturedListingApi(S3Api live, String secret, this.captured)
    : super(
        client: live.client,
        settings: live.settings,
        secretAccessKey: secret,
        takeRejectedCertificate: live.takeRejectedCertificate,
      );

  @override
  Future<S3Listing> listFolder(String prefix) async => captured;
}

void main() {
  final servers = S3IntegrationServers.load();

  group('S3 store', skip: s3SkipReason(servers), () {
    for (final server in s3ServersToDeclare(servers)) {
      group(server.target, () {
        late S3Settings settings;
        late String secret;
        late S3RemoteStore store;

        setUp(() async {
          secret = secretOf(server);
          settings = await createVault(
            s3SettingsFor(server, servers!, folder: freshFolder()),
            secret,
          );
          store = realStore(settings, secret);
        });

        test(
          'an empty vault folder lists empty; its marker is never listed',
          () async {
            expect(await store.listTree(), isEmpty);
          },
        );

        test(
          'put, list and read round-trip, multi-byte content and the returned versions included',
          () async {
            const period = 'name: Září\nnote: Café – 5 € · მადლობა\n';
            final versions = await store.writeBatch([
              const RemotePut(
                name: '2026-09.yaml',
                content: period,
                expectedVersion: null,
              ),
              const RemotePut(
                name: 'current_stats.md',
                content: '# Stats\n',
                expectedVersion: null,
              ),
            ]);

            final tree = await store.listTree();
            expect(
              tree.keys,
              unorderedEquals(['2026-09.yaml', 'current_stats.md']),
            );
            expect(versions, tree);
            final file = await store.read('2026-09.yaml');
            expect(file.content, period);
            expect(file.version, tree['2026-09.yaml']);
          },
        );

        test(
          'a folder with a space and Cyrillic letters, signed and encoded on the wire',
          () async {
            final odd = await createVault(
              s3SettingsFor(
                server,
                servers!,
                folder: freshFolder('мой бюджет 2026'),
              ),
              secret,
            );
            final oddStore = realStore(odd, secret);
            await oddStore.writeBatch([
              const RemotePut(
                name: 'Вересень (1).yaml',
                content: 'a: 1\n',
                expectedVersion: null,
              ),
            ]);

            expect((await oddStore.listTree()).keys, ['Вересень (1).yaml']);
            expect(
              (await oddStore.read('Вересень (1).yaml')).content,
              'a: 1\n',
            );
          },
        );

        test('updates and deletes against the listed versions', () async {
          final first = await store.writeBatch([
            const RemotePut(
              name: 'a.yaml',
              content: 'one',
              expectedVersion: null,
            ),
            const RemotePut(
              name: 'b.yaml',
              content: 'b',
              expectedVersion: null,
            ),
          ]);
          final second = await store.writeBatch([
            RemotePut(
              name: 'a.yaml',
              content: 'two',
              expectedVersion: first['a.yaml'],
            ),
            RemoteDelete(name: 'b.yaml', expectedVersion: first['b.yaml']!),
          ]);

          expect(await store.listTree(), {'a.yaml': second['a.yaml']});
          expect((await store.read('a.yaml')).content, 'two');
        });

        test(
          'a stale version seen in the fresh listing sends nothing',
          () async {
            final first = await store.writeBatch([
              const RemotePut(
                name: 'a.yaml',
                content: 'base',
                expectedVersion: null,
              ),
            ]);
            await realApi(
              settings,
              secret,
            ).putObject(settings.keyOf('a.yaml'), 'theirs');

            await expectLater(
              store.writeBatch([
                RemotePut(
                  name: 'a.yaml',
                  content: 'mine',
                  expectedVersion: first['a.yaml'],
                ),
              ]),
              throwsA(isA<RemoteConflict>()),
            );
            await expectLater(
              store.writeBatch([
                RemoteDelete(name: 'a.yaml', expectedVersion: first['a.yaml']!),
              ]),
              throwsA(isA<RemoteConflict>()),
            );
            expect((await store.read('a.yaml')).content, 'theirs');
          },
        );

        test(
          'a write landing after the listing: caught where the server checks conditions',
          () async {
            final findings =
                await S3WriteProbe(realApi(settings, secret)).run()
                    as S3ProbePassed;
            final first = await store.writeBatch([
              const RemotePut(
                name: 'a.yaml',
                content: 'base',
                expectedVersion: null,
              ),
            ]);
            final live = realApi(settings, secret);
            final captured = await live.listFolder(settings.prefix);
            await live.putObject(settings.keyOf('a.yaml'), 'theirs');
            final racing = S3RemoteStore(
              api: _CapturedListingApi(live, secret, captured),
            );

            final attempt = racing.writeBatch([
              RemotePut(
                name: 'a.yaml',
                content: 'mine',
                expectedVersion: first['a.yaml'],
              ),
            ]);
            if (findings.putIfMatch == S3Condition.honoured) {
              await expectLater(attempt, throwsA(isA<RemoteConflict>()));
              expect((await store.read('a.yaml')).content, 'theirs');
            } else {
              // The documented gap: a server that ignores If-Match lets the
              // stale write land.
              await attempt;
              expect((await store.read('a.yaml')).content, 'mine');
            }
          },
        );

        test('a listing of 120 files over pages of 50 is complete', () async {
          final api = realApi(settings, secret);
          await Future.wait([
            for (var i = 0; i < 120; i++)
              api.putObject(
                settings.keyOf('f${i.toString().padLeft(3, '0')}.yaml'),
                '$i',
              ),
          ]);
          final paged = S3RemoteStore(
            api: S3Api(
              client: api.client,
              settings: settings,
              secretAccessKey: secret,
              takeRejectedCertificate: api.takeRejectedCertificate,
              listPageSize: 50,
            ),
          );

          final tree = await paged.listTree();
          expect(tree, hasLength(120));
          expect(tree.keys, contains('f119.yaml'));
        });

        test(
          'a missing bucket, an unknown key and a wrong secret are problems, never an empty folder',
          () async {
            final bucket =
                'no-such-bucket-${settings.markerId!.substring(0, 8)}';
            final missing = realStore(
              settings.copyWith(bucket: bucket),
              secret,
            );
            // Both servers answer 404 NoSuchBucket (the design's Appendix A).
            await expectLater(
              missing.listTree(),
              throwsA(
                isA<S3BucketMissing>().having(
                  (e) => e.bucket,
                  'bucket',
                  bucket,
                ),
              ),
            );

            final unknown = realStore(
              settings.copyWith(accessKeyId: 'GK0000000000000000000000ff'),
              secret,
            );
            await expectLater(
              unknown.listTree(),
              throwsA(
                isA<S3KeyRejected>().having(
                  (e) => e.reason,
                  'reason',
                  S3KeyRejection.unknownKey,
                ),
              ),
            );

            final wrong = realStore(settings, 'not-the-secret');
            await expectLater(
              wrong.listTree(),
              throwsA(
                isA<S3KeyRejected>().having(
                  (e) => e.reason,
                  'reason',
                  S3KeyRejection.signatureMismatch,
                ),
              ),
            );
          },
        );

        test('a deleted marker stops the store', () async {
          await realApi(settings, secret).deleteObject(settings.markerKey);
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

        test(
          'a read-only key lists and reads, the probe calls it read-only, and a write is refused',
          () async {
            await store.writeBatch([
              const RemotePut(
                name: 'a.yaml',
                content: 'a',
                expectedVersion: null,
              ),
            ]);
            final readOnly = settings.copyWith(
              accessKeyId: server.readOnlyAccessKeyId,
            );
            final roSecret = secretOf(server, readOnly: true);
            final roStore = realStore(readOnly, roSecret);

            expect((await roStore.listTree()).keys, ['a.yaml']);
            expect((await roStore.read('a.yaml')).content, 'a');
            expect(
              await S3WriteProbe(realApi(readOnly, roSecret)).run(),
              isA<S3ProbeReadOnly>(),
            );
            await expectLater(
              roStore.writeBatch([
                const RemotePut(
                  name: 'b.yaml',
                  content: 'b',
                  expectedVersion: null,
                ),
              ]),
              throwsA(
                isA<S3AccessDenied>().having(
                  (e) => e.operation,
                  'operation',
                  S3Operation.write,
                ),
              ),
            );
          },
        );

        test('a clock 20 minutes off', () async {
          final skewed = S3Api(
            client: realApi(settings, secret).client,
            settings: settings,
            secretAccessKey: secret,
            now: () => DateTime.now().toUtc().add(const Duration(minutes: 20)),
          );
          final listing = skewed.listFolder(settings.prefix);
          if (server.target == 'seaweedfs') {
            await expectLater(listing, throwsA(isA<S3ClockSkewed>()));
          } else {
            // Measured: Garage v2.6.0 accepts it.
            expect((await listing).objects, isNotEmpty);
          }
        });
      });
    }
  });

  group('S3 certificate', skip: s3SkipReason(servers, 'seaweedfs'), () {
    test(
      'unpinned is offered the run\'s certificate, a wrong pin too, the right pin connects',
      () async {
        final server = servers!.byTarget('seaweedfs')!;
        final secret = secretOf(server);
        final folder = freshFolder();

        final unpinned = s3SettingsFor(
          server,
          servers,
          folder: folder,
          pin: false,
        );
        await expectLater(
          s3ApiFor(
            settings: unpinned,
            secret: secret,
          ).listFolder(unpinned.prefix),
          throwsA(
            isA<CertificateRejected>().having(
              (e) => e.fingerprint,
              'fingerprint',
              servers.fingerprint,
            ),
          ),
        );

        final wrongPin = unpinned.copyWith(
          certFingerprint: List.filled(32, '00').join(':'),
        );
        await expectLater(
          s3ApiFor(
            settings: wrongPin,
            secret: secret,
          ).listFolder(wrongPin.prefix),
          throwsA(
            isA<CertificateRejected>().having(
              (e) => e.fingerprint,
              'fingerprint',
              servers.fingerprint,
            ),
          ),
        );

        final pinned = unpinned.copyWith(certFingerprint: servers.fingerprint);
        expect(
          (await s3ApiFor(
            settings: pinned,
            secret: secret,
          ).listFolder(pinned.prefix)).objects,
          isEmpty,
        );
      },
    );
  });
}
