import 'dart:async';
import 'dart:io';

import 'package:flatplan/src/providers/connect_problem.dart';
import 'package:flatplan/src/providers/remote_connect.dart';
import 'package:flatplan/src/providers/webdav_connect_controller.dart';
import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flatplan/src/sync/webdav/webdav_api.dart';
import 'package:flatplan/src/sync/webdav/webdav_remote_store.dart';
import 'package:flatplan/src/sync/webdav/webdav_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'helpers/forward_request.dart';
import 'sync/webdav/fake_webdav.dart';

const newMarker = '.flatplan-vault-0123456789abcdef';
const storedMarker = '.flatplan-vault-aaaaaaaaaaaaaaaa';

String fixedHex(int digits) => digits == 8 ? '1a2b3c4d' : '0123456789abcdef';

/// Fails the first request with a handshake error, then forwards to [inner].
http.Client handshakeFailsOnce(http.Client inner) {
  var calls = 0;
  return MockClient((request) async {
    if (++calls == 1) throw const HandshakeException('untrusted');
    return forward(inner, request);
  });
}

void main() {
  late FakeWebDav server;

  setUp(() => server = FakeWebDav());

  WebDavConnectController make({
    WebDavSettings? existing,
    http.Client? client,
    CertificateRejected? offer,
  }) {
    var offered = false;
    return WebDavConnectController(
      existing: existing,
      randomHex: fixedHex,
      settleDelay: Duration.zero,
      apiFactory: ({required settings, required password}) => WebDavApi(
        client: client ?? server.client,
        username: settings.username,
        password: password,
        takeRejectedCertificate: () {
          if (offer == null || offered) return null;
          offered = true;
          return offer;
        },
      ),
    );
  }

  Iterable<String> probeFiles() => server.names.where((n) => n.startsWith('.flatplan-check-'));

  test('the provider builds a pinned client', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final api = container.read(webDavApiFactoryProvider)(
      settings: WebDavSettings(url: server.url, username: 'alice', marker: ''),
      password: 'p',
    );
    expect(api.takeRejectedCertificate, isNotNull);
    expect(api.username, 'alice');
  });

  group('connect', () {
    test('connects, probes and makes a marker', () async {
      final c = make();

      await c.connect('nas.local/dav/Мой бюджет', 'alice', 'secret');

      expect(c.connectError, isNull);
      expect(c.step, ConnectStep.target);
      expect(c.url, server.url);
      expect(c.marker, newMarker);
      expect(server.names, contains(newMarker));
      expect(server.content(newMarker), contains('FlatPlan'));
      expect(probeFiles(), isEmpty);
      expect(c.folder?.kind, WebDavFolderKind.empty);
      expect(c.suggestedName, 'Мой бюджет');
      expect(c.canSave, isTrue);
      expect(c.busy, isFalse);
      expect(
        c.toSettings().toSettings(),
        {'url': server.url, 'username': 'alice', 'marker': newMarker},
      );
      expect(c.password, 'secret');
    });

    test('adopts an existing marker', () async {
      server.write(storedMarker, 'FlatPlan vault');
      final c = make();

      await c.connect(server.url, 'alice', 'secret');

      expect(c.marker, storedMarker);
      expect(server.names.where(WebDavSettings.isMarkerName), [storedMarker]);
      expect(c.canSave, isTrue);
    });

    test('two devices connecting at once keep one marker', () async {
      const theirs = '.flatplan-vault-0000000000000000';
      server.beforeAnswer = (request) {
        if (request.method == 'PUT' && request.url.pathSegments.last == newMarker) {
          server.write(theirs, 'FlatPlan vault');
        }
      };
      final c = make();

      await c.connect(server.url, 'alice', 'secret');

      expect(c.marker, theirs);
      expect(server.names.where(WebDavSettings.isMarkerName), [theirs]);
      expect(c.canSave, isTrue);
    });

    test('a marker the listing does not show is hidesDotFiles', () async {
      server.answerOverride = (request) =>
          request.method == 'PUT' && request.url.pathSegments.last == newMarker ? http.Response('', 201) : null;
      final c = make();

      await c.connect(server.url, 'alice', 'secret');

      expect(c.connectError, isA<ConnectWebDavUnsafe>().having((e) => e.reason, 'reason', WebDavUnsafeReason.hidesDotFiles));
      expect(c.canSave, isFalse);
    });

    test('an unusable file is shown and blocks saving', () async {
      server.writeBytes('big.yaml', List.filled(5 * 1024 * 1024, 0x61));
      final c = make();

      await c.connect(server.url, 'alice', 'secret');

      expect(
        c.connectError,
        isA<ConnectRemoteFailed>().having(
          (e) => e.problem,
          'problem',
          isA<WebDavFileUnusable>().having((p) => p.reason, 'reason', WebDavFileProblem.tooLarge),
        ),
      );
      expect(c.canSave, isFalse);
    });

    test('counts period files and other files', () async {
      server
        ..write('2026-10-october.yaml', 'a')
        ..write('2026-12-december.yaml', 'b')
        ..write('2026-11-november.yaml', 'c')
        ..write('2026-11-november.conflict-20261201-0900.yaml', 'd')
        ..write('current_stats.md', 'e')
        ..write('photo.jpg', 'f');
      final c = make();

      await c.connect(server.url, 'alice', 'secret');

      final folder = c.folder!;
      expect(folder.kind, WebDavFolderKind.files);
      expect(folder.periodCount, 3);
      expect(folder.otherCount, 2);
      expect(folder.detail, '2026-10-october … 2026-12-december');
    });

    test('each empty field is named, and nothing is sent', () async {
      final c = make();

      await c.connect('  ', 'alice', 'secret');
      expect(c.connectError, isA<ConnectWebDavFieldMissing>().having((e) => e.field, 'field', WebDavField.address));
      await c.connect(server.url, ' ', 'secret');
      expect(c.connectError, isA<ConnectWebDavFieldMissing>().having((e) => e.field, 'field', WebDavField.user));
      await c.connect(server.url, 'alice', '');
      expect(c.connectError, isA<ConnectWebDavFieldMissing>().having((e) => e.field, 'field', WebDavField.password));
      expect(server.requests, isEmpty);
    });

    test('an address with %ff is invalid', () async {
      final c = make();

      await c.connect('https://nas.local/dav/%ff', 'alice', 'secret');

      expect(c.connectError, isA<ConnectWebDavAddressInvalid>());
      expect(server.requests, isEmpty);
    });

    test('a user name and password in the address are dropped', () async {
      final c = make();

      await c.connect('https://bob:hunter2@nas.local/dav/Мой бюджет/', 'alice', 'secret');

      expect(c.url, server.url);
      expect(c.toSettings().url, isNot(contains('hunter2')));
    });

    test('401 is CredentialsRejected', () async {
      server.answerOverride = (_) => http.Response('', 401);
      final c = make();

      await c.connect(server.url, 'alice', 'wrong');

      expect(c.connectError, isA<ConnectWebDavCredentialsRejected>());
      expect(c.step, ConnectStep.token);
    });

    test('a certificate is offered and trusting reconnects', () async {
      const offer = CertificateRejected(host: FakeWebDav.host, subject: 'CN=nas', fingerprint: 'AA:BB');
      final c = make(client: handshakeFailsOnce(server.client), offer: offer);

      await c.connect(server.url, 'alice', 'secret');
      expect(c.pendingCertificate, offer);
      expect(c.step, ConnectStep.token);

      await c.trustCertificate();

      expect(c.certFingerprint, 'AA:BB');
      expect(c.pendingCertificate, isNull);
      expect(c.canSave, isTrue);
      expect(c.toSettings().certFingerprint, 'AA:BB');
    });

    test('a redirect to the same host offers its address', () async {
      server.answerOverride = (request) => request.url.path.startsWith('/old')
          ? http.Response('', 301, headers: {'location': server.url})
          : null;
      final c = make();

      await c.connect('https://nas.local/old/', 'alice', 'secret');
      expect(
        c.connectError,
        isA<ConnectWebDavRedirects>()
            .having((e) => e.location, 'location', server.url)
            .having((e) => e.sameHost, 'sameHost', isTrue),
      );

      await c.useRedirectedAddress();

      expect(c.url, server.url);
      expect(c.canSave, isTrue);
    });

    test('a redirect from https to http is not offered', () async {
      server.answerOverride = (request) => request.url.scheme == 'https'
          ? http.Response('', 301, headers: {'location': 'http://nas.local/dav/'})
          : null;
      final c = make();

      await c.connect(server.url, 'alice', 'secret');

      expect(c.connectError, isA<ConnectWebDavRedirects>().having((e) => e.sameHost, 'sameHost', isFalse));
    });

    test('a redirect to another host only names it', () async {
      server.answerOverride = (_) => http.Response('', 302, headers: {'location': 'https://login.example/sso'});
      final c = make();

      await c.connect(server.url, 'alice', 'secret');
      expect(
        c.connectError,
        isA<ConnectWebDavRedirects>()
            .having((e) => e.location, 'location', 'https://login.example/sso/')
            .having((e) => e.sameHost, 'sameHost', isFalse),
      );
      final sent = server.requests.length;

      await c.useRedirectedAddress();

      expect(server.requests.length, sent);
      expect(c.url, server.url);
    });

    test('a redirect whose user info hides another host is not offered', () async {
      server.answerOverride = (request) => request.url.path.startsWith('/old')
          ? http.Response('', 301, headers: {'location': 'https://nas.local?x@evil.example/dav/'})
          : null;
      final c = make();

      await c.connect('https://nas.local/old/', 'alice', 'secret');
      expect(c.connectError, isA<ConnectWebDavRedirects>().having((e) => e.sameHost, 'sameHost', isFalse));
      final sent = server.requests.length;

      await c.useRedirectedAddress();

      expect(server.requests.length, sent);
    });

    test('the offered address is the one connected to', () async {
      server.answerOverride = (request) => request.url.path.startsWith('/old')
          ? http.Response('', 301, headers: {'location': '/dav/Мой бюджет'})
          : null;
      final c = make();

      await c.connect('https://nas.local/old/', 'alice', 'secret');

      expect(c.connectError, isA<ConnectWebDavRedirects>().having((e) => e.location, 'location', server.url));
    });

    test('a redirect without a Location is not WebDAV', () async {
      server.answerOverride = (_) => http.Response('', 301);
      final c = make();

      await c.connect(server.url, 'alice', 'secret');

      expect(c.connectError, isA<ConnectWebDavNotWebDav>().having((e) => e.address, 'address', server.url));
    });

    test('405 or a 200 page is not WebDAV', () async {
      final c = make();
      server.answerOverride = (_) => http.Response('', 405);
      await c.connect(server.url, 'alice', 'secret');
      expect(c.connectError, isA<ConnectWebDavNotWebDav>());

      server.answerOverride = (_) => http.Response('<html>Welcome</html>', 200);
      await c.connect(server.url, 'alice', 'secret');
      expect(c.connectError, isA<ConnectWebDavNotWebDav>());
    });

    test('a file at the address is not a folder', () async {
      final c = make();
      server.write('a.yaml', 'a');

      await c.connect(server.fileUrl('a.yaml'), 'alice', 'secret');

      expect(c.connectError, isA<ConnectRemoteFailed>().having((e) => e.problem, 'problem', isA<RemoteNotAFolder>()));
    });

    test('a missing folder offers creation', () async {
      server.folderExists = false;
      final c = make();

      await c.connect(server.url, 'alice', 'secret');

      expect(c.connectError, isNull);
      expect(c.step, ConnectStep.target);
      expect(c.folder?.kind, WebDavFolderKind.missing);
      expect(c.canSave, isFalse);
      expect(server.sent('PUT'), isEmpty);

      await c.createFolder();

      expect(server.sent('MKCOL'), hasLength(1));
      expect(server.folderExists, isTrue);
      expect(c.folder?.kind, WebDavFolderKind.empty);
      expect(server.names, [newMarker]);
      expect(c.canSave, isTrue);
    });

    test('creating a folder someone else just made goes on', () async {
      server.folderExists = false;
      final c = make();
      await c.connect(server.url, 'alice', 'secret');
      server.folderExists = true;

      await c.createFolder();

      expect(c.connectError, isNull);
      expect(c.canSave, isTrue);
    });

    test('creating below a missing parent names the parent', () async {
      server
        ..folderExists = false
        ..parentExists = false;
      final c = make();
      await c.connect(server.url, 'alice', 'secret');

      await c.createFolder();

      expect(c.connectError, isA<ConnectWebDavParentMissing>().having((e) => e.parent, 'parent', 'nas.local · dav'));
      expect(c.canSave, isFalse);
    });

    test('creating a folder without write access is ReadOnly', () async {
      server.folderExists = false;
      final c = make();
      await c.connect(server.url, 'alice', 'secret');
      server.readOnly = true;

      await c.createFolder();

      expect(c.connectError, isA<ConnectWebDavReadOnly>());
    });

    for (final flavor in WebDavFlavor.values) {
      test('a read-only account is ReadOnly (${flavor.name})', () async {
        server = FakeWebDav(flavor: flavor)..readOnly = true;
        final c = make();

        await c.connect(server.url, 'alice', 'secret');

        expect(c.connectError, isA<ConnectWebDavReadOnly>());
        expect(c.canSave, isFalse);
      });
    }

    test('a server that hides dot-files is unsafe', () async {
      server.hideDotFiles = true;
      final c = make();

      await c.connect(server.url, 'alice', 'secret');

      expect(c.connectError, isA<ConnectWebDavUnsafe>().having((e) => e.reason, 'reason', WebDavUnsafeReason.hidesDotFiles));
      expect(server.names.where(WebDavSettings.isMarkerName), isEmpty);
      expect(c.canSave, isFalse);
    });

    test('a probe leftover is a warning', () async {
      server.answerOverride = (request) =>
          request.method == 'DELETE' &&
              request.url.pathSegments.last == '.flatplan-check-1a2b3c4d-a' &&
              request.headers['If-Match'] == null
          ? http.Response('', 500)
          : null;
      final c = make();

      await c.connect(server.url, 'alice', 'secret');

      expect(c.connectError, isNull);
      expect(c.probeLeftovers, ['.flatplan-check-1a2b3c4d-a']);
      expect(c.canSave, isTrue);
    });

    test('an answer for a previous address is dropped', () async {
      final c = make();
      server.beforeAnswer = (request) {
        if (request.method == 'PROPFIND') c.setUrl('https://other.example/dav/');
      };

      await c.connect(server.url, 'alice', 'secret');

      expect(c.step, ConnectStep.token);
      expect(c.connectError, isNull);
      expect(c.url, 'https://other.example/dav/');
      expect(server.sent('PUT'), isEmpty);
      expect(c.canSave, isFalse);
    });

    test('a failure for a previous address is dropped too', () async {
      final c = make();
      server.beforeAnswer = (request) => c.setUrl('https://other.example/dav/');
      server.answerOverride = (_) => http.Response('', 401);

      await c.connect(server.url, 'alice', 'secret');

      expect(c.connectError, isNull);
    });

    test('a refusal for a previous address is dropped', () async {
      final c = make();
      server.beforeAnswer = (request) => c.setUrl('https://other.example/dav/');
      server.answerOverride = (_) => http.Response('', 405);

      await c.connect(server.url, 'alice', 'secret');

      expect(c.connectError, isNull);
    });

    test('creating a folder sends nothing more once the address changed', () async {
      server.folderExists = false;
      final c = make();
      await c.connect(server.url, 'alice', 'secret');
      server.beforeAnswer = (request) {
        if (request.method == 'MKCOL') c.setUrl('https://other.example/dav/');
      };
      server.answerOverride = (request) => request.method == 'MKCOL' ? http.Response('', 405) : null;
      final before = server.requests.length;

      await c.createFolder();

      expect(server.requests.length - before, 1, reason: 'only the MKCOL');
      expect(c.connectError, isNull);
    });

    test('another address drops the trusted certificate', () async {
      const offer = CertificateRejected(host: FakeWebDav.host, subject: 'CN=nas', fingerprint: 'AA:BB');
      final c = make(client: handshakeFailsOnce(server.client), offer: offer);
      await c.connect(server.url, 'alice', 'secret');
      await c.trustCertificate();

      c.setUrl('https://other.example/dav/');

      expect(c.certFingerprint, isNull);
      expect(c.step, ConnectStep.token);
      expect(c.canSave, isFalse);
    });

    test('back returns to sign-in and drops the connection', () async {
      final c = make();
      await c.connect(server.url, 'alice', 'secret');

      c.back();

      expect(c.step, ConnectStep.token);
      expect(c.canSave, isFalse);
      expect(c.folder, isNull);
      expect(c.marker, isNull);
    });

    test('a slow folder creation never moves the form after back', () async {
      server.folderExists = false;
      final gate = Completer<void>();
      final c = make(
        client: MockClient((request) async {
          if (request.method == 'MKCOL') await gate.future;
          return forward(server.client, request);
        }),
      );
      await c.connect(server.url, 'alice', 'secret');
      final pending = c.createFolder();
      await Future<void>.delayed(Duration.zero);

      c.back();
      gate.complete();
      await pending;

      expect(c.step, ConnectStep.token);
      expect(c.canSave, isFalse);
      expect(server.sent('PUT'), isEmpty);
    });
  });

  group('edit', () {
    final existing = WebDavSettings(
      url: FakeWebDav().url,
      username: 'alice',
      marker: storedMarker,
    );

    test('starts at the vault step with the stored location', () {
      final c = make(existing: existing);

      expect(c.step, ConnectStep.target);
      expect(c.url, existing.url);
      expect(c.username, 'alice');
      expect(c.marker, storedMarker);
      expect(c.canSave, isFalse);
    });

    test('another user without the marker is MarkerMissing and writes nothing', () async {
      final c = make(existing: existing);

      await c.verifyReplacementCredentials('bob', 'pw');

      expect(c.connectError, isA<ConnectWebDavMarkerMissing>());
      expect(c.markerFound, isFalse);
      expect(server.sent('PUT'), isEmpty);
      expect(server.sent('DELETE'), isEmpty);
      expect(c.canSave, isFalse);
    });

    test('the same user with a new password verifies', () async {
      server.write(storedMarker, 'FlatPlan vault');
      final c = make(existing: existing);

      await c.verifyReplacementCredentials('alice', 'new');

      expect(c.connectError, isNull);
      expect(c.markerFound, isTrue);
      expect(c.password, 'new');
      expect(server.sent('PUT'), isNotEmpty, reason: 'the probe ran');
      expect(probeFiles(), isEmpty);
      expect(c.canSave, isTrue);
      expect(c.toSettings().marker, storedMarker);
    });

    test('a replacement user name is saved', () async {
      server.write(storedMarker, 'FlatPlan vault');
      final c = make(existing: existing);

      await c.verifyReplacementCredentials('alice2', 'new');

      expect(c.toSettings().username, 'alice2');
    });

    test('a rejected replacement is CredentialsRejected', () async {
      server.answerOverride = (_) => http.Response('', 401);
      final c = make(existing: existing);

      await c.verifyReplacementCredentials('alice', 'wrong');

      expect(c.connectError, isA<ConnectWebDavCredentialsRejected>());
      expect(c.canSave, isFalse);
    });

    test('a redirect while editing offers no address and keeps the marker', () async {
      server.write(storedMarker, 'FlatPlan vault');
      final c = make(existing: existing);
      await c.checkFolder('pw');
      expect(c.markerFound, isTrue);
      server.answerOverride = (request) =>
          http.Response('', 301, headers: {'location': 'https://${FakeWebDav.host}/elsewhere/'});
      await c.checkFolder('pw');
      expect(c.connectError, isA<ConnectWebDavRedirects>());
      final sent = server.requests.length;

      await c.useRedirectedAddress();
      await c.connect('https://${FakeWebDav.host}/elsewhere/', 'alice', 'pw');

      expect(server.requests.length, sent, reason: 'the address of a vault cannot change while editing');
      expect(c.url, existing.url);
      expect(c.marker, storedMarker);
      expect(c.step, ConnectStep.target);
    });

    test('a missing folder is an error when editing', () async {
      server.folderExists = false;
      final c = make(existing: existing);

      await c.verifyReplacementCredentials('alice', 'new');

      expect(
        c.connectError,
        isA<ConnectRemoteFailed>().having((e) => e.problem, 'problem', isA<WebDavFolderMissing>()),
      );
      expect(c.canSave, isFalse);
    });

    test('fetching the certificate with a rejected password is CredentialsRejected', () async {
      server.answerOverride = (_) => http.Response('', 401);
      final c = make(existing: existing);

      await c.fetchCurrentCertificate('stored');

      expect(c.connectError, isA<ConnectWebDavCredentialsRejected>());
    });

    test('trust again keeps the location', () async {
      const offer = CertificateRejected(host: FakeWebDav.host, subject: 'CN=nas', fingerprint: 'NEW');
      final c = make(existing: existing, client: handshakeFailsOnce(server.client), offer: offer);

      await c.fetchCurrentCertificate('stored');
      expect(c.pendingCertificate, offer);

      await c.trustCertificate();

      expect(c.certFingerprint, 'NEW');
      expect(c.canSave, isTrue);
      final saved = c.toSettings();
      expect(saved.url, existing.url);
      expect(saved.marker, storedMarker);
      expect(saved.certFingerprint, 'NEW');
      expect(server.sent('PUT'), isEmpty);
    });

    test('check folder finds the marker', () async {
      server
        ..write(storedMarker, 'FlatPlan vault')
        ..write('2026-12-december.yaml', 'a');
      final c = make(existing: existing);

      await c.checkFolder('stored');

      expect(c.connectError, isNull);
      expect(c.markerFound, isTrue);
      expect(c.folder?.periodCount, 1);
      expect(server.sent('PUT'), isEmpty);
    });

    test('use this folder makes a new marker', () async {
      server.write('2026-12-december.yaml', 'a');
      final c = make(existing: existing);
      await c.checkFolder('stored');
      expect(c.markerFound, isFalse);
      expect(c.folder?.periodCount, 1);

      await c.useFolder();

      expect(c.connectError, isNull);
      expect(c.newMarker, newMarker);
      expect(server.names, contains(newMarker));
      expect(c.markerFound, isTrue);
      expect(c.canSave, isTrue);
      expect(c.toSettings().marker, newMarker);
    });

    test('use this folder is refused while the marker is there', () async {
      server.write(storedMarker, 'FlatPlan vault');
      final c = make(existing: existing);
      await c.checkFolder('stored');

      await c.useFolder();

      expect(c.newMarker, isNull);
      expect(server.sent('PUT'), isEmpty);
    });

    test('use this folder runs the probe', () async {
      server.readOnly = true;
      final c = make(existing: existing);
      await c.checkFolder('stored');

      await c.useFolder();

      expect(c.connectError, isA<ConnectWebDavReadOnly>());
      expect(c.newMarker, isNull);
    });
  });

  test('webDavConnectProblemOf names a 401 as the credentials', () {
    expect(
      WebDavConnectController.webDavConnectProblemOf(const RemoteAuthRejected(provider: RemoteProvider.webdav)),
      isA<ConnectWebDavCredentialsRejected>(),
    );
    expect(
      WebDavConnectController.webDavConnectProblemOf(const WebDavStorageFull()),
      isA<ConnectRemoteFailed>(),
    );
    expect(WebDavConnectController.webDavConnectProblemOf(StateError('x')), isA<ConnectUnexpected>());
  });

  test('a folder state counts only synced names', () {
    final state = WebDavFolderState.fromNames(['a.yaml', 'b.md', 'a.conflict-20261201-0900.yaml']);
    expect(state.periodCount, 1);
    expect(state.otherCount, 2);
    expect(state.detail, 'a');
    expect(WebDavFolderState.fromNames([]).kind, WebDavFolderKind.empty);
    expect(WebDavRemoteStore.isSyncedName('a.yaml'), isTrue);
  });
}
