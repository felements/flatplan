import 'dart:convert';
import 'dart:io' show HttpDate;

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:xml/xml.dart';

/// How the fake answers where the two servers differ.
enum WebDavFlavor {
  /// `httpd` with `mod_dav_fs`: no ETag on PUT, weak tags right after a
  /// change (set [FakeWebDav.weakAnswers]), 409 for a PUT into a missing
  /// folder, 401 for a write by a read-only account.
  apache,

  /// Nextcloud: a strong ETag on PUT, 404 for a PUT into a missing folder,
  /// 403 for a write by a read-only account.
  nextcloud,
}

class _File {
  List<int> bytes;
  String etag;

  /// How many more answers report [etag] as weak.
  int weakLeft;

  /// [FakeWebDav.clock] at the last write; null without a clock.
  DateTime? modified;

  _File(this.bytes, this.etag, this.weakLeft, this.modified);
}

/// An in-memory WebDAV server for one vault folder and its parent, answering
/// as the servers in the design's appendix did. Files directly in the folder
/// only; [subfolders] are listed but hold nothing.
class FakeWebDav {
  static const host = 'nas.local';

  final WebDavFlavor flavor;

  /// The vault folder's decoded path segments.
  final List<String> folder;

  bool folderExists = true;

  /// Whether the folder holding [folder] exists, for MKCOL.
  bool parentExists = true;

  /// Folders listed in the vault folder.
  final Set<String> subfolders = {};

  /// Writes are refused (401 on Apache, 403 on Nextcloud).
  bool readOnly = false;

  /// Names starting with `.` are stored but never listed.
  bool hideDotFiles = false;

  /// Names whose listing entry has no `getetag`.
  final Set<String> noEtagFor = {};

  /// Answers PROPFIND with the folder alone, its `getetag` in a 404 propstat:
  /// what Nextcloud says for another user's root.
  bool foreignRoot = false;

  /// After each change, this many answers (listing entries and GET headers)
  /// report the file's tag as weak; meanwhile `If-Match` is refused (412), as
  /// Apache does in the second after a change.
  int weakAnswers = 0;

  /// The server's clock. When set, listings carry each file's
  /// `getlastmodified` and a `Date` header, both in whole seconds as HTTP
  /// dates are; without it they carry neither.
  DateTime Function()? clock;

  /// With a [clock]: a write within the same second as the file's last one
  /// keeps its tag, as Nextcloud does (it reuses the cached ETag while the
  /// file's mtime, in whole seconds, is unchanged).
  bool keepsTagWithinSecond = false;

  /// Listings leave out `getcontentlength`, as a server may.
  bool omitsLength = false;

  /// A clock that starts at [start] and runs [speed] times faster than real
  /// time, so a test can wait out the server's seconds in milliseconds.
  static DateTime Function() fastClock({required DateTime start, int speed = 20}) {
    final watch = Stopwatch()..start();
    return () => start.add(watch.elapsed * speed);
  }

  /// Called before each request is handled: a test changes the server here
  /// to stand for another device writing at that moment.
  void Function(http.Request request)? beforeAnswer;

  /// When it returns an answer, that answer is sent instead.
  http.Response? Function(http.Request request)? answerOverride;

  final List<http.Request> requests = [];

  final Map<String, _File> _files = {};
  int _tagSeq = 0;

  FakeWebDav({
    this.flavor = WebDavFlavor.nextcloud,
    this.folder = const ['dav', 'Мой бюджет'],
  });

  String get url =>
      'https://$host/${[for (final s in folder) Uri.encodeComponent(s)].join('/')}/';

  Uri get folderUri => Uri.parse(url);

  /// The address of [name] in the vault folder.
  String fileUrl(String name) => '$url${Uri.encodeComponent(name)}';

  http.Client get client => MockClient(_handle);

  Iterable<String> get names => _files.keys;

  String? content(String name) {
    final file = _files[name];
    return file == null ? null : utf8.decode(file.bytes);
  }

  /// The current tag of [name], strong form.
  String? etagOf(String name) => _files[name]?.etag;

  /// Whether answers still report [name]'s tag as weak.
  bool isWeak(String name) => (_files[name]?.weakLeft ?? 0) > 0;

  /// Stands for another device or a person writing [name].
  void write(String name, String content) => writeBytes(name, utf8.encode(content));

  void writeBytes(String name, List<int> bytes) {
    final file = _files[name];
    final now = clock?.call();
    final last = file?.modified;
    final keepsTag = keepsTagWithinSecond && last != null && now != null && _second(last) == _second(now);
    final etag = keepsTag ? file!.etag : '"e${++_tagSeq}"';
    if (file == null) {
      _files[name] = _File(bytes, etag, weakAnswers, now);
    } else {
      file
        ..bytes = bytes
        ..etag = etag
        ..weakLeft = weakAnswers
        ..modified = now;
    }
  }

  static int _second(DateTime time) => time.millisecondsSinceEpoch ~/ 1000;

  void remove(String name) => _files.remove(name);

  /// Requests of [method], in order.
  List<http.Request> sent(String method) => [for (final r in requests) if (r.method == method) r];

  Future<http.Response> _handle(http.Request request) async {
    requests.add(request);
    beforeAnswer?.call(request);
    final override = answerOverride?.call(request);
    if (override != null) return override;

    final segments = [for (final s in request.url.pathSegments) if (s.isNotEmpty) s];
    final atFolder = _same(segments, folder);
    final inFolder = segments.length == folder.length + 1 && _same(segments.sublist(0, folder.length), folder);
    final name = inFolder ? segments.last : null;

    switch (request.method) {
      case 'PROPFIND':
        return _propfind(request, atFolder: atFolder, name: name);
      case 'GET':
        final file = name == null || !folderExists ? null : _files[name];
        if (file == null) return http.Response('', 404);
        return http.Response.bytes(file.bytes, 200, headers: {'etag': _tagFor(file)});
      case 'PUT':
        return _put(request, name);
      case 'DELETE':
        return _delete(request, name);
      case 'MKCOL':
        if (!atFolder) return http.Response('', 403);
        if (readOnly) return http.Response('', _refused);
        if (folderExists) return http.Response('', 405);
        if (!parentExists) return http.Response('', 409);
        folderExists = true;
        return http.Response('', 201);
    }
    return http.Response('', 405);
  }

  int get _refused => flavor == WebDavFlavor.apache ? 401 : 403;

  http.Response _put(http.Request request, String? name) {
    if (name == null) return http.Response('', 405);
    if (!folderExists) return http.Response('', flavor == WebDavFlavor.apache ? 409 : 404);
    if (readOnly) return http.Response('', _refused);
    final file = _files[name];
    final failed = _precondition(request, file);
    if (failed != null) return failed;
    writeBytes(name, request.bodyBytes);
    final written = _files[name]!;
    return http.Response(
      '',
      file == null ? 201 : 204,
      headers: {if (flavor == WebDavFlavor.nextcloud) 'etag': written.etag},
    );
  }

  http.Response _delete(http.Request request, String? name) {
    if (name == null) return http.Response('', 405);
    if (readOnly) return http.Response('', _refused);
    final file = folderExists ? _files[name] : null;
    final failed = _precondition(request, file);
    if (failed != null) return failed;
    if (file == null) return http.Response('', 404);
    _files.remove(name);
    return http.Response('', 204);
  }

  /// 412 when `If-None-Match: *` meets a file, or `If-Match` meets no file,
  /// another tag, or a tag that is still weak.
  http.Response? _precondition(http.Request request, _File? file) {
    final noneMatch = request.headers['If-None-Match'];
    if (noneMatch == '*' && file != null) return http.Response('', 412);
    final match = request.headers['If-Match'];
    if (match != null && (file == null || file.weakLeft > 0 || match != file.etag)) {
      return http.Response('', 412);
    }
    return null;
  }

  http.Response _propfind(http.Request request, {required bool atFolder, String? name}) {
    if (!folderExists) return http.Response('', 404);
    final depth = request.headers['Depth'];
    final responses = StringBuffer();
    if (atFolder) {
      if (foreignRoot) {
        responses.write(
          '<d:response><d:href>${_href(folder, collection: true)}</d:href>'
          '<d:propstat><d:prop><d:resourcetype><d:collection/></d:resourcetype></d:prop>'
          '<d:status>HTTP/1.1 200 OK</d:status></d:propstat>'
          '<d:propstat><d:prop><d:getetag/></d:prop><d:status>HTTP/1.1 404 Not Found</d:status></d:propstat>'
          '</d:response>',
        );
        return _multistatus(responses);
      }
      responses.write(_entry(folder, collection: true, etag: '"folder"'));
      if (depth == '1') {
        for (final sub in subfolders) {
          responses.write(_entry([...folder, sub], collection: true, etag: '"sub"'));
        }
        for (final MapEntry(key: n, value: file) in _files.entries) {
          if (hideDotFiles && n.startsWith('.')) continue;
          responses.write(
            _entry(
              [...folder, n],
              etag: noEtagFor.contains(n) ? null : _tagFor(file),
              length: omitsLength ? null : file.bytes.length,
              modified: file.modified,
            ),
          );
        }
      }
      return _multistatus(responses);
    }
    final file = name == null ? null : _files[name];
    if (file == null || (hideDotFiles && name!.startsWith('.'))) return http.Response('', 404);
    responses.write(_entry([...folder, name!], etag: _tagFor(file), length: omitsLength ? null : file.bytes.length));
    return _multistatus(responses);
  }

  /// [file]'s tag as this answer reports it: weak while it has weak answers
  /// left, each answer using one.
  String _tagFor(_File file) {
    if (file.weakLeft <= 0) return file.etag;
    file.weakLeft--;
    return 'W/${file.etag}';
  }

  String _entry(List<String> segments, {bool collection = false, String? etag, int? length, DateTime? modified}) =>
      '<d:response><d:href>${_href(segments, collection: collection)}</d:href>'
      '<d:propstat><d:prop>'
      '<d:resourcetype>${collection ? '<d:collection/>' : ''}</d:resourcetype>'
      '${etag == null ? '' : '<d:getetag>${XmlText(etag).toXmlString()}</d:getetag>'}'
      '${length == null ? '' : '<d:getcontentlength>$length</d:getcontentlength>'}'
      '${modified == null ? '' : '<d:getlastmodified>${HttpDate.format(modified)}</d:getlastmodified>'}'
      '</d:prop><d:status>HTTP/1.1 200 OK</d:status></d:propstat></d:response>';

  /// An absolute path with lowercase escapes, as both servers write them.
  static String _href(List<String> segments, {required bool collection}) {
    final path = segments
        .map((s) => Uri.encodeComponent(s).replaceAllMapped(RegExp('%[0-9A-F]{2}'), (m) => m[0]!.toLowerCase()))
        .join('/');
    return '/$path${collection ? '/' : ''}';
  }

  http.Response _multistatus(StringBuffer responses) {
    final now = clock?.call();
    return http.Response.bytes(
      utf8.encode('<?xml version="1.0"?><d:multistatus xmlns:d="DAV:">$responses</d:multistatus>'),
      207,
      headers: {'content-type': 'application/xml; charset=utf-8', if (now != null) 'date': HttpDate.format(now)},
    );
  }

  static bool _same(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
