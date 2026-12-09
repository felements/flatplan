import 'package:http/http.dart' as http;

import '../../models/models.dart';
import '../git_host/pinned_client.dart';
import '../remote_store.dart';
import 'gitea_api.dart';
import 'gitea_remote_store.dart';
import 'gitea_settings.dart';

/// The API client production code uses for a vault, trusting the vault's
/// pinned certificate. Tests pass [client] to skip the real network.
GiteaApi giteaApiFor({
  required GiteaSettings settings,
  required String token,
  http.Client? client,
}) {
  if (client != null) {
    return GiteaApi(client: client, baseUrl: settings.baseUrl, token: token);
  }
  final pinned = buildPinnedClient(
    host: settings.host,
    certFingerprint: settings.certFingerprint,
  );
  return GiteaApi(
    client: pinned.client,
    baseUrl: settings.baseUrl,
    token: token,
    takeRejectedCertificate: pinned.takeRejected,
  );
}

/// Builds a [GiteaRemoteStore] for a vault. Makes no request: bad
/// credentials or a changed repository surface at the first sync, so
/// opening works offline.
Future<RemoteStore> giteaStoreFactory(
  RemoteVaultLocation location,
  Map<String, String> secrets,
) async {
  final settings = GiteaSettings.fromSettings(location.settings);
  final token = secrets[GiteaSettings.secretName];
  if (token == null) {
    throw StateError('The Gitea / Forgejo vault has no token in secure storage.');
  }
  return GiteaRemoteStore(
    api: giteaApiFor(settings: settings, token: token),
    settings: settings,
  );
}

void registerGiteaProvider(RemoteStoreRegistry registry) =>
    registry.register(GiteaSettings.kind, giteaStoreFactory);
