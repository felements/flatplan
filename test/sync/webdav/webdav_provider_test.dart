import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flatplan/src/sync/webdav/webdav_provider.dart';
import 'package:flatplan/src/sync/webdav/webdav_remote_store.dart';
import 'package:flatplan/src/sync/webdav/webdav_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  const location = RemoteVaultLocation(
    kind: 'webdav',
    settings: {
      'url': 'https://cloud.example.com/remote.php/dav/files/alice/Budget/',
      'username': 'alice',
      'marker': '.flatplan-vault-0123456789abcdef',
    },
    secretNames: ['password'],
  );

  test('registers under the webdav kind', () {
    final registry = RemoteStoreRegistry();
    registerWebDavProvider(registry);
    expect(registry.supports('webdav'), isTrue);
    expect(registry.factoryFor('webdav'), same(webDavStoreFactory));
  });

  test('builds a store without a request', () async {
    final store = await webDavStoreFactory(location, {'password': 'p'});

    expect(store, isA<WebDavRemoteStore>());
    final webDav = store as WebDavRemoteStore;
    expect(webDav.settings.url, 'https://cloud.example.com/remote.php/dav/files/alice/Budget/');
    expect(webDav.settings.marker, '.flatplan-vault-0123456789abcdef');
    expect(webDav.api.username, 'alice');
    expect(webDav.api.password, 'p');
  });

  test('a missing password is a StateError', () async {
    await expectLater(webDavStoreFactory(location, {}), throwsStateError);
  });

  test('pins the certificate unless a client is given', () {
    final settings = WebDavSettings.fromSettings(location.settings);
    final client = MockClient((_) async => http.Response('', 200));

    expect(webDavApiFor(settings: settings, password: 'p').takeRejectedCertificate, isNotNull);
    final given = webDavApiFor(settings: settings, password: 'p', client: client);
    expect(given.client, same(client));
    expect(given.takeRejectedCertificate, isNull);
  });
}
