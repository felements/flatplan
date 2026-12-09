import 'package:http/http.dart' as http;

import '../git_host/pinned_client.dart';
import 'gitlab_api.dart';
import 'gitlab_settings.dart';

/// The API client production code uses for a vault. Tests pass [client]
/// to skip the real network.
GitLabApi gitLabApiFor({
  required GitLabSettings settings,
  required String token,
  http.Client? client,
}) {
  if (client != null) {
    return GitLabApi(client: client, baseUrl: settings.baseUrl, token: token);
  }
  final pinned = buildPinnedClient(
    host: settings.host,
    certFingerprint: settings.certFingerprint,
  );
  return GitLabApi(
    client: pinned.client,
    baseUrl: settings.baseUrl,
    token: token,
    takeRejectedCertificate: pinned.takeRejected,
  );
}
