import 'package:http/http.dart' as http;

import '../../models/models.dart';
import '../git_host/pinned_client.dart';
import '../remote_store.dart';
import 's3_api.dart';
import 's3_remote_store.dart';
import 's3_settings.dart';

/// The API client production code uses for a vault, trusting the vault's
/// pinned certificate for the host requests go to (the bucket's host in
/// virtual-hosted style). Tests pass [client] to skip the real network.
S3Api s3ApiFor({
  required S3Settings settings,
  required String secret,
  http.Client? client,
}) {
  if (client != null) {
    return S3Api(client: client, settings: settings, secretAccessKey: secret);
  }
  final pinned = buildPinnedClient(
    host: settings.requestHost,
    certFingerprint: settings.certFingerprint,
  );
  return S3Api(
    client: pinned.client,
    settings: settings,
    secretAccessKey: secret,
    takeRejectedCertificate: pinned.takeRejected,
  );
}

/// Builds an [S3RemoteStore] for a vault. Makes no request: a refused key
/// or a changed folder surfaces at the first sync, so opening works
/// offline.
Future<RemoteStore> s3StoreFactory(
  RemoteVaultLocation location,
  Map<String, String> secrets,
) async {
  final settings = S3Settings.fromSettings(location.settings);
  final secret = secrets[S3Settings.secretName];
  if (secret == null) {
    throw StateError(
      'The S3 vault has no secret access key in secure storage.',
    );
  }
  return S3RemoteStore(
    api: s3ApiFor(settings: settings, secret: secret),
  );
}

void registerS3Provider(RemoteStoreRegistry registry) =>
    registry.register(S3Settings.kind, s3StoreFactory);
