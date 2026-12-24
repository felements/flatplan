import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flatplan/src/sync/s3/sigv4.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// What a server does with `If-Match` and `If-None-Match`.
enum ConditionSupport {
  /// Checks them (AWS, R2, SeaweedFS): a failed one is 412.
  honoured,

  /// Ignores them and writes anyway (Garage v2.6.0, measured 2026-12-24).
  ignored,

  /// Refuses a request that carries one with 501 NotImplemented, as AWS did
  /// before it supported conditional writes.
  refused,
}

/// How [FakeS3] makes ETags.
enum EtagMode {
  /// A new ETag for every write, even of the same content: the strictest
  /// case for the engine.
  unique,

  /// The MD5 of the content, as Garage and SeaweedFS give it: writing the
  /// same content again keeps the ETag.
  md5,
}

/// A scripted S3 server holding one bucket: ListObjectsV2, GET, PUT and
/// DELETE of objects, in path or virtual-hosted style, answering errors the
/// way AWS and SeaweedFS do (Garage's differences are switches).
///
/// Every request's signature is checked by recomputing it with the known
/// secret, so a request the client changed after signing fails as it would
/// on a real server.
class FakeS3 {
  static const endpoint = 'https://s3.test';
  static const region = 'test-region-1';

  String bucket = 'family-budget';
  String accessKeyId = 'AKIDFAKE';
  String secretAccessKey = 'fake-secret';

  /// False once the bucket is deleted: every request gets NoSuchBucket.
  bool bucketExists = true;

  /// Objects by key.
  final Map<String, String> objects = {};

  /// The ETag (without quotes) of each object.
  final Map<String, String> etags = {};

  ConditionSupport conditions = ConditionSupport.honoured;

  EtagMode etagMode = EtagMode.unique;

  /// Whether DELETE honours `If-Match` (R2 does not document it).
  bool deleteConditions = true;

  /// The status a server refusing conditions answers with: 501, or 400 or
  /// 405 as some servers do.
  int refusalStatus = 501;

  /// Answers a DELETE carrying `If-Match` with 501, whatever [conditions]
  /// says for PUT.
  bool refuseDeleteConditions = false;

  /// Objects whose content is bytes rather than text, by key: answered to
  /// GET only.
  final Map<String, List<int>> binary = {};

  /// The most keys one listing page holds, whatever `max-keys` asks.
  int pageSize = 1000;

  /// Key prefixes the key may not list, read, write or delete under, by
  /// operation name (`list`, `read`, `write`, `delete`).
  final Map<String, Set<String>> denied = {};

  /// Answers a wrong secret the way Garage does (403 AccessDenied
  /// "Forbidden: Invalid signature") instead of SignatureDoesNotMatch.
  bool garageErrors = false;

  /// Leaves the ETag header off PUT answers.
  bool omitPutEtag = false;

  /// Quotes ETags in listings as `&quot;` entities rather than `&#34;`.
  bool quotedEntities = false;

  /// When set, answers a request with what it returns instead of the
  /// normal reply; returning null lets the request through.
  http.Response? Function(http.Request request)? override;

  /// Runs before each request is answered; a test uses it to change the
  /// bucket between a store's listing and its write.
  void Function(http.Request request)? beforeAnswer;

  /// Every request, in order.
  final List<http.Request> requests = [];

  int _etagCounter = 0;

  late final MockClient client = MockClient(_handle);

  /// Puts an object directly, as another client would.
  String put(String key, String content) {
    objects[key] = content;
    final etag = switch (etagMode) {
      EtagMode.unique =>
        md5.convert(utf8.encode('$content#${_etagCounter++}')).toString(),
      EtagMode.md5 => md5.convert(utf8.encode(content)).toString(),
    };
    etags[key] = etag;
    return etag;
  }

  Iterable<http.Request> get writes =>
      requests.where((r) => r.method == 'PUT' || r.method == 'DELETE');

  Future<http.Response> _handle(http.Request request) async {
    requests.add(request);
    beforeAnswer?.call(request);
    final scripted = override?.call(request);
    if (scripted != null) return scripted;

    final authProblem = _checkSignature(request);
    if (authProblem != null) return authProblem;

    final (bucketName, key) = _bucketAndKey(request.url);
    if (bucketName != bucket || !bucketExists) {
      return _error(404, 'NoSuchBucket', 'The specified bucket does not exist');
    }

    switch (request.method) {
      case 'GET' when key.isEmpty:
        return _list(request);
      case 'GET':
        if (_isDenied('read', key)) return _denied();
        final bytes = binary[key];
        if (bytes != null) {
          return http.Response.bytes(bytes, 200, headers: {'etag': '"bin"'});
        }
        final content = objects[key];
        if (content == null) {
          return _error(404, 'NoSuchKey', 'The specified key does not exist.');
        }
        return http.Response.bytes(
          utf8.encode(content),
          200,
          headers: {'etag': '"${etags[key]}"'},
        );
      case 'PUT':
        if (_isDenied('write', key)) return _denied();
        final refusal = _conditionRefusal(request);
        if (refusal != null) return refusal;
        final failed = _preconditionFailure(request, key, isDelete: false);
        if (failed != null) return failed;
        final etag = put(key, utf8.decode(request.bodyBytes));
        return http.Response(
          '',
          200,
          headers: omitPutEtag ? {} : {'etag': '"$etag"'},
        );
      case 'DELETE':
        if (_isDenied('delete', key)) return _denied();
        if (refuseDeleteConditions && request.headers.containsKey('if-match')) {
          return _error(
            501,
            'NotImplemented',
            'A header you provided implies functionality that is not implemented',
          );
        }
        final refusal = _conditionRefusal(request);
        if (refusal != null) return refusal;
        if (deleteConditions) {
          final failed = _preconditionFailure(request, key, isDelete: true);
          if (failed != null) return failed;
        }
        objects.remove(key);
        etags.remove(key);
        return http.Response('', 204);
    }
    return _error(
      405,
      'MethodNotAllowed',
      'The specified method is not allowed against this resource.',
    );
  }

  http.Response? _conditionRefusal(http.Request request) {
    final conditional =
        request.headers.containsKey('if-match') ||
        request.headers.containsKey('if-none-match');
    if (conditional && conditions == ConditionSupport.refused) {
      return refusalStatus == 501
          ? _error(
              501,
              'NotImplemented',
              'A header you provided implies functionality that is not implemented',
            )
          : _error(refusalStatus, 'InvalidArgument', 'Unsupported header.');
    }
    return null;
  }

  http.Response? _preconditionFailure(
    http.Request request,
    String key, {
    required bool isDelete,
  }) {
    if (conditions != ConditionSupport.honoured) return null;
    final ifMatch = request.headers['if-match'];
    final ifNoneMatch = request.headers['if-none-match'];
    final current = etags[key];
    if (ifMatch != null) {
      if (current == null) {
        return isDelete
            ? _preconditionFailed()
            : _error(404, 'NoSuchKey', 'The specified key does not exist.');
      }
      if (ifMatch != '*' && ifMatch != '"$current"') {
        return _preconditionFailed();
      }
    }
    if (ifNoneMatch == '*' && current != null) return _preconditionFailed();
    return null;
  }

  http.Response _preconditionFailed() => _error(
    412,
    'PreconditionFailed',
    'At least one of the pre-conditions you specified did not hold',
  );

  bool _isDenied(String operation, String key) =>
      (denied[operation] ?? const {}).any((prefix) => key.startsWith(prefix));

  http.Response _denied() => _error(403, 'AccessDenied', 'Access Denied.');

  http.Response _list(http.Request request) {
    final query = request.url.queryParameters;
    if (query['list-type'] != '2') {
      return _error(400, 'InvalidArgument', 'Only ListObjectsV2 is scripted.');
    }
    final prefix = query['prefix'] ?? '';
    if (_isDenied('list', prefix)) return _denied();
    final delimiter = query['delimiter'];
    final maxKeys = int.tryParse(query['max-keys'] ?? '') ?? 1000;
    final limit = maxKeys < pageSize ? maxKeys : pageSize;
    final start = query['continuation-token'] == null
        ? null
        : utf8.decode(base64.decode(query['continuation-token']!));

    final entries = <(String, bool)>[]; // (key or common prefix, isPrefix)
    final seenPrefixes = <String>{};
    for (final key in objects.keys.toList()..sort()) {
      if (!key.startsWith(prefix)) continue;
      final rest = key.substring(prefix.length);
      final cut = delimiter == null ? -1 : rest.indexOf(delimiter);
      if (cut != -1) {
        final common = '$prefix${rest.substring(0, cut + 1)}';
        if (seenPrefixes.add(common)) entries.add((common, true));
      } else {
        entries.add((key, false));
      }
    }
    final from = start == null
        ? 0
        : entries.indexWhere((e) => e.$1.compareTo(start) > 0);
    final page = from == -1
        ? <(String, bool)>[]
        : entries.skip(from).take(limit).toList();
    final truncated = from != -1 && from + page.length < entries.length;

    final quote = quotedEntities ? '&quot;' : '&#34;';
    final xml = StringBuffer(
      '<?xml version="1.0" encoding="UTF-8"?>'
      '<ListBucketResult xmlns="http://s3.amazonaws.com/doc/2006-03-01/">'
      '<Name>$bucket</Name><Prefix>${_escape(prefix)}</Prefix><MaxKeys>$maxKeys</MaxKeys>'
      '<IsTruncated>$truncated</IsTruncated>',
    );
    if (truncated) {
      xml.write(
        '<NextContinuationToken>${base64.encode(utf8.encode(page.last.$1))}</NextContinuationToken>',
      );
    }
    for (final (name, isPrefix) in page) {
      if (isPrefix) {
        xml.write(
          '<CommonPrefixes><Prefix>${_escape(name)}</Prefix></CommonPrefixes>',
        );
      } else {
        xml.write(
          '<Contents><Key>${_escape(name)}</Key><ETag>$quote${etags[name]}$quote</ETag>'
          '<Size>${utf8.encode(objects[name]!).length}</Size><StorageClass>STANDARD</StorageClass></Contents>',
        );
      }
    }
    xml.write('</ListBucketResult>');
    return http.Response.bytes(
      utf8.encode(xml.toString()),
      200,
      headers: {'content-type': 'application/xml'},
    );
  }

  /// The bucket and key a request addresses, in either style.
  (String, String) _bucketAndKey(Uri url) {
    final host = Uri.parse(endpoint).host;
    final segments = url.path
        .split('/')
        .skip(1)
        .map(Uri.decodeComponent)
        .toList();
    if (url.host != host && url.host.endsWith('.$host')) {
      return (
        url.host.substring(0, url.host.length - host.length - 1),
        segments.join('/'),
      );
    }
    if (segments.isEmpty || segments.first.isEmpty) return ('', '');
    return (segments.first, segments.skip(1).join('/'));
  }

  http.Response? _checkSignature(http.Request request) {
    final authorization = request.headers['authorization'];
    if (authorization == null) {
      return _error(403, 'AccessDenied', 'Anonymous access is not allowed.');
    }
    final match = RegExp(
      r'^AWS4-HMAC-SHA256 Credential=([^/]+)/(\d{8})/([^/]+)/s3/aws4_request, SignedHeaders=([^,]+), Signature=([0-9a-f]{64})$',
    ).firstMatch(authorization);
    if (match == null) {
      return _error(
        400,
        'AuthorizationHeaderMalformed',
        'The authorization header is malformed.',
      );
    }
    if (match.group(1) != accessKeyId) {
      return garageErrors
          ? _error(
              403,
              'AccessDenied',
              'Forbidden: No such key: ${match.group(1)}',
            )
          : _error(
              403,
              'InvalidAccessKeyId',
              'The access key ID you provided does not exist in our records.',
            );
    }
    if (match.group(3) != region) {
      return _error(
        400,
        'AuthorizationHeaderMalformed',
        "The authorization header is malformed; the region '${match.group(3)}' is wrong; expecting '$region'",
        extra: '<Region>$region</Region>',
      );
    }
    final amzDate = request.headers['x-amz-date']!;
    final time = DateTime.utc(
      int.parse(amzDate.substring(0, 4)),
      int.parse(amzDate.substring(4, 6)),
      int.parse(amzDate.substring(6, 8)),
      int.parse(amzDate.substring(9, 11)),
      int.parse(amzDate.substring(11, 13)),
      int.parse(amzDate.substring(13, 15)),
    );
    final signer = SigV4Signer(
      accessKeyId: accessKeyId,
      secretAccessKey: secretAccessKey,
      region: region,
    );
    final names = match.group(4)!.split(';');
    final signedHeaders = {
      for (final name in names)
        name: name == 'host'
            ? canonicalHost(request.url)
            : request.headers[name] ?? '',
    };
    final payloadHash = payloadHashOf(request.bodyBytes);
    if (request.headers['x-amz-content-sha256'] != payloadHash) {
      return _error(
        400,
        'XAmzContentSHA256Mismatch',
        'The provided x-amz-content-sha256 header does not match.',
      );
    }
    final canonical = signer.canonicalRequest(
      method: request.method,
      uri: request.url,
      headers: signedHeaders,
      payloadHash: payloadHash,
    );
    final expected = signer.signature(
      signer.stringToSign(canonical, time),
      time,
    );
    if (expected != match.group(5)) {
      return garageErrors
          ? _error(403, 'AccessDenied', 'Forbidden: Invalid signature')
          : _error(
              403,
              'SignatureDoesNotMatch',
              'The request signature we calculated does not match the signature you provided.',
            );
    }
    return null;
  }

  static String _escape(String text) => text
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;');

  static http.Response _error(
    int status,
    String code,
    String message, {
    String extra = '',
  }) => http.Response.bytes(
    utf8.encode(
      '<?xml version="1.0" encoding="UTF-8"?>'
      '<Error><Code>$code</Code><Message>${_escape(message)}</Message>$extra<RequestId>FAKE</RequestId></Error>',
    ),
    status,
    headers: {'content-type': 'application/xml'},
  );
}
