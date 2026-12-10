@Tags(['integration'])
library;

import 'package:flatplan/src/sync/gitea/gitea_provider.dart';
import 'package:flatplan/src/sync/gitea/gitea_settings.dart';
import 'package:flatplan/src/sync/gitlab/gitlab_http.dart';
import 'package:flatplan/src/sync/gitlab/gitlab_settings.dart';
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

  /// The pinning tests for [server]. [requestPinnedTo] builds an API client
  /// the way the connect flow builds one, before a repository is chosen,
  /// with [pin] as its pin, and makes one authenticated request with it.
  void pinningTests(IntegrationServer server, Future<void> Function(String? pin) requestPinnedTo) {
    Matcher offersTheScriptsCertificate() => throwsA(
      isA<CertificateRejected>()
          .having((e) => e.fingerprint, 'fingerprint', fingerprint)
          .having((e) => e.host, 'host', Uri.parse(server.baseUrl).host)
          .having((e) => e.subject, 'subject', contains('git.flatplan.invalid')),
    );

    test("an unpinned client is offered the script's certificate", () async {
      await expectLater(requestPinnedTo(null), offersTheScriptsCertificate());
    });

    test('a wrong pin is refused', () async {
      final wrongPin = List.filled(32, '00').join(':');
      await expectLater(requestPinnedTo(wrongPin), offersTheScriptsCertificate());
    });

    test('the right pin connects', () async {
      await requestPinnedTo(fingerprint);
    });
  }

  group('certificate pinning', () {
    for (final server in serversToDeclare(servers, 'gitea')) {
      group(server.target, skip: skipReason(servers, 'gitea'), () {
        pinningTests(server, (pin) async {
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
          expect(await api.version(), isNotEmpty);
        });
      });
    }

    for (final server in serversToDeclare(servers, 'gitlab')) {
      group(server.target, skip: skipReason(servers, 'gitlab'), () {
        pinningTests(server, (pin) async {
          final api = gitLabApiFor(
            settings: GitLabSettings(baseUrl: server.baseUrl, projectId: 0, projectPath: '', branch: 'main', certFingerprint: pin),
            token: server.token,
          );
          addTearDown(api.client.close);
          expect((await api.tokenInfo()).scopes, contains('api'));
        });
      });
    }
  });
}
