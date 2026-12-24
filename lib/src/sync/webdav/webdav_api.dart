import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

import '../remote_store.dart';

const _dav = 'DAV:';
const _sabre = 'http://sabredav.org/ns';

/// One `response` of a multistatus answer.
class DavEntry {
  /// The decoded path segments, without empty ones.
  final List<String> segments;
  final bool isCollection;

  /// The tag as the server gave it, quoted, `W/` kept; null when absent.
  final String? etag;

  /// `getcontentlength`, when the server gave it.
  final int? length;

  /// `getlastmodified`, when the server gave a date that parses.
  final DateTime? lastModified;

  const DavEntry({
    required this.segments,
    required this.isCollection,
    this.etag,
    this.length,
    this.lastModified,
  });

  /// The last segment: a file's or folder's own name.
  String get name => segments.isEmpty ? '' : segments.last;

  bool get isWeak => etag?.startsWith('W/') ?? false;
}

/// A folder's PROPFIND `Depth: 1` answer.
class DavListing {
  final DavEntry folder;

  /// The entries directly in [folder], files and folders.
  final List<DavEntry> children;

  /// The answer's `Date` header: the server's clock when it answered, to
  /// hold [DavEntry.lastModified] against. Null when absent or unparsable.
  final DateTime? date;

  const DavListing({required this.folder, required this.children, this.date});
}

class DavGet {
  final List<int> bytes;

  /// The `ETag` header, normalised as [DavEntry.etag].
  final String? etag;

  const DavGet({required this.bytes, this.etag});
}

/// A GET answer longer than its limit: the client stopped reading it.
class DavAnswerTooLarge implements Exception {
  final int limit;

  const DavAnswerTooLarge(this.limit);
}

/// Thrown inside [WebDavApi]'s send when an answer passes its limit.
class _AnswerTooLarge implements Exception {
  const _AnswerTooLarge();
}

/// A thin WebDAV client: PROPFIND, GET, PUT, DELETE and MKCOL with Basic
/// authentication. Never follows a redirect. A failure throws
/// [RemoteUnreachable], [CertificateRejected], [RemoteRedirected] (any 3xx),
/// [RemoteAuthRejected] (401), [WebDavStorageFull] (507),
/// [RemoteRequestFailed] (any other non-2xx answer; the caller maps the
/// statuses that mean something to it) or [RemoteUnexpectedAnswer] (a
/// listing that cannot be read).
class WebDavApi {
  static const _propfindBody =
      '<?xml version="1.0" encoding="utf-8"?>'
      '<d:propfind xmlns:d="DAV:"><d:prop>'
      '<d:resourcetype/><d:getetag/><d:getcontentlength/><d:getlastmodified/>'
      '</d:prop></d:propfind>';

  final http.Client client;
  final String username;
  final String password;
  final Duration timeout;

  /// Set by the pinned client: returns and clears the certificate it just
  /// rejected, so a handshake failure can be reported as an offer to trust.
  final CertificateRejected? Function()? takeRejectedCertificate;

  /// The most bytes any answer but a GET may hold: a listing of tens of
  /// thousands of files fits. A server, or anyone in the middle of an
  /// `http://` connection, can never make the app hold more in memory.
  final int maxAnswerBytes;

  static const defaultMaxAnswerBytes = 16 * 1024 * 1024;

  WebDavApi({
    required this.client,
    required this.username,
    required this.password,
    this.timeout = const Duration(seconds: 30),
    this.takeRejectedCertificate,
    this.maxAnswerBytes = defaultMaxAnswerBytes,
  });

  /// The folder at [folder] and the entries directly in it. Every entry must
  /// be the folder itself or one segment below it, each name once.
  Future<DavListing> list(Uri folder) async {
    final (entries, date) = await _propfind(folder, depth: '1');
    final base = _segmentsOf(folder);
    DavEntry? self;
    final children = <DavEntry>[];
    final names = <String>{};
    for (final entry in entries) {
      if (_sameSegments(entry.segments, base)) {
        if (self != null) throw _unexpected('the folder is listed twice');
        self = entry;
      } else if (entry.segments.length == base.length + 1 &&
          _sameSegments(entry.segments.sublist(0, base.length), base)) {
        if (!names.add(entry.name)) {
          throw _unexpected('${entry.name} is listed twice');
        }
        children.add(entry);
      } else {
        throw _unexpected('${entry.segments.join('/')} is not in the folder');
      }
    }
    if (self == null) throw _unexpected('the folder itself is not listed');
    return DavListing(folder: self, children: children, date: date);
  }

  /// The entry at [uri] alone.
  Future<DavEntry> stat(Uri uri) async {
    final (entries, _) = await _propfind(uri, depth: '0');
    final target = _segmentsOf(uri);
    if (entries.length != 1 || !_sameSegments(entries.single.segments, target)) {
      throw _unexpected('the answer is not about ${target.join('/')}');
    }
    return entries.single;
  }

  /// [file]'s bytes and tag. Throws [DavAnswerTooLarge], having stopped
  /// reading, when the body is longer than [maxBytes] (by default
  /// [maxAnswerBytes]).
  Future<DavGet> get(Uri file, {int? maxBytes}) async {
    final response = await _send('GET', file, maxBytes: maxBytes);
    return DavGet(bytes: response.bodyBytes, etag: _tagOf(response.headers['etag']));
  }

  /// Writes [body] to [file]. [ifNoneMatch] sends `If-None-Match: *` (the
  /// file must not exist); [ifMatch] sends `If-Match` (the file must have
  /// that tag). Returns the answer's `ETag`, when it has one.
  Future<String?> put(
    Uri file,
    List<int> body, {
    String? ifMatch,
    bool ifNoneMatch = false,
  }) async {
    final response = await _send(
      'PUT',
      file,
      headers: {
        'Content-Type': 'application/octet-stream',
        'If-Match': ?ifMatch,
        if (ifNoneMatch) 'If-None-Match': '*',
      },
      body: body,
    );
    return _tagOf(response.headers['etag']);
  }

  Future<void> delete(Uri file, {String? ifMatch}) async {
    await _send('DELETE', file, headers: {'If-Match': ?ifMatch});
  }

  Future<void> mkcol(Uri folder) async {
    await _send('MKCOL', folder);
  }

  /// The answer's entries, and its `Date` header.
  Future<(List<DavEntry>, DateTime?)> _propfind(Uri uri, {required String depth}) async {
    final response = await _send(
      'PROPFIND',
      uri,
      headers: {
        'Depth': depth,
        'Content-Type': 'application/xml; charset=utf-8',
      },
      body: utf8.encode(_propfindBody),
    );
    if (response.statusCode != 207) {
      throw _unexpected('HTTP ${response.statusCode} instead of a multistatus');
    }
    return (_parseMultistatus(uri, response.bodyBytes), _dateOf(response.headers['date']));
  }

  /// An HTTP date (RFC 9110: the IMF-fixdate form or the two obsolete ones),
  /// in UTC; null when absent or unparsable.
  static DateTime? _dateOf(String? value) {
    if (value == null) return null;
    try {
      return HttpDate.parse(value.trim());
    } on HttpException {
      return null;
    } on FormatException {
      return null;
    }
  }

  List<DavEntry> _parseMultistatus(Uri request, List<int> body) {
    final XmlDocument document;
    try {
      document = XmlDocument.parse(utf8.decode(body));
    } on FormatException catch (e) {
      throw _unexpected(e.message);
    } on XmlException catch (e) {
      throw _unexpected(e.message);
    }
    final root = document.rootElement;
    if (root.localName != 'multistatus' || root.namespaceUri != _dav) {
      throw _unexpected('no multistatus');
    }
    return [
      for (final response in root.findElements('response', namespaceUri: _dav))
        _entryOf(request, response),
    ];
  }

  DavEntry _entryOf(Uri request, XmlElement response) {
    final href = response.getElement('href', namespaceUri: _dav)?.innerText.trim();
    if (href == null || href.isEmpty) throw _unexpected('a response has no href');
    // Checked on the raw text: Uri would quietly read `%zz` as `%25zz`.
    if (RegExp('%(?![0-9a-fA-F]{2})').hasMatch(href)) {
      throw _unexpected('bad escape in $href');
    }
    final Uri resolved;
    try {
      resolved = request.resolve(href);
    } on FormatException {
      throw _unexpected('bad href $href');
    }
    // Only the path is kept: no request is ever built from an href, and a
    // proxy that ends TLS writes `http://` hrefs into an `https://` answer.
    final segments = _decodePath(resolved.path, href);

    final propstats = response.findElements('propstat', namespaceUri: _dav).toList();
    if (propstats.isEmpty) throw _unexpected('$href has no properties');
    var collection = false;
    String? etag;
    int? length;
    DateTime? lastModified;
    for (final propstat in propstats) {
      final status = propstat.getElement('status', namespaceUri: _dav)?.innerText ?? '';
      if (!RegExp(r'^\S+\s+200\b').hasMatch(status.trim())) continue;
      final prop = propstat.getElement('prop', namespaceUri: _dav);
      if (prop == null) continue;
      final type = prop.getElement('resourcetype', namespaceUri: _dav);
      if (type != null && type.getElement('collection', namespaceUri: _dav) != null) {
        collection = true;
      }
      etag ??= _tagOf(prop.getElement('getetag', namespaceUri: _dav)?.innerText);
      final size = prop.getElement('getcontentlength', namespaceUri: _dav)?.innerText.trim();
      if (size != null && size.isNotEmpty) length ??= int.tryParse(size);
      lastModified ??= _dateOf(prop.getElement('getlastmodified', namespaceUri: _dav)?.innerText);
    }
    return DavEntry(
      segments: segments,
      isCollection: collection,
      etag: etag,
      length: length,
      lastModified: lastModified,
    );
  }

  /// [path]'s segments, each `%XX` read as a byte and the bytes as UTF-8; a
  /// `%` that starts no escape, or bytes that are not UTF-8, are an
  /// unexpected answer.
  List<String> _decodePath(String path, String href) {
    final segments = <String>[];
    for (final part in path.split('/')) {
      if (part.isEmpty) continue;
      final bytes = <int>[];
      for (var i = 0; i < part.length; i++) {
        final unit = part.codeUnitAt(i);
        if (unit == 0x25) {
          final pair = i + 3 <= part.length ? part.substring(i + 1, i + 3) : '';
          if (!RegExp(r'^[0-9a-fA-F]{2}$').hasMatch(pair)) {
            throw _unexpected('bad escape in $href');
          }
          bytes.add(int.parse(pair, radix: 16));
          i += 2;
        } else if (unit < 0x80) {
          bytes.add(unit);
        } else {
          throw _unexpected('unescaped character in $href');
        }
      }
      try {
        segments.add(utf8.decode(bytes));
      } on FormatException {
        throw _unexpected('$href is not UTF-8');
      }
    }
    return segments;
  }

  /// [raw] trimmed, quoted when the server sent no quotes, `W/` kept.
  static String? _tagOf(String? raw) {
    final value = raw?.trim();
    if (value == null || value.isEmpty) return null;
    final weak = value.startsWith('W/');
    final opaque = weak ? value.substring(2) : value;
    final quoted = opaque.startsWith('"') ? opaque : '"$opaque"';
    return weak ? 'W/$quoted' : quoted;
  }

  List<String> _segmentsOf(Uri uri) => _decodePath(uri.path, uri.toString());

  static bool _sameSegments(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  RemoteUnexpectedAnswer _unexpected(String detail) =>
      RemoteUnexpectedAnswer(provider: RemoteProvider.webdav, detail: detail);

  Future<http.Response> _send(
    String method,
    Uri uri, {
    Map<String, String> headers = const {},
    List<int>? body,
    int? maxBytes,
  }) async {
    final limit = maxBytes ?? maxAnswerBytes;
    final abort = Completer<void>();
    final request = http.AbortableRequest(method, uri, abortTrigger: abort.future)
      ..followRedirects = false
      ..headers['Authorization'] = 'Basic ${base64.encode(utf8.encode('$username:$password'))}'
      // A compressing proxy may rewrite a tag (`"…-gzip"`).
      ..headers['Accept-Encoding'] = 'identity'
      ..headers.addAll(headers);
    if (body != null) request.bodyBytes = body;

    final http.Response response;
    try {
      // One deadline for the whole exchange. At the deadline the request is
      // aborted too, so it stops using the connection; a PUT the server had
      // already read may still be written, which the next pull settles.
      response = await Future(() => _receive(request, limit)).timeout(timeout);
    } on _AnswerTooLarge {
      if (!abort.isCompleted) abort.complete();
      if (method == 'GET') throw DavAnswerTooLarge(limit);
      throw _unexpected('an answer of more than $limit bytes');
    } on TimeoutException {
      if (!abort.isCompleted) abort.complete();
      throw RemoteUnreachable(reason: UnreachableReason.timeout, host: uri.host, seconds: timeout.inSeconds);
    } on HandshakeException catch (e) {
      final rejected = takeRejectedCertificate?.call();
      if (rejected != null) throw rejected;
      throw RemoteUnreachable(reason: UnreachableReason.tls, host: uri.host, detail: e.message);
    } on http.RequestAbortedException {
      throw RemoteUnreachable(reason: UnreachableReason.timeout, host: uri.host, seconds: timeout.inSeconds);
    } on http.ClientException catch (e) {
      throw RemoteUnreachable(reason: UnreachableReason.network, host: uri.host, detail: e.message);
    } on SocketException catch (e) {
      throw RemoteUnreachable(reason: UnreachableReason.network, host: uri.host, detail: e.message);
    } on HttpException catch (e) {
      throw RemoteUnreachable(reason: UnreachableReason.network, host: uri.host, detail: e.message);
    }

    final status = response.statusCode;
    if (status >= 200 && status < 300) return response;
    if (status >= 300 && status < 400) {
      throw RemoteRedirected(
        provider: RemoteProvider.webdav,
        status: status,
        location: _resolveLocation(uri, response.headers['location']),
      );
    }
    if (status == 401) throw const RemoteAuthRejected(provider: RemoteProvider.webdav);
    if (status == 423 || status == 429 || status == 502 || status == 503 || status == 504) {
      throw RemoteUnreachable(reason: UnreachableReason.busy, host: uri.host, status: status);
    }
    if (status == 507) throw const WebDavStorageFull();
    throw RemoteRequestFailed(provider: RemoteProvider.webdav, status: status, detail: _messageOf(response));
  }

  /// Sends [request] and reads its answer, at most [limit] bytes of it: an
  /// answer that declares more is refused before its body is read, and one
  /// that sends more is cut off as soon as it passes the limit.
  Future<http.Response> _receive(http.BaseRequest request, int limit) async {
    final streamed = await client.send(request);
    final declared = streamed.contentLength;
    if (declared != null && declared > limit) throw const _AnswerTooLarge();
    final bytes = BytesBuilder(copy: false);
    await for (final chunk in streamed.stream) {
      bytes.add(chunk);
      if (bytes.length > limit) throw const _AnswerTooLarge();
    }
    return http.Response.bytes(
      bytes.takeBytes(),
      streamed.statusCode,
      request: streamed.request,
      headers: streamed.headers,
      isRedirect: streamed.isRedirect,
      persistentConnection: streamed.persistentConnection,
      reasonPhrase: streamed.reasonPhrase,
    );
  }

  static String? _resolveLocation(Uri request, String? location) {
    if (location == null) return null;
    final target = Uri.tryParse(location);
    return target == null ? location : request.resolveUri(target).toString();
  }

  /// Sabre's `<s:message>` (Nextcloud, ownCloud), when the body has one.
  static String? _messageOf(http.Response response) {
    try {
      final document = XmlDocument.parse(utf8.decode(response.bodyBytes));
      final message = document.findAllElements('message', namespaceUri: _sabre).firstOrNull;
      final text = message?.innerText.trim();
      return text == null || text.isEmpty ? null : text;
    } on FormatException {
      return null;
    } on XmlException {
      return null;
    }
  }
}
