import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

import '../http/bounded_exchange.dart';
import '../remote_store.dart';
import 's3_settings.dart';
import 'sigv4.dart';

/// The largest object the store syncs. Period files are a few kilobytes.
const s3MaxObjectBytes = 4 * 1024 * 1024;

/// The most that is read of a folder's `.flatplan-vault`, which holds 33
/// bytes.
const s3MaxMarkerBytes = 64 * 1024;

/// An object of a listing: its full key, its ETag without quotes, and its
/// size in bytes.
class S3Object {
  final String key;
  final String etag;
  final int size;

  const S3Object({required this.key, required this.etag, required this.size});
}

/// The objects and subfolders directly under a prefix, in key order.
class S3Listing {
  final List<S3Object> objects;
  final List<String> commonPrefixes;

  const S3Listing({required this.objects, required this.commonPrefixes});
}

/// One page of ListObjectsV2.
class S3ListPage {
  final List<S3Object> objects;
  final List<String> commonPrefixes;
  final bool isTruncated;
  final String? nextToken;

  /// What the answer held, for the listing's own limit.
  final int bytes;

  const S3ListPage({
    required this.objects,
    required this.commonPrefixes,
    required this.isTruncated,
    required this.nextToken,
    required this.bytes,
  });
}

/// An object's bytes, and its ETag when the answer carried one.
class S3File {
  final List<int> bytes;
  final String? etag;

  const S3File({required this.bytes, required this.etag});
}

/// A write's condition did not hold: 412, 409 (a concurrent conditional
/// write), or 404 `NoSuchKey` under `If-Match` (the object is gone).
class S3PreconditionFailed implements Exception {
  final String key;

  const S3PreconditionFailed(this.key);

  @override
  String toString() => 'S3PreconditionFailed($key)';
}

/// The object does not exist (404 `NoSuchKey` to a GET or DELETE of an
/// object without a condition): deleted since it was listed. A listing or
/// a PUT answered `NoSuchKey` is a [RemoteRequestFailed]: the request
/// reached something else than the bucket.
class S3NoSuchKey implements Exception {
  final String key;

  const S3NoSuchKey(this.key);

  @override
  String toString() => 'S3NoSuchKey($key)';
}

/// The server answered 501 to a request carrying `If-Match` or
/// `If-None-Match`: it does not implement that conditional request.
class S3ConditionsNotImplemented implements Exception {
  /// The status, for the probe, which reads 400 and 405 the same way.
  final int status;

  const S3ConditionsNotImplemented(this.status);

  @override
  String toString() => 'S3ConditionsNotImplemented($status)';
}

/// A thin S3 client for one bucket: ListObjectsV2, GET, PUT and DELETE of
/// objects, signed with Signature Version 4.
///
/// Every failure is a [SyncProblem], apart from three exceptions the store
/// and the probe read ([S3PreconditionFailed], [S3ConditionsNotImplemented],
/// [S3NoSuchKey]).
class S3Api {
  /// The most listing pages [listFolder] follows: a million keys.
  static const maxListPages = 1000;

  /// The most an answer may hold that is not an object. S3 lists 1000 keys a
  /// page of up to 1024 bytes each: 6.7 MB with every byte escaped as
  /// `&quot;`. Old MinIO releases send up to 50,000 keys a page, about
  /// 18 MiB.
  static const defaultMaxAnswerBytes = 32 * 1024 * 1024;

  /// The most the pages of one listing may hold together: some 700,000 keys.
  static const defaultMaxListingBytes = 256 * 1024 * 1024;

  final http.Client client;
  final S3Settings settings;
  final SigV4Signer signer;
  final Duration timeout;

  /// The certificate the pinned client turned down in the last handshake,
  /// if any, for the form to offer.
  final CertificateRejected? Function()? takeRejectedCertificate;

  /// Statuses that a conditional request answers when the server refuses
  /// the condition rather than check it. Only 501 means that for certain;
  /// the probe also reads 400 and 405 that way ([readsRefusal]).
  final bool readsRefusal;

  /// The most keys a listing page asks for (`max-keys`); null leaves it to
  /// the server, which answers up to 1000. Tests set it to list over many
  /// pages.
  final int? listPageSize;

  final int maxAnswerBytes;
  final int maxListingBytes;

  S3Api({
    required this.client,
    required this.settings,
    required String secretAccessKey,
    this.takeRejectedCertificate,
    this.timeout = const Duration(seconds: 30),
    this.readsRefusal = false,
    this.listPageSize,
    this.maxAnswerBytes = defaultMaxAnswerBytes,
    this.maxListingBytes = defaultMaxListingBytes,
    DateTime Function()? now,
  }) : signer = SigV4Signer(
         accessKeyId: settings.accessKeyId,
         secretAccessKey: secretAccessKey,
         region: settings.region,
         now: now,
       );

  /// The same client, reading 400 and 405 to a conditional request as a
  /// refused condition, as the connect probe does.
  S3Api forProbe() => S3Api._from(this, readsRefusal: true);

  S3Api._from(S3Api other, {required this.readsRefusal})
    : client = other.client,
      settings = other.settings,
      signer = other.signer,
      timeout = other.timeout,
      listPageSize = other.listPageSize,
      maxAnswerBytes = other.maxAnswerBytes,
      maxListingBytes = other.maxListingBytes,
      takeRejectedCertificate = other.takeRejectedCertificate;

  /// Every object and subfolder directly under [prefix] (`''` or ending in
  /// `/`), following every page. Throws [S3PartialListing] rather than
  /// return a listing that could be missing keys.
  Future<S3Listing> listFolder(String prefix) async {
    final objects = <S3Object>[];
    final prefixes = <String>[];
    final seenTokens = <String>{};
    String? token;
    var bytes = 0;
    for (var page = 0; page < maxListPages; page++) {
      final result = await listPage(prefix, token: token);
      bytes += result.bytes;
      if (bytes > maxListingBytes) break;
      objects.addAll(result.objects);
      prefixes.addAll(result.commonPrefixes);
      if (!result.isTruncated) {
        return S3Listing(objects: objects, commonPrefixes: prefixes);
      }
      final next = result.nextToken;
      if (next == null || next.isEmpty || !seenTokens.add(next)) break;
      token = next;
    }
    throw S3PartialListing(bucket: settings.bucket, folder: _folderOf(prefix));
  }

  /// One page of the listing of [prefix], accepted only when it is
  /// unmistakably this bucket's ListObjectsV2 answer for that prefix: a
  /// bucket listing, a portal page or a proxy's answer would otherwise read
  /// as an empty folder.
  Future<S3ListPage> listPage(String prefix, {String? token}) async {
    final response = await _send(
      'GET',
      _uri(
        null,
        query: {
          'continuation-token': ?token,
          'delimiter': '/',
          'list-type': '2',
          'max-keys': ?listPageSize?.toString(),
          'prefix': prefix,
        },
      ),
      operation: S3Operation.list,
      key: prefix,
    );
    final root = _parse(response, 'ListBucketResult');

    final name = _text(root, 'Name');
    if (name != null && name != settings.bucket) {
      throw S3UnexpectedAnswer(fault: S3AnswerFault.otherBucket, value: name);
    }
    // An empty prefix may come back as no element at all; any other must
    // be echoed as sent.
    final echoed = _text(root, 'Prefix') ?? (prefix.isEmpty ? '' : null);
    if (echoed != prefix) {
      throw S3UnexpectedAnswer(
        fault: S3AnswerFault.otherPrefix,
        value: echoed ?? '',
      );
    }
    final truncated = _text(root, 'IsTruncated')?.trim().toLowerCase();
    if (truncated != 'true' && truncated != 'false') {
      throw const S3UnexpectedAnswer(fault: S3AnswerFault.noTruncationFlag);
    }

    final objects = <S3Object>[];
    for (final contents in _children(root, 'Contents')) {
      final key = _text(contents, 'Key');
      final etag = _text(contents, 'ETag');
      final size = int.tryParse(_text(contents, 'Size')?.trim() ?? '');
      if (key == null ||
          etag == null ||
          unquoteEtag(etag).isEmpty ||
          size == null ||
          size < 0) {
        throw const S3UnexpectedAnswer(fault: S3AnswerFault.entryIncomplete);
      }
      _checkUnder(prefix, key);
      objects.add(S3Object(key: key, etag: unquoteEtag(etag), size: size));
    }
    final prefixes = <String>[];
    for (final common in _children(root, 'CommonPrefixes')) {
      final value = _text(common, 'Prefix');
      if (value == null) {
        throw const S3UnexpectedAnswer(
          fault: S3AnswerFault.subfolderIncomplete,
        );
      }
      _checkUnder(prefix, value);
      prefixes.add(value);
    }
    return S3ListPage(
      objects: objects,
      commonPrefixes: prefixes,
      isTruncated: truncated == 'true',
      nextToken: _text(root, 'NextContinuationToken'),
      bytes: response.bodyBytes.length,
    );
  }

  /// Reads the object at [key]; throws [S3ObjectTooLarge] when it holds more
  /// than [maxBytes].
  Future<S3File> getObject(
    String key, {
    int maxBytes = s3MaxObjectBytes,
  }) async {
    final response = await _send(
      'GET',
      _uri(key),
      operation: S3Operation.read,
      key: key,
      maxBytes: maxBytes,
    );
    final etag = response.headers['etag'];
    return S3File(
      bytes: response.bodyBytes,
      etag: etag == null || unquoteEtag(etag).isEmpty
          ? null
          : unquoteEtag(etag),
    );
  }

  /// Writes [content] to [key]; [ifMatch] is an ETag without quotes,
  /// [ifNoneMatch] is `*`. Returns the new ETag, or null when the answer
  /// carries none.
  Future<String?> putObject(
    String key,
    String content, {
    String? ifMatch,
    String? ifNoneMatch,
  }) async {
    final response = await _send(
      'PUT',
      _uri(key),
      operation: S3Operation.write,
      key: key,
      headers: {
        'Content-Type': contentTypeOf(key),
        if (ifMatch != null) 'If-Match': '"$ifMatch"',
        'If-None-Match': ?ifNoneMatch,
      },
      body: utf8.encode(content),
    );
    final etag = response.headers['etag'];
    return etag == null || unquoteEtag(etag).isEmpty ? null : unquoteEtag(etag);
  }

  /// Deletes [key]; [ifMatch] is an ETag without quotes.
  Future<void> deleteObject(String key, {String? ifMatch}) async {
    await _send(
      'DELETE',
      _uri(key),
      operation: S3Operation.delete,
      key: key,
      headers: {if (ifMatch != null) 'If-Match': '"$ifMatch"'},
    );
  }

  /// [etag] without surrounding whitespace, a weak `W/` mark and double
  /// quotes. A proxy that compresses answers may weaken an ETag; it is the
  /// same version.
  static String unquoteEtag(String etag) {
    var value = etag.trim();
    if (value.startsWith('W/')) value = value.substring(2);
    return value.length >= 2 && value.startsWith('"') && value.endsWith('"')
        ? value.substring(1, value.length - 1)
        : value;
  }

  /// So that a bucket browser shows the files as text.
  static String contentTypeOf(String key) {
    if (key.endsWith('.yaml')) return 'application/yaml; charset=utf-8';
    if (key.endsWith('.md')) return 'text/markdown; charset=utf-8';
    return 'text/plain; charset=utf-8';
  }

  /// The request URL for [key] (null for the bucket itself), with the path
  /// and query encoded exactly as they are signed.
  Uri _uri(String? key, {Map<String, String> query = const {}}) {
    final endpoint = settings.endpointUri;
    final encodedKey = key == null ? null : sigV4Encode(key, keepSlash: true);
    final String host;
    final String path;
    if (settings.addressing == S3Addressing.virtualHost) {
      host = '${settings.bucket}.${endpoint.host}';
      path = '/${encodedKey ?? ''}';
    } else {
      host = endpoint.host.contains(':') ? '[${endpoint.host}]' : endpoint.host;
      final bucket = sigV4Encode(settings.bucket);
      path = encodedKey == null ? '/$bucket' : '/$bucket/$encodedKey';
    }
    final names = query.keys.toList()..sort();
    final queryText = names
        .map((n) => '${sigV4Encode(n)}=${sigV4Encode(query[n]!)}')
        .join('&');
    final authority = endpoint.hasPort ? '$host:${endpoint.port}' : host;
    return Uri.parse(
      '${endpoint.scheme}://$authority$path${queryText.isEmpty ? '' : '?$queryText'}',
    );
  }

  Future<http.Response> _send(
    String method,
    Uri uri, {
    required S3Operation operation,
    required String key,
    Map<String, String> headers = const {},
    List<int> body = const [],
    int? maxBytes,
  }) async {
    final abort = Completer<void>();
    final request =
        http.AbortableRequest(method, uri, abortTrigger: abort.future)
          ..followRedirects = false
          ..headers.addAll(headers)
          ..bodyBytes = body;
    // `bodyBytes` set an octet-stream content type when none was given.
    if (!headers.containsKey('Content-Type')) {
      request.headers.remove('content-type');
    }
    request.headers.addAll(
      signer.sign(method: method, uri: uri, headers: headers, body: body),
    );

    final http.Response response;
    try {
      response = await boundedExchange(
        client,
        request,
        timeout: timeout,
        maxBytes: maxBytes ?? maxAnswerBytes,
        abort: abort,
        takeRejectedCertificate: takeRejectedCertificate,
      );
    } on AnswerTooLarge catch (e) {
      if (operation == S3Operation.read && e.isSuccess) {
        throw S3ObjectTooLarge(
          bucket: settings.bucket,
          key: key,
          size: e.size,
        );
      }
      throw unexpectedlyLarge(RemoteProvider.s3, e.limit);
    }

    final status = response.statusCode;
    if (status >= 200 && status < 300) return response;
    final error = _ErrorBody.of(response);
    final conditional =
        headers.containsKey('If-Match') || headers.containsKey('If-None-Match');

    if (conditional) {
      if (status == 412 || status == 409) throw S3PreconditionFailed(key);
      if (status == 404 &&
          error.code == 'NoSuchKey' &&
          headers.containsKey('If-Match')) {
        throw S3PreconditionFailed(key);
      }
      if (status == 501 || (readsRefusal && (status == 400 || status == 405))) {
        throw S3ConditionsNotImplemented(status);
      }
    }
    if (status == 404 &&
        error.code == 'NoSuchKey' &&
        (operation == S3Operation.read || operation == S3Operation.delete)) {
      throw S3NoSuchKey(key);
    }
    if (status >= 300 && status < 400) {
      final region = response.headers['x-amz-bucket-region'] ?? error.region;
      if (region != null && region.isNotEmpty) {
        throw S3WrongRegion(bucket: settings.bucket, region: region);
      }
      throw RemoteRedirected(
        provider: RemoteProvider.s3,
        status: status,
        location: _resolveLocation(uri, response.headers['location']),
      );
    }
    if (status == 400 &&
        error.code == 'AuthorizationHeaderMalformed' &&
        error.region != null) {
      throw S3WrongRegion(bucket: settings.bucket, region: error.region);
    }
    // The specific codes first: a server may send any of them with 401.
    if (error.code == 'SignatureDoesNotMatch' || error.garageBadSignature) {
      throw S3KeyRejected(
        reason: S3KeyRejection.signatureMismatch,
        accessKeyId: settings.accessKeyId,
      );
    }
    if (error.code == 'RequestTimeTooSkewed') {
      throw S3ClockSkewed(host: uri.host);
    }
    final s3Error = error.code != null;
    if ((status == 401 && s3Error) ||
        error.code == 'InvalidAccessKeyId' ||
        error.garageUnknownKey) {
      throw S3KeyRejected(
        reason: S3KeyRejection.unknownKey,
        accessKeyId: settings.accessKeyId,
      );
    }
    if (status == 403) {
      throw S3AccessDenied(
        operation: operation,
        bucket: settings.bucket,
        key: key,
        detail: error.message,
      );
    }
    if (status == 404 && error.code == 'NoSuchBucket') {
      throw S3BucketMissing(bucket: settings.bucket);
    }
    if (status == 429 ||
        status == 500 ||
        status == 502 ||
        status == 503 ||
        status == 504) {
      throw RemoteUnreachable(
        reason: UnreachableReason.busy,
        host: uri.host,
        status: status,
      );
    }
    throw RemoteRequestFailed(
      provider: RemoteProvider.s3,
      status: status,
      detail: error.detail,
    );
  }

  void _checkUnder(String prefix, String key) {
    if (!key.startsWith(prefix)) {
      throw S3UnexpectedAnswer(
        fault: S3AnswerFault.keyOutsideFolder,
        value: key,
      );
    }
  }

  static RemoteUnexpectedAnswer _unexpected(String detail) =>
      RemoteUnexpectedAnswer(provider: RemoteProvider.s3, detail: detail);

  static String _folderOf(String prefix) =>
      prefix.endsWith('/') ? prefix.substring(0, prefix.length - 1) : prefix;

  static String? _resolveLocation(Uri request, String? location) {
    if (location == null) return null;
    final target = Uri.tryParse(location);
    return target == null ? location : request.resolveUri(target).toString();
  }

  static XmlElement _parse(http.Response response, String rootName) {
    final XmlElement root;
    try {
      root = XmlDocument.parse(utf8.decode(response.bodyBytes)).rootElement;
    } on XmlException catch (e) {
      throw _unexpected(e.message);
    } on FormatException catch (e) {
      throw _unexpected(e.message);
    } on StateError catch (e) {
      throw _unexpected(e.message);
    }
    if (root.localName != rootName) {
      throw S3UnexpectedAnswer(
        fault: S3AnswerFault.notAListing,
        value: root.localName,
      );
    }
    return root;
  }
}

/// An S3 error body (`<Error><Code>…</Code><Message>…</Message></Error>`);
/// every field null when the body is empty or not one.
class _ErrorBody {
  final String? code;
  final String? message;
  final String? region;

  const _ErrorBody({this.code, this.message, this.region});

  factory _ErrorBody.of(http.Response response) {
    try {
      final root = XmlDocument.parse(
        utf8.decode(response.bodyBytes),
      ).rootElement;
      if (root.localName != 'Error') return const _ErrorBody();
      return _ErrorBody(
        code: _text(root, 'Code'),
        message: _text(root, 'Message'),
        region: _text(root, 'Region'),
      );
    } on Object {
      return const _ErrorBody();
    }
  }

  /// Garage answers a wrong secret 403 AccessDenied "Forbidden: Invalid
  /// signature" (v2.6.0, measured).
  bool get garageBadSignature =>
      code == 'AccessDenied' &&
      (message ?? '').toLowerCase().contains('invalid signature');

  /// Garage answers an unknown key 403 AccessDenied "Forbidden: No such
  /// key: GK…" (v2.6.0, measured).
  bool get garageUnknownKey =>
      code == 'AccessDenied' &&
      (message ?? '').toLowerCase().contains('no such key');

  String? get detail {
    if (code == null && message == null) return null;
    if (code == null) return message;
    if (message == null || message!.isEmpty) return code;
    return '$code: $message';
  }
}

Iterable<XmlElement> _children(XmlElement parent, String name) =>
    parent.findElements(name, namespaceUri: '*');

String? _text(XmlElement parent, String name) =>
    _children(parent, name).firstOrNull?.innerText;
