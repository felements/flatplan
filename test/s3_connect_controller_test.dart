import 'dart:io' show HandshakeException;

import 'package:flatplan/src/providers/connect_problem.dart';
import 'package:flatplan/src/providers/s3_connect_controller.dart';
import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flatplan/src/sync/s3/s3_api.dart';
import 'package:flatplan/src/sync/s3/s3_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'helpers/connect_english.dart';
import 'sync/s3/fake_s3.dart';

const markerId = '0123456789abcdef0123456789abcdef';
const cert = CertificateRejected(
  host: 's3.test',
  subject: 'CN=s3.test',
  fingerprint: 'AB:CD',
);

/// A server behind [s3]: its certificate is self-signed while [selfSigned]
/// and trusted once a request pins [cert]; [plainHttp] makes every https
/// handshake fail as a plain-http server does.
class Server {
  final FakeS3 s3 = FakeS3();
  bool selfSigned = false;
  bool plainHttp = false;
  final List<S3Settings> built = [];

  S3Api api({required S3Settings settings, required String secret}) {
    built.add(settings);
    final handshakeFails =
        plainHttp ||
        (selfSigned && settings.certFingerprint != cert.fingerprint);
    return S3Api(
      client: handshakeFails
          ? MockClient(
              (_) async =>
                  throw const HandshakeException('WRONG_VERSION_NUMBER'),
            )
          : s3.client,
      settings: settings,
      secretAccessKey: secret,
      takeRejectedCertificate: () => selfSigned && !plainHttp ? cert : null,
    );
  }
}

void main() {
  late Server server;
  late FakeS3 s3;
  late S3ConnectController controller;

  setUp(() {
    server = Server();
    s3 = server.s3;
    controller = S3ConnectController(apiFactory: server.api);
  });

  tearDown(() => controller.dispose());

  void fill({
    String endpoint = FakeS3.endpoint,
    String region = FakeS3.region,
    String? bucket,
    String folder = 'budget',
    String? keyId,
  }) {
    controller
      ..setEndpoint(endpoint)
      ..setRegion(region)
      ..setBucket(bucket ?? s3.bucket)
      ..setFolder(folder)
      ..setAccessKeyId(keyId ?? s3.accessKeyId);
  }

  String? error() => connectErrorEnglish(controller.connectError);

  group('fields', () {
    final cases =
        <String, (void Function(S3ConnectController), String, ConnectProblem)>{
          'endpoint': (
            (c) => c.setEndpoint(''),
            'x',
            const ConnectS3FieldMissing(S3Field.endpoint),
          ),
          'region': (
            (c) => c.setRegion('  '),
            'x',
            const ConnectS3FieldMissing(S3Field.region),
          ),
          'bucket': (
            (c) => c.setBucket(''),
            'x',
            const ConnectS3FieldMissing(S3Field.bucket),
          ),
          'access key id': (
            (c) => c.setAccessKeyId(''),
            'x',
            const ConnectS3FieldMissing(S3Field.accessKeyId),
          ),
          'secret': (
            (_) {},
            '',
            const ConnectS3FieldMissing(S3Field.secretAccessKey),
          ),
          'endpoint with a path': (
            (c) => c.setEndpoint('https://s3.test/bucket'),
            'x',
            const ConnectS3FieldInvalid(S3Field.endpoint),
          ),
          'endpoint of another scheme': (
            (c) => c.setEndpoint('ftp://s3.test'),
            'x',
            const ConnectS3FieldInvalid(S3Field.endpoint),
          ),
          'region with a slash': (
            (c) => c.setRegion('eu/1'),
            'x',
            const ConnectS3FieldInvalid(S3Field.region),
          ),
          'bucket with a space': (
            (c) => c.setBucket('my bucket'),
            'x',
            const ConnectS3FieldInvalid(S3Field.bucket),
          ),
          'folder with ..': (
            (c) => c.setFolder('a/../b'),
            'x',
            const ConnectS3FieldInvalid(S3Field.folder),
          ),
          'key id with a slash': (
            (c) => c.setAccessKeyId('AK/ID'),
            'x',
            const ConnectS3FieldInvalid(S3Field.accessKeyId),
          ),
        };
    for (final MapEntry(key: name, value: (change, secret, problem))
        in cases.entries) {
      test('$name is named and nothing is sent', () async {
        fill();
        change(controller);
        await controller.connect(secret);

        expect(error(), connectErrorEnglish(problem));
        expect(s3.requests, isEmpty);
        expect(controller.connected, isFalse);
      });
    }

    test(
      'virtual-hosted style refuses an IP endpoint, capitals and dots over https',
      () async {
        for (final (endpoint, bucket, reason) in [
          ('http://127.0.0.1:9000', 'b', S3VirtualHostProblem.ipOrLocalhost),
          ('http://localhost:9000', 'b', S3VirtualHostProblem.ipOrLocalhost),
          ('https://s3.test', 'Family', S3VirtualHostProblem.capitals),
          (
            'https://s3.test',
            'family.budget',
            S3VirtualHostProblem.dottedBucketOverHttps,
          ),
        ]) {
          fill(endpoint: endpoint, bucket: bucket);
          controller.setAddressing(S3Addressing.virtualHost);
          await controller.connect(s3.secretAccessKey);
          expect(
            error(),
            connectErrorEnglish(ConnectS3VirtualHostUnsuitable(reason)),
            reason: '$endpoint $bucket',
          );
        }
        expect(s3.requests, isEmpty);
      },
    );

    test(
      'the endpoint gets https:// and loses trailing slashes; the folder its slashes',
      () {
        controller
          ..setEndpoint('  s3.test//  ')
          ..setFolder('/a//b/');
        expect(controller.endpoint, 'https://s3.test');
        expect(controller.folder, 'a/b');
      },
    );

    test('the addressing follows the endpoint until the user picks one', () {
      controller.setEndpoint('https://s3.eu-central-1.amazonaws.com');
      expect(controller.addressing, S3Addressing.virtualHost);
      controller.setEndpoint('https://garage.example.org');
      expect(controller.addressing, S3Addressing.path);
      controller
        ..setAddressing(S3Addressing.virtualHost)
        ..setEndpoint('https://other.example.org');
      expect(controller.addressing, S3Addressing.virtualHost);
    });

    test(
      'the region is prefilled from the endpoint, never over a typed one',
      () {
        controller.setEndpoint('https://s3.eu-central-1.amazonaws.com');
        expect(controller.prefillRegion(), isTrue);
        expect(controller.region, 'eu-central-1');

        controller
          ..setRegion('garage')
          ..setEndpoint('https://s3.us-west-004.backblazeb2.com');
        expect(controller.prefillRegion(), isFalse);
        expect(controller.region, 'garage');

        controller
          ..setRegion('')
          ..setEndpoint('https://garage.example.org');
        expect(controller.prefillRegion(), isFalse);
        expect(controller.region, '');
      },
    );

    test('Connect prefills the region on its own', () async {
      fill(region: '');
      controller.setEndpoint('https://abc.r2.cloudflarestorage.com');
      await controller.connect(s3.secretAccessKey);
      expect(controller.region, 'auto');
    });

    test('a prefilled region keeps the answer of the Connect that filled '
        'it', () async {
      fill(region: '');
      controller.setEndpoint('https://abc.r2.cloudflarestorage.com');
      await controller.connect(s3.secretAccessKey);
      expect(controller.region, 'auto');
      // The fake's bucket is in another region than R2's "auto": that
      // answer is shown, not dropped as stale.
      expect(controller.connectError, isA<ConnectS3WrongRegion>());
    });
  });

  group('connect', () {
    test(
      'lists the folder, probes the key and shows what the folder holds',
      () async {
        s3
          ..put('budget/2026-08-august.yaml', 'a')
          ..put('budget/2026-09-september.yaml', 'b')
          ..put('budget/current_stats.md', 's')
          ..put('budget/notes.txt', 'n')
          ..put('budget/2026-09-september.conflict-1.yaml', 'c')
          ..put('budget/.DS_Store', 'x')
          ..put('budget/old/x.yaml', 'x');
        fill();

        await controller.connect(s3.secretAccessKey);

        expect(error(), isNull);
        expect(controller.connected, isTrue);
        expect(controller.secret, s3.secretAccessKey);
        expect(
          folderCheckEnglish(controller.folderCheck),
          '2 period files found',
        );
        expect(
          controller.folderCheck!.detail,
          '2026-08-august … 2026-09-september',
        );
        expect(controller.otherFileCount, 3);
        expect(controller.conditionsHonoured, isTrue);
        expect(controller.suggestedName, 'budget');
        expect(controller.canSave, isTrue);
        expect(
          s3.objects.keys.where((k) => k.contains('.flatplan-probe-')),
          isEmpty,
        );
        expect(s3.requests.first.url.queryParameters['prefix'], 'budget/');
      },
    );

    test('a folder with nothing in it will be created on first sync', () async {
      fill();
      await controller.connect(s3.secretAccessKey);
      expect(
        folderCheckEnglish(controller.folderCheck),
        'Folder not found, it will be created on first sync',
      );
      expect(controller.otherFileCount, 0);
    });

    test('a folder with only other files has no period files yet', () async {
      s3.put('budget/readme.md', 'r');
      fill();
      await controller.connect(s3.secretAccessKey);
      expect(
        folderCheckEnglish(controller.folderCheck),
        'No period files here yet, they will be created on first sync',
      );
      expect(controller.otherFileCount, 1);
    });

    test('the bucket root suggests the bucket as the name', () async {
      fill(folder: '');
      await controller.connect(s3.secretAccessKey);
      expect(controller.suggestedName, s3.bucket);
      expect(s3.requests.first.url.queryParameters['prefix'], '');
    });

    test('a server that ignores conditions is connected and says so', () async {
      s3.conditions = ConditionSupport.ignored;
      fill();
      await controller.connect(s3.secretAccessKey);
      expect(controller.connected, isTrue);
      expect(controller.conditionsHonoured, isFalse);
    });

    test('a server that refuses conditions is connected and says so', () async {
      s3.conditions = ConditionSupport.refused;
      fill();
      await controller.connect(s3.secretAccessKey);
      expect(controller.connected, isTrue);
      expect(controller.conditionsHonoured, isFalse);
    });

    test(
      'an object too large to sync stops the connection and is named',
      () async {
        s3.put('budget/backup.zip', 'x' * (4 * 1024 * 1024 + 1));
        fill();
        await controller.connect(s3.secretAccessKey);
        expect(controller.connectError, isA<ConnectRemoteFailed>());
        expect(error(), contains('family-budget/budget/backup.zip'));
        expect(controller.connected, isFalse);
      },
    );

    test('an unknown key and a wrong secret are named for the form', () async {
      fill(keyId: 'AKIDOTHER');
      await controller.connect(s3.secretAccessKey);
      expect(
        error(),
        'The server does not know the access key ID AKIDOTHER. Check it and try again.',
      );

      fill();
      await controller.connect('wrong-secret');
      expect(error(), startsWith('The server did not accept the signature'));
      expect(controller.connected, isFalse);
    });

    test(
      'a missing bucket reads as the sync status reads it; a wrong region '
      'asks for the region the server named, which the form can still take',
      () async {
        s3.bucketExists = false;
        fill();
        await controller.connect(s3.secretAccessKey);
        expect(
          controller.connectError,
          isA<ConnectRemoteFailed>().having(
            (c) => c.problem,
            'problem',
            isA<S3BucketMissing>(),
          ),
        );

        s3
          ..bucketExists = true
          ..override = (_) => http.Response(
            '<Error><Code>AuthorizationHeaderMalformed</Code><Region>eu-west-1</Region></Error>',
            400,
          );
        await controller.connect(s3.secretAccessKey);
        expect(
          controller.connectError,
          isA<ConnectS3WrongRegion>()
              .having((c) => c.region, 'region', 'eu-west-1')
              .having((c) => c.bucket, 'bucket', s3.bucket),
        );
        expect(
          error(),
          'Bucket family-budget is in region eu-west-1. Enter that region, '
          "and that region's endpoint if the provider has one per region.",
        );
      },
    );

    test(
      'a TLS failure at an endpoint typed without a scheme suggests http://',
      () async {
        server.plainHttp = true;
        fill(endpoint: 'nas.local:3900');
        await controller.connect(s3.secretAccessKey);
        expect(
          error(),
          'A secure connection to nas.local failed (WRONG_VERSION_NUMBER). If the server does not use https, type the '
          'endpoint with http:// in front.',
        );
      },
    );

    test('a TLS failure at an https:// endpoint does not', () async {
      server.plainHttp = true;
      fill(endpoint: 'https://nas.local:3900');
      await controller.connect(s3.secretAccessKey);
      expect(
        controller.connectError,
        isA<ConnectRemoteFailed>().having(
          (c) => c.problem,
          'problem',
          isA<RemoteUnreachable>(),
        ),
      );
    });

    test(
      'a self-signed certificate is offered, and trusting it connects with the pin',
      () async {
        server.selfSigned = true;
        fill();
        await controller.connect(s3.secretAccessKey);
        expect(controller.pendingCertificate, cert);
        expect(controller.connected, isFalse);

        await controller.trustCertificate();

        expect(controller.certFingerprint, 'AB:CD');
        expect(controller.connected, isTrue);
        expect(server.built.last.certFingerprint, 'AB:CD');
      },
    );

    test(
      'an offer for a host the form no longer points at is dropped',
      () async {
        server.selfSigned = true;
        fill();
        await controller.connect(s3.secretAccessKey);
        controller.setEndpoint('https://other.test');
        expect(controller.pendingCertificate, isNull);
        await controller.trustCertificate();
        expect(controller.certFingerprint, isNull);
      },
    );

    test(
      'a changed field drops the connection; a changed host also drops the pin',
      () async {
        server.selfSigned = true;
        fill();
        await controller.connect(s3.secretAccessKey);
        await controller.trustCertificate();
        expect(controller.connected, isTrue);

        controller.setFolder('other');
        expect(controller.connected, isFalse);
        expect(controller.folderCheck, isNull);
        expect(controller.certFingerprint, 'AB:CD');

        controller.setRegion('r2');
        expect(controller.certFingerprint, 'AB:CD');

        // Path style: the bucket is not part of the host.
        controller.setBucket('another');
        expect(controller.certFingerprint, 'AB:CD');

        controller.setAddressing(S3Addressing.virtualHost);
        expect(controller.certFingerprint, isNull);
      },
    );

    test('a second Connect while one runs (Enter in the secret field) '
        'does nothing', () async {
      fill();
      final first = controller.connect(s3.secretAccessKey);
      expect(controller.busy, isTrue);
      final requests = s3.requests.length;
      await controller.connect(s3.secretAccessKey);
      await controller.verifyReplacementKey(s3.secretAccessKey);
      expect(s3.requests.length, requests);
      await first;
      expect(controller.connected, isTrue);
      // One probe: one object written with If-None-Match first.
      expect(
        s3.writes.where((r) => r.headers['if-none-match'] == '*'),
        hasLength(2),
      );
    });

    test('an answer about fields changed meanwhile is dropped', () async {
      fill();
      final pending = controller.connect(s3.secretAccessKey);
      controller.setFolder('elsewhere');
      await pending;
      expect(controller.connected, isFalse);
      expect(controller.connectError, isNull);
    });

    test('a read-only key keeps the form and leaves nothing', () async {
      s3.denied['write'] = {'budget/'};
      fill();
      await controller.connect(s3.secretAccessKey);
      expect(
        error(),
        'This key can read the folder but not write to it (Access Denied). Give it permission to write and delete '
        'objects in the folder, or use another key.',
      );
      expect(controller.connected, isFalse);
      expect(s3.objects, isEmpty);
    });

    test('a key that cannot delete says it left the probe', () async {
      s3.denied['delete'] = {'budget/'};
      fill();
      await controller.connect(s3.secretAccessKey);
      expect(error(), contains('.flatplan-probe'));
      expect(controller.connected, isFalse);
      expect(s3.objects.keys.single, startsWith('budget/.flatplan-probe-'));
    });

    test(
      'a failure during the probe cleans up and shows the failure',
      () async {
        s3.override = (request) =>
            request.method == 'PUT' && request.headers.containsKey('if-match')
            ? http.Response('<Error><Code>SlowDown</Code></Error>', 503)
            : null;
        fill();
        await controller.connect(s3.secretAccessKey);
        expect(error(), 's3.test answered 503. Try again in a moment.');
        expect(s3.objects, isEmpty);
      },
    );

    group('the marker', () {
      test("a folder's marker is adopted on Create", () async {
        final etag = s3.put('budget/.flatplan-vault', '$markerId\n');
        fill();
        await controller.connect(s3.secretAccessKey);
        final settings = await controller.prepareCreate();

        expect(settings!.markerId, markerId);
        expect(settings.markerEtag, etag);
        expect(
          s3.writes.where((r) => r.url.path.endsWith('.flatplan-vault')),
          isEmpty,
        );
      });

      test('a .flatplan-vault far too long to be a marker does too', () async {
        s3.put('budget/.flatplan-vault', 'x' * (s3MaxMarkerBytes + 1));
        fill();
        await controller.connect(s3.secretAccessKey);
        expect(
          error(),
          'This folder holds a .flatplan-vault file that FlatPlan did not write (it begins with “…”). '
          'Use another folder.',
        );
        expect(controller.connected, isFalse);
      });

      test(
        'a .flatplan-vault FlatPlan did not write stops the connection',
        () async {
          s3.put('budget/.flatplan-vault', 'hello\nworld');
          fill();
          await controller.connect(s3.secretAccessKey);
          expect(
            error(),
            'This folder holds a .flatplan-vault file that FlatPlan did not write (it begins with “hello world”). '
            'Use another folder.',
          );
          expect(controller.connected, isFalse);
        },
      );

      test(
        'Create writes a new marker with If-None-Match and stores the listed ETag',
        () async {
          fill();
          await controller.connect(s3.secretAccessKey);
          final settings = await controller.prepareCreate();

          final write = s3.writes.lastWhere(
            (r) => r.url.path.endsWith('.flatplan-vault'),
          );
          expect(write.headers['if-none-match'], '*');
          expect(settings!.markerId, matches(RegExp(r'^[0-9a-f]{32}$')));
          expect(
            s3.objects['budget/.flatplan-vault'],
            '${settings.markerId}\n',
          );
          expect(settings.markerEtag, s3.etags['budget/.flatplan-vault']);
          expect(settings.putIfMatch, S3Condition.honoured);
          expect(settings.putIfNoneMatch, S3Condition.honoured);
          expect(settings.deleteIfMatch, S3Condition.honoured);
          expect(settings.bucket, s3.bucket);
          expect(settings.folder, 'budget');
        },
      );

      test(
        'Create on a server refusing conditions writes the marker plainly',
        () async {
          s3.conditions = ConditionSupport.refused;
          fill();
          await controller.connect(s3.secretAccessKey);
          final settings = await controller.prepareCreate();

          final write = s3.writes.lastWhere(
            (r) => r.url.path.endsWith('.flatplan-vault'),
          );
          expect(write.headers.containsKey('if-none-match'), isFalse);
          expect(settings!.putIfNoneMatch, S3Condition.refused);
          expect(settings.markerEtag, s3.etags['budget/.flatplan-vault']);
        },
      );

      test(
        "Create adopts the marker another device wrote a moment before",
        () async {
          const theirs = 'ffffffffffffffffffffffffffffffff';
          fill();
          await controller.connect(s3.secretAccessKey);
          s3.put('budget/.flatplan-vault', '$theirs\n');

          final settings = await controller.prepareCreate();

          expect(settings!.markerId, theirs);
          expect(s3.objects['budget/.flatplan-vault'], '$theirs\n');
          expect(settings.markerEtag, s3.etags['budget/.flatplan-vault']);
        },
      );

      for (final support in [
        ConditionSupport.ignored,
        ConditionSupport.refused,
      ]) {
        test('Create on a server that ${support.name} conditions lists the '
            'folder again and adopts the marker another device wrote since '
            'Connect, never writing over it', () async {
          s3.conditions = support;
          const theirs = 'ffffffffffffffffffffffffffffffff';
          fill();
          await controller.connect(s3.secretAccessKey);
          final theirEtag = s3.put('budget/.flatplan-vault', '$theirs\n');

          final settings = await controller.prepareCreate();

          expect(settings!.markerId, theirs);
          expect(settings.markerEtag, theirEtag);
          expect(s3.objects['budget/.flatplan-vault'], '$theirs\n');
          expect(
            s3.writes.where((r) => r.url.path.endsWith('.flatplan-vault')),
            isEmpty,
          );
        });
      }

      test('Create on a server that refuses If-None-Match after all, though '
          'the probe found it honoured, writes the marker plainly', () async {
        fill();
        await controller.connect(s3.secretAccessKey);
        s3.override = (request) =>
            request.method == 'PUT' &&
                request.url.path.endsWith('.flatplan-vault') &&
                request.headers.containsKey('if-none-match')
            ? http.Response(
                '<Error><Code>NotImplemented</Code><Message>m</Message></Error>',
                501,
              )
            : null;

        final settings = await controller.prepareCreate();

        expect(controller.connectError, isNull);
        expect(settings!.markerId, matches(RegExp(r'^[0-9a-f]{32}$')));
        expect(s3.objects['budget/.flatplan-vault'], '${settings.markerId}\n');
        expect(
          s3.writes
              .where((r) => r.url.path.endsWith('.flatplan-vault'))
              .map((r) => r.headers.containsKey('if-none-match')),
          [true, false],
        );
      });

      test('a failed Create returns nothing and says why', () async {
        fill();
        await controller.connect(s3.secretAccessKey);
        s3.denied['write'] = {'budget/'};

        expect(await controller.prepareCreate(), isNull);
        expect(controller.connectError, isA<ConnectRemoteFailed>());
      });
    });
  });

  group('the edit form', () {
    late S3Settings stored;

    setUp(() {
      final etag = s3.put('budget/.flatplan-vault', '$markerId\n');
      stored = S3Settings(
        endpoint: FakeS3.endpoint,
        region: FakeS3.region,
        bucket: s3.bucket,
        folder: 'budget',
        addressing: S3Addressing.path,
        accessKeyId: 'AKIDOLD',
        markerId: markerId,
        markerEtag: etag,
        putIfMatch: S3Condition.ignored,
        putIfNoneMatch: S3Condition.ignored,
        deleteIfMatch: S3Condition.ignored,
      );
      controller.dispose();
      controller = S3ConnectController(
        apiFactory: server.api,
        existing: stored,
      );
    });

    test('starts from the stored location', () {
      expect(controller.endpoint, FakeS3.endpoint);
      expect(controller.bucket, s3.bucket);
      expect(controller.folder, 'budget');
      expect(controller.accessKeyId, 'AKIDOLD');
      expect(controller.canSave, isFalse);
    });

    test(
      'a replacement key that reaches the vault is verified, with its findings',
      () async {
        controller.setAccessKeyId(s3.accessKeyId);
        await controller.verifyReplacementKey(s3.secretAccessKey);

        expect(error(), isNull);
        expect(controller.keyReplaced, isTrue);
        final saved = controller.editedSettings();
        expect(saved.accessKeyId, s3.accessKeyId);
        expect(saved.putIfMatch, S3Condition.honoured);
        expect(saved.markerId, markerId);
        expect(saved.markerEtag, stored.markerEtag);
      },
    );

    test(
      "a replacement key that sees another vault's marker is refused",
      () async {
        s3.put('budget/.flatplan-vault', 'ffffffffffffffffffffffffffffffff\n');
        controller.setAccessKeyId(s3.accessKeyId);
        await controller.verifyReplacementKey(s3.secretAccessKey);

        expect(error(), connectErrorEnglish(const ConnectS3OtherVault()));
        expect(controller.keyReplaced, isFalse);
        expect(controller.editedSettings().accessKeyId, 'AKIDOLD');
      },
    );

    test(
      'a replacement key that sees no marker is refused, before any write',
      () async {
        s3.objects.clear();
        s3.etags.clear();
        controller.setAccessKeyId(s3.accessKeyId);
        await controller.verifyReplacementKey(s3.secretAccessKey);

        expect(controller.connectError, isA<ConnectS3OtherVault>());
        expect(s3.writes, isEmpty);
      },
    );

    test(
      'Trust again after a verified replacement key keeps the new key',
      () async {
        controller.setAccessKeyId(s3.accessKeyId);
        await controller.verifyReplacementKey(s3.secretAccessKey);
        await controller.fetchCurrentCertificate('stored-secret');

        expect(controller.keyReplaced, isTrue);
        expect(controller.editedSettings().accessKeyId, s3.accessKeyId);
      },
    );

    test(
      'Trust again offers the changed certificate and saves its pin',
      () async {
        server.selfSigned = true;
        await controller.fetchCurrentCertificate('stored-secret');
        expect(controller.pendingCertificate, cert);
        expect(server.built.last.accessKeyId, 'AKIDOLD');

        await controller.trustCertificate();

        expect(controller.editedSettings().certFingerprint, 'AB:CD');
        expect(controller.editedSettings().accessKeyId, 'AKIDOLD');
        expect(controller.keyReplaced, isFalse);
      },
    );
  });
}
