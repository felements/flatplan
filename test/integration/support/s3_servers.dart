import 'dart:convert';
import 'dart:io';

import 'package:flatplan/src/sync/s3/s3_api.dart';
import 'package:flatplan/src/sync/s3/s3_marker.dart';
import 'package:flatplan/src/sync/s3/s3_provider.dart';
import 'package:flatplan/src/sync/s3/s3_remote_store.dart';
import 'package:flatplan/src/sync/s3/s3_settings.dart';

const s3IntegrationSkip =
    'S3 servers are not running. Run tool/integration/run.sh s3.';

/// One S3 server started by `tool/integration/run.sh`: SeaweedFS over HTTPS
/// with the run's certificate, or Garage over plain HTTP.
class S3IntegrationServer {
  /// `seaweedfs` or `garage`.
  final String target;
  final String endpoint;
  final String region;
  final String bucket;
  final String accessKeyId;
  final String secretAccessKey;

  /// A key that may only read and list the bucket.
  final String readOnlyAccessKeyId;
  final String readOnlySecretAccessKey;

  /// The domain virtual-hosted style requests go under, where the server
  /// is set up for it (Garage).
  final String? virtualHostDomain;

  const S3IntegrationServer({
    required this.target,
    required this.endpoint,
    required this.region,
    required this.bucket,
    required this.accessKeyId,
    required this.secretAccessKey,
    required this.readOnlyAccessKeyId,
    required this.readOnlySecretAccessKey,
    this.virtualHostDomain,
  });

  factory S3IntegrationServer.fromJson(Map<String, dynamic> json) =>
      S3IntegrationServer(
        target: json['target'] as String,
        endpoint: json['endpoint'] as String,
        region: json['region'] as String,
        bucket: json['bucket'] as String,
        accessKeyId: json['access_key_id'] as String,
        secretAccessKey: json['secret_access_key'] as String,
        readOnlyAccessKeyId: json['read_only_access_key_id'] as String,
        readOnlySecretAccessKey: json['read_only_secret_access_key'] as String,
        virtualHostDomain: json['virtual_host_domain'] as String?,
      );

  bool get isHttps => endpoint.startsWith('https://');
}

/// The connection file run.sh writes for its S3 targets, named by
/// [environmentVariable].
class S3IntegrationServers {
  static const environmentVariable = 'FLATPLAN_INTEGRATION_S3';

  /// SHA-256 of the certificate SeaweedFS presents.
  final String fingerprint;
  final List<S3IntegrationServer> servers;

  const S3IntegrationServers({
    required this.fingerprint,
    required this.servers,
  });

  /// Null when the variable is unset or the file is missing.
  static S3IntegrationServers? load() {
    final path = Platform.environment[environmentVariable];
    if (path == null || path.isEmpty) return null;
    final file = File(path);
    if (!file.existsSync()) return null;
    final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    return S3IntegrationServers(
      fingerprint: json['fingerprint'] as String,
      servers: [
        for (final server in json['servers'] as List)
          S3IntegrationServer.fromJson(server as Map<String, dynamic>),
      ],
    );
  }

  S3IntegrationServer? byTarget(String target) =>
      servers.where((s) => s.target == target).firstOrNull;
}

/// Why the S3 tests (or those of [target]) are skipped in this run; null
/// when the run has the server.
String? s3SkipReason(S3IntegrationServers? servers, [String? target]) {
  if (servers == null) return s3IntegrationSkip;
  if (target != null && servers.byTarget(target) == null) {
    return 'No $target server in this run. Run tool/integration/run.sh $target.';
  }
  return null;
}

/// The servers to declare a group of tests for. With none in the run it is
/// one placeholder, so the tests are still declared, inside a skipped group,
/// and reported as skipped; skipped tests never read its empty fields.
Iterable<S3IntegrationServer> s3ServersToDeclare(
  S3IntegrationServers? servers,
) {
  final found = servers?.servers ?? const [];
  if (found.isNotEmpty) return found;
  return const [
    S3IntegrationServer(
      target: 's3',
      endpoint: '',
      region: '',
      bucket: '',
      accessKeyId: '',
      secretAccessKey: '',
      readOnlyAccessKeyId: '',
      readOnlySecretAccessKey: '',
    ),
  ];
}

/// A folder no other test uses: the tests share one bucket.
String freshFolder([String name = 'budget']) => 't-${randomHex(6)}/$name';

/// Settings for [folder] on [server], pinned to the run's certificate when
/// the server speaks HTTPS.
S3Settings s3SettingsFor(
  S3IntegrationServer server,
  S3IntegrationServers servers, {
  required String folder,
  bool readOnly = false,
  String? certFingerprint,
  bool pin = true,
}) => S3Settings(
  endpoint: server.endpoint,
  region: server.region,
  bucket: server.bucket,
  folder: folder,
  addressing: S3Addressing.path,
  accessKeyId: readOnly ? server.readOnlyAccessKeyId : server.accessKeyId,
  certFingerprint:
      certFingerprint ?? (server.isHttps && pin ? servers.fingerprint : null),
);

String secretOf(S3IntegrationServer server, {bool readOnly = false}) =>
    readOnly ? server.readOnlySecretAccessKey : server.secretAccessKey;

/// The production client for [settings]: the pinned client, real sockets.
S3Api realApi(S3Settings settings, String secret) =>
    s3ApiFor(settings: settings, secret: secret);

/// Makes [settings]' folder a vault as Create does: writes its marker and
/// returns the settings with the marker's id and listed ETag.
Future<S3Settings> createVault(S3Settings settings, String secret) async {
  final api = realApi(settings, secret);
  final id = newMarkerId();
  await api.putObject(settings.markerKey, markerContent(id), ifNoneMatch: '*');
  final listing = await api.listFolder(settings.prefix);
  final etag = listing.objects
      .singleWhere((o) => o.key == settings.markerKey)
      .etag;
  return settings.copyWith(markerId: id, markerEtag: etag);
}

/// A store on a vault folder, through the production client.
S3RemoteStore realStore(S3Settings settings, String secret) =>
    S3RemoteStore(api: realApi(settings, secret));
