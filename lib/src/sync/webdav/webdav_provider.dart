import 'package:http/http.dart' as http;

import '../../models/models.dart';
import '../git_host/pinned_client.dart';
import '../remote_store.dart';
import 'webdav_api.dart';
import 'webdav_remote_store.dart';
import 'webdav_settings.dart';

/// The API client production code uses for a vault, trusting the vault's
/// pinned certificate. Tests pass [client] to skip the real network.
WebDavApi webDavApiFor({
  required WebDavSettings settings,
  required String password,
  http.Client? client,
}) {
  if (client != null) {
    return WebDavApi(client: client, username: settings.username, password: password);
  }
  final pinned = buildPinnedClient(
    host: settings.host,
    certFingerprint: settings.certFingerprint,
  );
  return WebDavApi(
    client: pinned.client,
    username: settings.username,
    password: password,
    takeRejectedCertificate: pinned.takeRejected,
  );
}

/// Builds a [WebDavRemoteStore] for a vault. Makes no request: a wrong
/// password or a missing folder surfaces at the first sync, so opening works
/// offline.
Future<RemoteStore> webDavStoreFactory(
  RemoteVaultLocation location,
  Map<String, String> secrets,
) async {
  final settings = WebDavSettings.fromSettings(location.settings);
  final password = secrets[WebDavSettings.secretName];
  if (password == null) {
    throw StateError('The WebDAV vault has no password in secure storage.');
  }
  return WebDavRemoteStore(
    api: webDavApiFor(settings: settings, password: password),
    settings: settings,
  );
}

void registerWebDavProvider(RemoteStoreRegistry registry) =>
    registry.register(WebDavSettings.kind, webDavStoreFactory);
