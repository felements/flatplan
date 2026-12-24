import 'dart:convert';

import 'package:crypto/crypto.dart';

/// [value] percent-encoded the way a Signature Version 4 canonical request
/// spells it: every UTF-8 byte except the unreserved `A–Z a–z 0–9 - _ . ~` as
/// `%XX` with uppercase hex. [keepSlash] keeps `/` as it is, for a path.
///
/// The S3 client builds every URL it sends with this encoder, so what goes
/// on the wire and what is signed are the same text: a server that
/// canonicalises the raw query it received (Garage does) agrees with one that
/// decodes and encodes it again.
String sigV4Encode(String value, {bool keepSlash = false}) {
  final out = StringBuffer();
  for (final byte in utf8.encode(value)) {
    final unreserved =
        (byte >= 0x41 && byte <= 0x5A) ||
        (byte >= 0x61 && byte <= 0x7A) ||
        (byte >= 0x30 && byte <= 0x39) ||
        byte == 0x2D ||
        byte == 0x5F ||
        byte == 0x2E ||
        byte == 0x7E ||
        (keepSlash && byte == 0x2F);
    if (unreserved) {
      out.writeCharCode(byte);
    } else {
      out
        ..write('%')
        ..write(byte.toRadixString(16).toUpperCase().padLeft(2, '0'));
    }
  }
  return out.toString();
}

/// The SHA-256 of [body] in lowercase hex: the `x-amz-content-sha256` value
/// and the last line of the canonical request.
String payloadHashOf(List<int> body) => sha256.convert(body).toString();

/// The `Host` header `dart:io` sends for [uri]: the host, an IPv6 literal in
/// brackets, and `:<port>` only for a port that is not the scheme's default.
String canonicalHost(Uri uri) {
  final host = uri.host.contains(':') ? '[${uri.host}]' : uri.host;
  final defaultPort = uri.scheme == 'https' ? 443 : 80;
  return uri.hasPort && uri.port != defaultPort ? '$host:${uri.port}' : host;
}

/// Signs requests with AWS Signature Version 4 (header-based, signed
/// payload), as S3 and its compatible servers check them.
class SigV4Signer {
  /// The headers [sign] signs besides `host` and the `x-amz-*` ones it adds.
  /// Others (`user-agent`, `content-length`, `accept-encoding`) are set or
  /// changed by the HTTP stack, so signing them could break the signature.
  static const signedHeaderNames = {
    'content-type',
    'if-match',
    'if-none-match',
  };

  final String accessKeyId;
  final String secretAccessKey;
  final String region;
  final String service;
  final DateTime Function() now;

  SigV4Signer({
    required this.accessKeyId,
    required this.secretAccessKey,
    required this.region,
    this.service = 's3',
    DateTime Function()? now,
  }) : now = now ?? DateTime.now;

  /// The headers to add to a request of [method] to [uri] with [headers] and
  /// [body]: `x-amz-date`, `x-amz-content-sha256` and `authorization`.
  ///
  /// [uri]'s path and query must be the ones sent, encoded by [sigV4Encode].
  Map<String, String> sign({
    required String method,
    required Uri uri,
    Map<String, String> headers = const {},
    List<int> body = const [],
  }) {
    final time = now().toUtc();
    final payloadHash = payloadHashOf(body);
    final amzDate = _amzDate(time);
    final toSign = <String, String>{
      for (final MapEntry(:key, :value) in headers.entries)
        if (signedHeaderNames.contains(key.toLowerCase()) ||
            key.toLowerCase().startsWith('x-amz-'))
          key: value,
      'host': canonicalHost(uri),
      'x-amz-date': amzDate,
      'x-amz-content-sha256': payloadHash,
    };
    final canonical = canonicalRequest(
      method: method,
      uri: uri,
      headers: toSign,
      payloadHash: payloadHash,
    );
    final signedNames = _signedHeaders(toSign);
    final signature = this.signature(stringToSign(canonical, time), time);
    return {
      'x-amz-date': amzDate,
      'x-amz-content-sha256': payloadHash,
      'authorization':
          'AWS4-HMAC-SHA256 Credential=$accessKeyId/${_scope(time)}, '
          'SignedHeaders=$signedNames, Signature=$signature',
    };
  }

  /// The canonical request of SigV4, signing every one of [headers].
  ///
  /// The path is S3's: each segment encoded once, never normalised. Each
  /// query name and value is decoded and encoded again, then sorted, so the
  /// result does not depend on how [uri] spelled them.
  String canonicalRequest({
    required String method,
    required Uri uri,
    required Map<String, String> headers,
    required String payloadHash,
  }) {
    final path = uri.path.isEmpty
        ? '/'
        : uri.path
              .split('/')
              .map((s) => sigV4Encode(Uri.decodeComponent(s)))
              .join('/');
    final pairs =
        <(String, String)>[
          if (uri.query.isNotEmpty)
            for (final part in uri.query.split('&'))
              if (part.isNotEmpty) _queryPair(part),
        ]..sort((a, b) {
          final byName = a.$1.compareTo(b.$1);
          return byName != 0 ? byName : a.$2.compareTo(b.$2);
        });
    final query = pairs.map((p) => '${p.$1}=${p.$2}').join('&');
    final canonicalHeaders = _canonicalHeaders(headers);
    return [
      method,
      path,
      query,
      for (final MapEntry(:key, :value) in canonicalHeaders.entries)
        '$key:$value',
      '',
      canonicalHeaders.keys.join(';'),
      payloadHash,
    ].join('\n');
  }

  String stringToSign(String canonicalRequest, DateTime time) => [
    'AWS4-HMAC-SHA256',
    _amzDate(time.toUtc()),
    _scope(time.toUtc()),
    sha256.convert(utf8.encode(canonicalRequest)).toString(),
  ].join('\n');

  String signature(String stringToSign, DateTime time) {
    final date = _date(time.toUtc());
    List<int> key = utf8.encode('AWS4$secretAccessKey');
    for (final part in [date, region, service, 'aws4_request']) {
      key = Hmac(sha256, key).convert(utf8.encode(part)).bytes;
    }
    return Hmac(sha256, key).convert(utf8.encode(stringToSign)).toString();
  }

  static (String, String) _queryPair(String part) {
    final equals = part.indexOf('=');
    final name = equals == -1 ? part : part.substring(0, equals);
    final value = equals == -1 ? '' : part.substring(equals + 1);
    return (
      sigV4Encode(Uri.decodeComponent(name)),
      sigV4Encode(Uri.decodeComponent(value)),
    );
  }

  /// Lower-cased names in byte order, values trimmed with inner runs of
  /// spaces collapsed.
  static Map<String, String> _canonicalHeaders(Map<String, String> headers) {
    final entries = [
      for (final MapEntry(:key, :value) in headers.entries)
        MapEntry(key.toLowerCase(), value.trim().replaceAll(RegExp(' +'), ' ')),
    ]..sort((a, b) => a.key.compareTo(b.key));
    return Map.fromEntries(entries);
  }

  static String _signedHeaders(Map<String, String> headers) =>
      _canonicalHeaders(headers).keys.join(';');

  String _scope(DateTime time) =>
      '${_date(time)}/$region/$service/aws4_request';

  static String _date(DateTime t) =>
      '${t.year.toString().padLeft(4, '0')}${_two(t.month)}${_two(t.day)}';

  static String _amzDate(DateTime t) =>
      '${_date(t)}T${_two(t.hour)}${_two(t.minute)}${_two(t.second)}Z';

  static String _two(int n) => n.toString().padLeft(2, '0');
}
