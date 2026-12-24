@Tags(['integration'])
library;

import 'package:flatplan/src/providers/connect_problem.dart';
import 'package:flatplan/src/providers/remote_connect.dart';
import 'package:flatplan/src/providers/s3_connect_controller.dart';
import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flatplan/src/sync/s3/s3_provider.dart';
import 'package:flatplan/src/sync/s3/s3_settings.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/s3_servers.dart';

/// The connect form's controller against the real servers, with the
/// production API factory.
void main() {
  final servers = S3IntegrationServers.load();

  group('S3 connect', skip: s3SkipReason(servers), () {
    for (final server in s3ServersToDeclare(servers)) {
      group(server.target, () {
        late S3ConnectController controller;
        late String folder;

        setUp(() {
          folder = freshFolder();
          controller = S3ConnectController(
            apiFactory: ({required settings, required secret}) =>
                s3ApiFor(settings: settings, secret: secret),
          );
          controller
            ..setEndpoint(server.endpoint)
            ..setRegion(server.region)
            ..setAddressing(S3Addressing.path)
            ..setBucket(server.bucket)
            ..setFolder(folder)
            ..setAccessKeyId(server.accessKeyId);
        });

        tearDown(() => controller.dispose());

        /// Connects, trusting the run's certificate where one is offered.
        Future<void> connect(String secret) async {
          await controller.connect(secret);
          final offer = controller.pendingCertificate;
          if (offer != null) {
            expect(offer.fingerprint, servers!.fingerprint);
            await controller.trustCertificate();
          }
        }

        test(
          'connects, shows the folder, creates the vault and sees its push',
          () async {
            await connect(server.secretAccessKey);
            expect(controller.connectError, isNull);
            expect(controller.connected, isTrue);
            expect(controller.folderCheck?.kind, FolderCheckKind.missing);
            // Garage ignores conditions; SeaweedFS checks them.
            expect(controller.conditionsHonoured, server.target != 'garage');

            final settings = (await controller.prepareCreate())!;
            expect(settings.markerId, isNotNull);
            final store = realStore(settings, server.secretAccessKey);
            expect(await store.listTree(), isEmpty);
            await store.writeBatch([
              const RemotePut(
                name: '2026-09.yaml',
                content: 'a: 1\n',
                expectedVersion: null,
              ),
              const RemotePut(
                name: 'notes.txt',
                content: 'n',
                expectedVersion: null,
              ),
            ]);

            await connect(server.secretAccessKey);
            expect(controller.folderCheck?.kind, FolderCheckKind.periodFiles);
            expect(controller.folderCheck?.count, 1);
            expect(controller.otherFileCount, 1);
            // A second Create adopts the marker rather than replacing it.
            final again = (await controller.prepareCreate())!;
            expect(again.markerId, settings.markerId);
          },
        );

        test('a wrong secret gets the connect wording', () async {
          await connect('not-the-secret');
          expect(
            controller.connectError,
            isA<ConnectS3KeyRejected>().having(
              (e) => e.reason,
              'reason',
              S3KeyRejection.signatureMismatch,
            ),
          );
        });

        test('a read-only key is named before anything is created', () async {
          controller.setAccessKeyId(server.readOnlyAccessKeyId);
          await connect(server.readOnlySecretAccessKey);
          expect(controller.connectError, isA<ConnectS3KeyReadOnly>());
          expect(controller.connected, isFalse);
        });
      });
    }
  });
}
