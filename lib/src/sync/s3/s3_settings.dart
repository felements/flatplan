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

/// What the connect probe found a server does with one conditional header.
enum S3Condition {
  /// A failed condition is answered 412 and nothing is written.
  honoured,

  /// The write goes through whatever the condition says.
  ignored,

  /// A request carrying the condition is refused (501, 400 or 405), so it
  /// is never sent.
  refused;

  /// [name] read back; anything else (absent, a value from a newer build)
  /// is [ignored]: the notice shows and the condition is still sent.
  static S3Condition read(Object? value) =>
      values.firstWhere((c) => c.name == value, orElse: () => ignored);
}

/// Why virtual-hosted style cannot work for an endpoint and bucket.
enum S3VirtualHostProblem {
  /// The endpoint is an IP address or `localhost`: no host name to put the
  /// bucket in front of.
  ipOrLocalhost,

  /// `my.bucket.s3.example.com` is not covered by the server's wildcard
  /// certificate.
  dottedBucketOverHttps,

  /// Host names have no case and no `_`, so a bucket with capital letters
  /// or underscores cannot be named in one.
  capitals,
}

/// Typed view over an S3 vault's non-secret settings map. The store, the
/// form and the location line go through this and never read raw keys.
class S3Settings {
  static const kind = 's3';
  static const secretName = 'secret_access_key';

  /// The marker object's name inside the vault folder.
  static const markerName = '.flatplan-vault';

  /// Scheme, host and optional port, without a path or trailing slash.
  final String endpoint;
  final String region;
  final String bucket;

  /// No leading or trailing slash; empty is the bucket root.
  final String folder;
  final S3Addressing addressing;
  final String accessKeyId;
  final String? certFingerprint;

  /// The content of the folder's `.flatplan-vault` marker, and its ETag
  /// when last seen. Null only while a vault is being connected.
  final String? markerId;
  final String? markerEtag;

  final S3Condition putIfMatch;
  final S3Condition putIfNoneMatch;
  final S3Condition deleteIfMatch;

  const S3Settings({
    required this.endpoint,
    required this.region,
    required this.bucket,
    required this.addressing,
    required this.accessKeyId,
    this.folder = '',
    this.certFingerprint,
    this.markerId,
    this.markerEtag,
    this.putIfMatch = S3Condition.ignored,
    this.putIfNoneMatch = S3Condition.ignored,
    this.deleteIfMatch = S3Condition.ignored,
  });

  factory S3Settings.fromSettings(Map<String, dynamic> settings) => S3Settings(
    endpoint: settings['endpoint'] as String,
    region: settings['region'] as String,
    bucket: settings['bucket'] as String,
    folder: settings['folder'] as String? ?? '',
    addressing: S3Addressing.fromId(settings['addressing'] as String),
    accessKeyId: settings['access_key_id'] as String,
    certFingerprint: settings['cert_fingerprint'] as String?,
    markerId: settings['marker_id'] as String?,
    markerEtag: settings['marker_etag'] as String?,
    putIfMatch: S3Condition.read(settings['put_if_match']),
    putIfNoneMatch: S3Condition.read(settings['put_if_none_match']),
    deleteIfMatch: S3Condition.read(settings['delete_if_match']),
  );

  Map<String, dynamic> toSettings() => {
    'endpoint': endpoint,
    'region': region,
    'bucket': bucket,
    'folder': folder,
    'addressing': addressing.id,
    'access_key_id': accessKeyId,
    'cert_fingerprint': ?certFingerprint,
    'marker_id': ?markerId,
    'marker_etag': ?markerEtag,
    'put_if_match': putIfMatch.name,
    'put_if_none_match': putIfNoneMatch.name,
    'delete_if_match': deleteIfMatch.name,
  };

  S3Settings copyWith({
    String? endpoint,
    String? region,
    String? bucket,
    String? folder,
    S3Addressing? addressing,
    String? accessKeyId,
    String? certFingerprint,
    bool clearCertFingerprint = false,
    String? markerId,
    String? markerEtag,
    S3Condition? putIfMatch,
    S3Condition? putIfNoneMatch,
    S3Condition? deleteIfMatch,
  }) => S3Settings(
    endpoint: endpoint ?? this.endpoint,
    region: region ?? this.region,
    bucket: bucket ?? this.bucket,
    folder: folder ?? this.folder,
    addressing: addressing ?? this.addressing,
    accessKeyId: accessKeyId ?? this.accessKeyId,
    certFingerprint: clearCertFingerprint
        ? null
        : certFingerprint ?? this.certFingerprint,
    markerId: markerId ?? this.markerId,
    markerEtag: markerEtag ?? this.markerEtag,
    putIfMatch: putIfMatch ?? this.putIfMatch,
    putIfNoneMatch: putIfNoneMatch ?? this.putIfNoneMatch,
    deleteIfMatch: deleteIfMatch ?? this.deleteIfMatch,
  );

  Uri get endpointUri => Uri.parse(endpoint);

  /// The host requests go to, which is the host the pinned client trusts.
  String get requestHost => addressing == S3Addressing.virtualHost
      ? '$bucket.${endpointUri.host}'
      : endpointUri.host;

  /// `''` for the bucket root, else `<folder>/`.
  String get prefix => folder.isEmpty ? '' : '$folder/';

  String keyOf(String name) => '$prefix$name';

  String get markerKey => keyOf(markerName);

  bool get allConditionsHonoured =>
      putIfMatch == S3Condition.honoured &&
      putIfNoneMatch == S3Condition.honoured &&
      deleteIfMatch == S3Condition.honoured;

  String get locationLine =>
      '${endpointUri.host} · ${folder.isEmpty ? bucket : '$bucket/$folder'}';

  /// Trims, drops trailing slashes and defaults to `https://`.
  static String normalizeEndpoint(String raw) {
    var value = raw.trim().replaceAll(RegExp(r'/+$'), '');
    if (value.isNotEmpty && !value.contains('://')) value = 'https://$value';
    return value;
  }

  /// `http` or `https`, a host and an optional port; no user, path, query
  /// or fragment.
  static bool isValidEndpoint(String endpoint) {
    final uri = Uri.tryParse(endpoint);
    return uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty &&
        uri.userInfo.isEmpty &&
        (uri.path.isEmpty || uri.path == '/') &&
        !endpoint.contains('?') &&
        !endpoint.contains('#');
  }

  /// The region an AWS, Backblaze B2 or Cloudflare R2 endpoint names, or
  /// null.
  static String? regionFor(String endpoint) {
    final host = (Uri.tryParse(endpoint)?.host ?? '').toLowerCase();
    if (host == 's3.amazonaws.com') return 'us-east-1';
    final aws = RegExp(
      r'^s3[.-](?:dualstack\.)?([a-z0-9-]+)\.amazonaws\.com$',
    ).firstMatch(host);
    if (aws != null) return aws.group(1);
    final b2 = RegExp(r'^s3\.([a-z0-9-]+)\.backblazeb2\.com$').firstMatch(host);
    if (b2 != null) return b2.group(1);
    if (host.endsWith('.r2.cloudflarestorage.com')) return 'auto';
    return null;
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

  /// Letters, digits, `.`, `-` and `_`, and not `.` or `..`. Within that,
  /// each server checks its own naming rules (AWS: lowercase, 3 to 63
  /// characters; capitals and `_` only in old us-east-1 buckets). Anything
  /// else could change the request's address: a `.` or `..` path segment
  /// is dropped, and `#`, `?`, `@` or `:` in a host name move the
  /// authority away from the host the certificate is pinned for.
  static bool isValidBucket(String bucket) =>
      RegExp(r'^[A-Za-z0-9._-]+$').hasMatch(bucket) &&
      bucket != '.' &&
      bucket != '..';

  /// Letters, digits, `-`, `_` and `.`: the region is part of the signed
  /// credential scope, where a `/` or a space would break it.
  static bool isValidRegion(String region) =>
      RegExp(r'^[A-Za-z0-9._-]+$').hasMatch(region);

  /// No whitespace, `/` or `,`: the key ID is part of the `Authorization`
  /// header's credential.
  static bool isValidAccessKeyId(String id) =>
      id.isNotEmpty && !RegExp(r'[\s/,]').hasMatch(id);

  /// Virtual-hosted style for AWS, which prefers it; path style for every
  /// other server, where it is the setting that works most often.
  static S3Addressing defaultAddressingFor(String endpoint) {
    final host = Uri.tryParse(endpoint)?.host ?? '';
    return host == 'amazonaws.com' || host.endsWith('.amazonaws.com')
        ? S3Addressing.virtualHost
        : S3Addressing.path;
  }

  /// Why virtual-hosted style cannot address [bucket] at [endpoint], or
  /// null when it can.
  static S3VirtualHostProblem? virtualHostProblem(
    String endpoint,
    String bucket,
  ) {
    final uri = Uri.tryParse(endpoint);
    final host = uri?.host ?? '';
    final isIp = host.contains(':') || RegExp(r'^[0-9.]+$').hasMatch(host);
    if (isIp || host == 'localhost') return S3VirtualHostProblem.ipOrLocalhost;
    if (bucket != bucket.toLowerCase() || bucket.contains('_')) {
      return S3VirtualHostProblem.capitals;
    }
    if (bucket.contains('.') && uri?.scheme == 'https') {
      return S3VirtualHostProblem.dottedBucketOverHttps;
    }
    return null;
  }
}
