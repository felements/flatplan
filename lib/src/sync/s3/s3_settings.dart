/// How a bucket is addressed: in the path (`endpoint/bucket/key`) or in the
/// host name (`bucket.endpoint/key`).
enum S3Addressing {
  path('path'),
  virtualHost('virtual_host');

  /// The value stored in a vault's settings.
  final String id;

  const S3Addressing(this.id);

  static S3Addressing fromId(String id) => values.firstWhere(
    (a) => a.id == id,
    orElse: () => throw FormatException('addressing', id),
  );
}

/// Typed view over an S3 vault's non-secret settings map. The store, the
/// form and the location line go through this and never read raw keys.
class S3Settings {
  static const kind = 's3';
  static const secretName = 'secret_access_key';

  /// Scheme, host, optional port and path prefix, without a trailing slash.
  final String endpoint;
  final String region;
  final String bucket;

  /// No leading or trailing slash; empty is the bucket root.
  final String folder;
  final S3Addressing addressing;
  final String accessKeyId;
  final String? certFingerprint;

  /// False when the connect probe found that the server does not honour
  /// `If-Match` and `If-None-Match`: writes are then checked only against
  /// the listing taken just before them.
  final bool conditionalWrites;

  const S3Settings({
    required this.endpoint,
    required this.region,
    required this.bucket,
    required this.addressing,
    required this.accessKeyId,
    this.folder = '',
    this.certFingerprint,
    this.conditionalWrites = true,
  });

  factory S3Settings.fromSettings(Map<String, dynamic> settings) => S3Settings(
    endpoint: settings['endpoint'] as String,
    region: settings['region'] as String,
    bucket: settings['bucket'] as String,
    folder: settings['folder'] as String? ?? '',
    addressing: S3Addressing.fromId(settings['addressing'] as String),
    accessKeyId: settings['access_key_id'] as String,
    certFingerprint: settings['cert_fingerprint'] as String?,
    conditionalWrites: settings['conditional_writes'] as bool? ?? true,
  );

  Map<String, dynamic> toSettings() => {
    'endpoint': endpoint,
    'region': region,
    'bucket': bucket,
    'folder': folder,
    'addressing': addressing.id,
    'access_key_id': accessKeyId,
    if (certFingerprint != null) 'cert_fingerprint': certFingerprint,
    'conditional_writes': conditionalWrites,
  };

  S3Settings copyWith({
    String? endpoint,
    String? region,
    String? bucket,
    String? folder,
    S3Addressing? addressing,
    String? accessKeyId,
    String? certFingerprint,
    bool? conditionalWrites,
  }) => S3Settings(
    endpoint: endpoint ?? this.endpoint,
    region: region ?? this.region,
    bucket: bucket ?? this.bucket,
    folder: folder ?? this.folder,
    addressing: addressing ?? this.addressing,
    accessKeyId: accessKeyId ?? this.accessKeyId,
    certFingerprint: certFingerprint ?? this.certFingerprint,
    conditionalWrites: conditionalWrites ?? this.conditionalWrites,
  );

  Uri get endpointUri => Uri.parse(endpoint);

  /// The host requests go to, which is the host the pinned client trusts.
  String get requestHost => addressing == S3Addressing.virtualHost
      ? '$bucket.${endpointUri.host}'
      : endpointUri.host;

  /// `''` for the bucket root, else `<folder>/`.
  String get prefix => folder.isEmpty ? '' : '$folder/';

  String keyOf(String name) => '$prefix$name';

  String get locationLine =>
      '${endpointUri.host} · ${folder.isEmpty ? bucket : '$bucket/$folder'}';

  /// Trims, drops trailing slashes and defaults to `https://`.
  static String normalizeEndpoint(String raw) {
    var value = raw.trim().replaceAll(RegExp(r'/+$'), '');
    if (value.isNotEmpty && !value.contains('://')) value = 'https://$value';
    return value;
  }

  /// An `http` or `https` address with a host and nothing after its path.
  static bool isValidEndpoint(String endpoint) {
    final uri = Uri.tryParse(endpoint);
    return uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty &&
        !uri.hasQuery &&
        !uri.hasFragment &&
        !endpoint.contains('?') &&
        !endpoint.contains('#');
  }

  /// Trims, drops leading and trailing slashes and collapses repeated ones.
  static String normalizeFolder(String raw) => raw
      .trim()
      .replaceAll(RegExp(r'/{2,}'), '/')
      .replaceAll(RegExp(r'^/+|/+$'), '');

  /// False for a folder with a `.` or `..` segment: the URI would drop it,
  /// and requests would address another key than the one typed.
  static bool isValidFolder(String folder) =>
      folder.isEmpty ||
      folder.split('/').every((s) => s.isNotEmpty && s != '.' && s != '..');

  /// Not empty, no `/` and no whitespace. Each server checks its own naming
  /// rules beyond that.
  static bool isValidBucket(String bucket) =>
      bucket.isNotEmpty && !RegExp(r'[/\s]').hasMatch(bucket);

  /// Virtual-hosted style for AWS, which prefers it; path style for every
  /// other server, where it is the setting that works most often.
  static S3Addressing defaultAddressingFor(String endpoint) {
    final host = Uri.tryParse(endpoint)?.host ?? '';
    return host == 'amazonaws.com' || host.endsWith('.amazonaws.com')
        ? S3Addressing.virtualHost
        : S3Addressing.path;
  }
}
