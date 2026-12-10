@Tags(['integration'])
library;

import 'package:flatplan/src/sync/gitea/gitea_api.dart';
import 'package:flatplan/src/sync/gitea/gitea_provider.dart';
import 'package:flatplan/src/sync/gitea/gitea_settings.dart';
import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/servers.dart';

/// The run.sh certificate is issued only for `git.flatplan.invalid`, and
/// these tests reach the servers as `localhost`: every handshake is a name
/// mismatch as well as an untrusted issuer, like an intranet server reached
/// by its IP address. A pin has to cover that.
void main() {
  final servers = IntegrationServers.load();
  final fingerprint = servers?.fingerprint ?? '';

  group('certificate pinning', skip: servers == null ? integrationSkip : null, () {
    for (final server in serversToDeclare(servers, 'gitea')) {
      group(server.target, () {
        /// An API client built the way the connect flow builds one, before
        /// a repository is chosen.
        GiteaApi apiPinnedTo(String? pin) {
          final api = giteaApiFor(
            settings: GiteaSettings(
              baseUrl: server.baseUrl,
              owner: '',
              repo: '',
              repoId: 0,
              branch: 'main',
              certFingerprint: pin,
            ),
            token: server.token,
          );
          addTearDown(api.client.close);
          return api;
        }

        Matcher offersTheScriptsCertificate() => throwsA(
          isA<CertificateRejected>()
              .having((e) => e.fingerprint, 'fingerprint', fingerprint)
              .having((e) => e.host, 'host', Uri.parse(server.baseUrl).host)
              .having((e) => e.subject, 'subject', contains('git.flatplan.invalid')),
        );

        test("an unpinned client is offered the script's certificate", () async {
          await expectLater(apiPinnedTo(null).version(), offersTheScriptsCertificate());
        });

        test('a wrong pin is refused', () async {
          final wrongPin = List.filled(32, '00').join(':');
          await expectLater(apiPinnedTo(wrongPin).version(), offersTheScriptsCertificate());
        });

        test('the right pin connects', () async {
          expect(await apiPinnedTo(fingerprint).version(), isNotEmpty);
        });
      });
    }
  });
}
