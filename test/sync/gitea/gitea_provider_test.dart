import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/sync/gitea/gitea_provider.dart';
import 'package:flatplan/src/sync/gitea/gitea_remote_store.dart';
import 'package:flatplan/src/sync/gitea/gitea_settings.dart';
import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  const location = RemoteVaultLocation(
    kind: 'gitea',
    settings: {
      'base_url': 'https://git.example.com',
      'owner': 'alice',
      'repo': 'budget',
      'repo_id': 42,
      'branch': 'main',
      'folder': 'budget',
    },
    secretNames: ['token'],
  );

  test('registers under the gitea kind', () {
    final registry = RemoteStoreRegistry();
    registerGiteaProvider(registry);
    expect(registry.supports('gitea'), isTrue);
    expect(registry.factoryFor('gitea'), same(giteaStoreFactory));
  });

  test('builds a store without a request', () async {
    final store = await giteaStoreFactory(location, {'token': 't'});

    expect(store, isA<GiteaRemoteStore>());
    final gitea = store as GiteaRemoteStore;
    expect(gitea.settings.repoId, 42);
    expect(gitea.settings.fullName, 'alice/budget');
    expect(gitea.api.token, 't');
    expect(gitea.api.baseUrl, 'https://git.example.com');
  });

  test('a missing token is a StateError', () async {
    await expectLater(giteaStoreFactory(location, {}), throwsStateError);
  });

  test('pins the certificate unless a client is given', () {
    final settings = GiteaSettings.fromSettings(location.settings);
    final client = MockClient((_) async => http.Response('', 200));

    expect(giteaApiFor(settings: settings, token: 't').takeRejectedCertificate, isNotNull);
    final given = giteaApiFor(settings: settings, token: 't', client: client);
    expect(given.client, same(client));
    expect(given.takeRejectedCertificate, isNull);
  });
}
