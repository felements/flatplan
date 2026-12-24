import 'dart:convert';

/// Typed view over a WebDAV vault's non-secret settings map. The store, the
/// form and the location line go through this and never read raw keys.
class WebDavSettings {
  static const kind = 'webdav';
  static const secretName = 'password';

  /// Every vault folder holds a hidden file of this name plus 16 lowercase
  /// hex digits. A listing without the vault's own marker is an error, so an
  /// empty mount point or another account's folder never reads as an empty
  /// vault.
  static const markerPrefix = '.flatplan-vault-';

  static final _markerPattern = RegExp(r'^\.flatplan-vault-[0-9a-f]{16}$');

  /// The folder, normalised by [normalizeUrl]: it always ends with `/`.
  final String url;

  /// The login sent with Basic authentication.
  final String username;

  /// The marker file this vault requires, such as
  /// `.flatplan-vault-3f9a0c41d2b7e855`.
  final String marker;
  final String? certFingerprint;

  const WebDavSettings({
    required this.url,
    required this.username,
    required this.marker,
    this.certFingerprint,
  });

  factory WebDavSettings.fromSettings(Map<String, dynamic> settings) =>
      WebDavSettings(
        url: settings['url'] as String,
        username: settings['username'] as String,
        marker: settings['marker'] as String,
        certFingerprint: settings['cert_fingerprint'] as String?,
      );

  Map<String, dynamic> toSettings() => {
    'url': url,
    'username': username,
    'marker': marker,
    if (certFingerprint != null) 'cert_fingerprint': certFingerprint,
  };

  WebDavSettings copyWith({
    String? username,
    String? marker,
    String? certFingerprint,
  }) => WebDavSettings(
    url: url,
    username: username ?? this.username,
    marker: marker ?? this.marker,
    certFingerprint: certFingerprint ?? this.certFingerprint,
  );

  Uri get folderUri => Uri.parse(url);

  /// [name] as one encoded path segment below the folder.
  Uri fileUri(String name) => Uri.parse('$url${Uri.encodeComponent(name)}');

  String get host => folderUri.host;

  /// `host · path`, without a Nextcloud or ownCloud user root.
  String get locationLine => locationLineOf(url);

  /// The folder's last segment, decoded, or the host for a server's root.
  String get suggestedName {
    final segments = _segmentsOf(url);
    return segments.isEmpty ? host : segments.last;
  }

  /// [url] (normalised) as the vault list names it.
  static String locationLineOf(String url) {
    final uri = Uri.parse(url);
    var segments = _segmentsOf(url);
    if (segments.length > 4 &&
        segments[0] == 'remote.php' &&
        segments[1] == 'dav' &&
        segments[2] == 'files') {
      segments = segments.sublist(4);
    } else if (segments.length > 2 &&
        segments[0] == 'remote.php' &&
        segments[1] == 'webdav') {
      segments = segments.sublist(2);
    }
    return segments.isEmpty ? uri.host : '${uri.host} · ${segments.join('/')}';
  }

  /// The folder holding [url] (normalised), or null for a server's root.
  static String? parentUrl(String url) {
    final segments = _segmentsOf(url);
    if (segments.isEmpty) return null;
    final uri = Uri.parse(url);
    return _build(uri.scheme, _authorityOf(uri), segments.sublist(0, segments.length - 1));
  }

  static bool isMarkerName(String name) => _markerPattern.hasMatch(name);

  /// The marker name for [hex], 16 lowercase hex digits.
  static String markerFor(String hex) {
    final name = '$markerPrefix$hex';
    if (!isMarkerName(name)) throw ArgumentError.value(hex, 'hex');
    return name;
  }

  /// The canonical folder address for what a person typed or pasted, or a
  /// [FormatException]:
  ///
  /// - no scheme means `https://`; `dav://` and `davs://` (file managers)
  ///   mean `http://` and `https://`; any other scheme, and a scheme
  ///   without `//` (`mailto:`), is refused;
  /// - a host is ASCII (an international name is typed in its `xn--`
  ///   form), and a port is 1 to 65535;
  /// - a user name and password in the address are dropped, so a password
  ///   never reaches the vault list; a `?` or `#` before the path is
  ///   refused;
  /// - in the path, `?` and `#` are parts of a folder name (a folder address
  ///   has no query), and a `%` without two hex digits after it is a `%`;
  /// - the path is rebuilt from its decoded segments, without empty ones,
  ///   plus a trailing `/`; an escape that is not UTF-8, and a `.` or `..`
  ///   segment, are refused.
  static String normalizeUrl(String raw) {
    var rest = raw.trim();
    if (rest.isEmpty) throw const FormatException('empty address');

    var scheme = 'https';
    final schemeMatch = RegExp(r'^([a-zA-Z][a-zA-Z0-9+.-]*)://').firstMatch(rest);
    if (schemeMatch != null) {
      scheme = switch (schemeMatch.group(1)!.toLowerCase()) {
        'https' || 'davs' => 'https',
        'http' || 'dav' => 'http',
        final other => throw FormatException('unsupported scheme', other),
      };
      rest = rest.substring(schemeMatch.end);
    } else if (RegExp(r'^[a-zA-Z][a-zA-Z0-9+.-]*:(?![0-9]*(?:/|$))').hasMatch(rest)) {
      // `name:` followed by anything but a port is a scheme without `//`.
      throw FormatException('unsupported scheme', rest);
    }

    final slash = rest.indexOf('/');
    var authority = slash < 0 ? rest : rest.substring(0, slash);
    final path = slash < 0 ? '' : rest.substring(slash);
    // Before the user info goes: a `?` or `#` ahead of an `@` is read by a
    // URI parser as a query or a fragment, which would hide the host this
    // address really names.
    if (authority.contains('?') || authority.contains('#')) {
      throw FormatException('not a server address', authority);
    }
    final at = authority.lastIndexOf('@');
    if (at >= 0) authority = authority.substring(at + 1);

    final Uri server;
    try {
      server = Uri.parse('$scheme://$authority/');
    } on FormatException {
      throw FormatException('not a server address', authority);
    }
    if (server.host.isEmpty) throw const FormatException('no server');
    // Uri percent-encodes a space, a tab or a non-ASCII letter in a host
    // into a name no lookup finds.
    if (server.host.contains('%')) throw FormatException('not a host name', server.host);
    if (server.port < 1 || server.port > 65535) {
      throw FormatException('not a port', '${server.port}');
    }

    final segments = <String>[];
    for (final part in path.split('/')) {
      if (part.isEmpty) continue;
      final decoded = _decodeSegment(part);
      if (decoded == '.' || decoded == '..') {
        throw FormatException('dot segment', part);
      }
      segments.add(decoded);
    }
    return _build(scheme, _authorityOf(server), segments);
  }

  /// [part] with each `%XX` escape read as a byte and every other character
  /// (`?`, `#`, a `%` without two hex digits, a space, Cyrillic) as its own
  /// UTF-8 bytes; the bytes must be UTF-8.
  static String _decodeSegment(String part) {
    final bytes = <int>[];
    var at = 0;
    for (final escape in _escape.allMatches(part)) {
      bytes.addAll(utf8.encode(part.substring(at, escape.start)));
      bytes.add(int.parse(escape.group(1)!, radix: 16));
      at = escape.end;
    }
    bytes.addAll(utf8.encode(part.substring(at)));
    try {
      return utf8.decode(bytes);
    } on FormatException {
      throw FormatException('not UTF-8', part);
    }
  }

  static final _escape = RegExp('%([0-9a-fA-F]{2})');

  static String _authorityOf(Uri uri) {
    final host = uri.host.contains(':') ? '[${uri.host}]' : uri.host;
    return uri.hasPort ? '$host:${uri.port}' : host;
  }

  static String _build(String scheme, String authority, List<String> segments) {
    final path = segments.map(Uri.encodeComponent).join('/');
    return segments.isEmpty ? '$scheme://$authority/' : '$scheme://$authority/$path/';
  }

  static List<String> _segmentsOf(String url) =>
      [for (final s in Uri.parse(url).pathSegments) if (s.isNotEmpty) s];
}
