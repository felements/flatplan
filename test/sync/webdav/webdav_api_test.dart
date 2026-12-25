import 'dart:async';
import 'dart:convert';

import 'package:flatplan/src/sync/http/bounded_exchange.dart';
import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flatplan/src/sync/webdav/webdav_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:xml/xml.dart';

import '../../helpers/unexpected_answer.dart';
import 'multistatus_samples.dart';

final _apacheFolder = Uri.parse('https://nas.local/dav/%D0%9C%D0%BE%D0%B9%20budget/');
final _nextcloudFolder = Uri.parse(
  'https://cloud.example.com/remote.php/dav/files/admin/%D0%9C%D0%BE%D0%B9%20budget/',
);
final _file = Uri.parse('https://nas.local/dav/b/a.yaml');

WebDavApi _api(
  Future<http.Response> Function(http.Request request) handler, {
  String username = 'alice',
  String password = 'secret',
}) => WebDavApi(client: MockClient(handler), username: username, password: password);

http.Response _multistatus(String body) => http.Response.bytes(
  utf8.encode(body),
  207,
  headers: {'content-type': 'application/xml; charset=utf-8'},
);

/// A multistatus of [hrefs], each a file with a strong tag, the first the
/// folder itself.
String _listing(List<String> hrefs, {String? etagOf}) => '''<?xml version="1.0"?>
<d:multistatus xmlns:d="DAV:">${[
  for (final (i, href) in hrefs.indexed)
    '<d:response><d:href>$href</d:href><d:propstat><d:prop>'
        '<d:resourcetype>${i == 0 ? '<d:collection/>' : ''}</d:resourcetype>'
        '<d:getetag>${etagOf ?? '"t$i"'}</d:getetag>'
        '</d:prop><d:status>HTTP/1.1 200 OK</d:status></d:propstat></d:response>',
].join()}</d:multistatus>''';

Matcher _requestFailed(int status, {Object? detail = anything}) => throwsA(
  isA<RemoteRequestFailed>()
      .having((e) => e.provider, 'provider', RemoteProvider.webdav)
      .having((e) => e.status, 'status', status)
      .having((e) => e.detail, 'detail', detail),
);

void main() {
  group('every request', () {
    test('sends Basic credentials as UTF-8, asks for no compression and never '
        'follows a redirect', () async {
      late http.Request seen;
      final api = _api((request) async {
        seen = request;
        return http.Response('', 204);
      }, username: 'алиса', password: 'p:w');

      await api.delete(_file);

      expect(
        seen.headers['Authorization'],
        'Basic ${base64.encode(utf8.encode('алиса:p:w'))}',
      );
      expect(seen.headers['Accept-Encoding'], 'identity');
      expect(seen.followRedirects, isFalse);
    });

    test('a redirect is RemoteRedirected with the resolved Location', () async {
      final api = _api(
        (_) async => http.Response('', 301, headers: {'location': '/dav/b/'}),
      );

      await expectLater(
        api.list(Uri.parse('https://nas.local/dav/b')),
        throwsA(
          isA<RemoteRedirected>()
              .having((e) => e.provider, 'provider', RemoteProvider.webdav)
              .having((e) => e.status, 'status', 301)
              .having((e) => e.location, 'location', 'https://nas.local/dav/b/'),
        ),
      );
    });

    test('401 is RemoteAuthRejected', () async {
      final api = _api((_) async => http.Response('', 401));

      await expectLater(
        api.get(_file),
        throwsA(
          isA<RemoteAuthRejected>().having(
            (e) => e.provider,
            'provider',
            RemoteProvider.webdav,
          ),
        ),
      );
    });

    for (final status in [423, 429, 502, 503, 504]) {
      test('$status is a busy server', () async {
        final api = _api((_) async => http.Response('', status));

        await expectLater(
          api.get(_file),
          throwsA(
            isA<RemoteUnreachable>()
                .having((e) => e.reason, 'reason', UnreachableReason.busy)
                .having((e) => e.host, 'host', 'nas.local')
                .having((e) => e.status, 'status', status),
          ),
        );
      });
    }

    test('507 is WebDavStorageFull', () async {
      final api = _api((_) async => http.Response('', 507));

      await expectLater(api.put(_file, utf8.encode('x')), throwsA(isA<WebDavStorageFull>()));
    });

    test('another status is RemoteRequestFailed with Sabre\'s message', () async {
      final api = _api(
        (_) async => http.Response.bytes(utf8.encode(nextcloudPreconditionFailed), 412),
      );

      await expectLater(
        api.put(_file, utf8.encode('x'), ifNoneMatch: true),
        _requestFailed(
          412,
          detail:
              'An If-None-Match header was specified, but the ETag matched (or * was specified).',
        ),
      );
    });

    test('a status without a message has no detail', () async {
      final api = _api((_) async => http.Response('<html>no</html>', 409));

      await expectLater(api.put(_file, utf8.encode('x')), _requestFailed(409, detail: isNull));
    });

    test('a refused connection is a network failure', () async {
      final api = _api((_) async => throw http.ClientException('Connection refused'));

      await expectLater(
        api.get(_file),
        throwsA(
          isA<RemoteUnreachable>()
              .having((e) => e.reason, 'reason', UnreachableReason.network)
              .having((e) => e.detail, 'detail', 'Connection refused'),
        ),
      );
    });

    test('a timeout aborts the request', () async {
      final client = _HangingClient();
      final api = WebDavApi(
        client: client,
        username: 'a',
        password: 'b',
        timeout: const Duration(milliseconds: 50),
      );

      await expectLater(
        api.put(_file, utf8.encode('x')),
        throwsA(
          isA<RemoteUnreachable>()
              .having((e) => e.reason, 'reason', UnreachableReason.timeout)
              .having((e) => e.host, 'host', 'nas.local'),
        ),
      );
      final trigger = (client.seen! as http.Abortable).abortTrigger;
      expect(trigger, isNotNull);
      var aborted = false;
      unawaited(trigger!.then((_) => aborted = true));
      await Future<void>.delayed(Duration.zero);
      expect(aborted, isTrue);
    });
  });

  group('list', () {
    test('asks for depth 1 and four properties by namespace', () async {
      late http.Request seen;
      final api = _api((request) async {
        seen = request;
        return _multistatus(apacheListing);
      });

      await api.list(_apacheFolder);

      expect(seen.method, 'PROPFIND');
      expect(seen.headers['Depth'], '1');
      final prop = XmlDocument.parse(seen.body)
          .findAllElements('prop', namespaceUri: 'DAV:')
          .single;
      expect(
        [for (final e in prop.childElements) '${e.namespaceUri} ${e.localName}'],
        ['DAV: resourcetype', 'DAV: getetag', 'DAV: getcontentlength', 'DAV: getlastmodified'],
      );
    });

    test('reads getlastmodified and the answer\'s Date as UTC, and leaves a '
        'date that does not parse out', () async {
      final body = '''<?xml version="1.0"?>
<d:multistatus xmlns:d="DAV:">
<d:response><d:href>/dav/b/</d:href><d:propstat><d:prop><d:resourcetype><d:collection/></d:resourcetype></d:prop><d:status>HTTP/1.1 200 OK</d:status></d:propstat></d:response>
<d:response><d:href>/dav/b/a.yaml</d:href><d:propstat><d:prop><d:getetag>"a"</d:getetag><d:getlastmodified>Thu, 24 Dec 2026 10:00:05 GMT</d:getlastmodified></d:prop><d:status>HTTP/1.1 200 OK</d:status></d:propstat></d:response>
<d:response><d:href>/dav/b/b.yaml</d:href><d:propstat><d:prop><d:getetag>"b"</d:getetag><d:getlastmodified>yesterday</d:getlastmodified></d:prop><d:status>HTTP/1.1 200 OK</d:status></d:propstat></d:response>
<d:response><d:href>/dav/b/c.yaml</d:href><d:propstat><d:prop><d:getetag>"c"</d:getetag></d:prop><d:status>HTTP/1.1 200 OK</d:status></d:propstat></d:response>
</d:multistatus>''';
      final api = _api(
        (_) async => http.Response.bytes(
          utf8.encode(body),
          207,
          headers: {'content-type': 'application/xml', 'date': 'Thu, 24 Dec 2026 10:00:07 GMT'},
        ),
      );

      final listing = await api.list(Uri.parse('https://nas.local/dav/b/'));

      final byName = {for (final c in listing.children) c.name: c};
      expect(listing.date, DateTime.utc(2026, 12, 24, 10, 0, 7));
      expect(byName['a.yaml']!.lastModified, DateTime.utc(2026, 12, 24, 10, 0, 5));
      expect(byName['b.yaml']!.lastModified, isNull);
      expect(byName['c.yaml']!.lastModified, isNull);
    });

    test('an answer without a Date, or with one that does not parse, has none', () async {
      for (final headers in [<String, String>{}, {'date': 'soon'}]) {
        final api = _api(
          (_) async => http.Response.bytes(utf8.encode(_listing(['/dav/b/', '/dav/b/a.yaml'])), 207, headers: headers),
        );

        expect((await api.list(Uri.parse('https://nas.local/dav/b/'))).date, isNull);
      }
    });

    test('keeps only the path of an href on another origin, as a proxy that '
        'ends TLS writes it', () async {
      final api = _api(
        (_) async => _multistatus(
          _listing(['http://nas.local/dav/b/', 'http://nas.local:8080/dav/b/a.yaml', 'https://cdn.example/dav/b/c.yaml']),
        ),
      );

      final listing = await api.list(Uri.parse('https://nas.local/dav/b/'));

      expect([for (final c in listing.children) c.name], ['a.yaml', 'c.yaml']);
    });

    test('reads an Apache listing', () async {
      final api = _api((_) async => _multistatus(apacheListing));

      final listing = await api.list(_apacheFolder);

      expect(listing.folder.isCollection, isTrue);
      expect(listing.folder.etag, '"1000-6635f6a3cace3"');
      expect(listing.folder.length, isNull);
      final byName = {for (final c in listing.children) c.name: c};
      expect(byName.keys, unorderedEquals(['a b é.yaml', 'sub', '.flatplan-vault-0123456789abcdef']));
      expect(byName['a b é.yaml']!.isCollection, isFalse);
      expect(byName['a b é.yaml']!.etag, '"9-6635f6a3c7904"');
      expect(byName['a b é.yaml']!.length, 9);
      expect(byName['sub']!.isCollection, isTrue);
    });

    test('reads a Nextcloud listing', () async {
      final api = _api((_) async => _multistatus(nextcloudListing));

      final listing = await api.list(_nextcloudFolder);

      final byName = {for (final c in listing.children) c.name: c};
      expect(byName['a b é.yaml']!.etag, '"8bbb3a9cc08615c1fa020bae7b2ed945"');
      expect(byName['a b é.yaml']!.length, 9);
      expect(byName['sub']!.isCollection, isTrue);
    });

    test('finds the folder entry with and without its trailing slash', () async {
      final api = _api(
        (_) async => _multistatus(_listing(['/dav/b', '/dav/b/a.yaml'])),
      );

      final listing = await api.list(Uri.parse('https://nas.local/dav/b/'));

      expect(listing.children.single.name, 'a.yaml');
    });

    test('resolves relative and absolute-URL hrefs', () async {
      final api = _api(
        (_) async => _multistatus(
          _listing(['https://nas.local/dav/b/', 'a%20b.yaml', 'https://nas.local/dav/b/c.yaml']),
        ),
      );

      final listing = await api.list(Uri.parse('https://nas.local/dav/b/'));

      expect([for (final c in listing.children) c.name], ['a b.yaml', 'c.yaml']);
    });

    test('a property in a 404 propstat is absent', () async {
      final api = _api((_) async => _multistatus(apacheListing));

      final listing = await api.list(_apacheFolder);

      expect(listing.children.firstWhere((c) => c.name == 'sub').length, isNull);
    });

    test('an unquoted getetag gets quotes, a weak one keeps W/', () async {
      final body = '''<?xml version="1.0"?>
<d:multistatus xmlns:d="DAV:">
<d:response><d:href>/dav/b/</d:href><d:propstat><d:prop><d:resourcetype><d:collection/></d:resourcetype></d:prop><d:status>HTTP/1.1 200 OK</d:status></d:propstat></d:response>
<d:response><d:href>/dav/b/plain.yaml</d:href><d:propstat><d:prop><d:getetag> abc </d:getetag></d:prop><d:status>HTTP/1.1 200 OK</d:status></d:propstat></d:response>
<d:response><d:href>/dav/b/weak.yaml</d:href><d:propstat><d:prop><d:getetag>W/"7-66"</d:getetag></d:prop><d:status>HTTP/1.1 200 OK</d:status></d:propstat></d:response>
<d:response><d:href>/dav/b/none.yaml</d:href><d:propstat><d:prop><d:getetag/></d:prop><d:status>HTTP/1.1 200 OK</d:status></d:propstat></d:response>
</d:multistatus>''';
      final api = _api((_) async => _multistatus(body));

      final listing = await api.list(Uri.parse('https://nas.local/dav/b/'));

      final byName = {for (final c in listing.children) c.name: c};
      expect(listing.folder.etag, isNull);
      expect(byName['plain.yaml']!.etag, '"abc"');
      expect(byName['plain.yaml']!.isWeak, isFalse);
      expect(byName['weak.yaml']!.etag, 'W/"7-66"');
      expect(byName['weak.yaml']!.isWeak, isTrue);
      expect(byName['none.yaml']!.etag, isNull);
    });

    group('is an unexpected answer', () {
      Future<void> expectUnexpected(http.Response response) async {
        final api = _api((_) async => response);
        await expectLater(
          api.list(Uri.parse('https://nas.local/dav/b/')),
          throwsUnexpectedAnswer(RemoteProvider.webdav),
        );
      }

      test('for XML that does not parse', () async {
        await expectUnexpected(_multistatus('<d:multistatus xmlns:d="DAV:"><d:response>'));
      });

      test('for a 200 instead of a 207', () async {
        await expectUnexpected(http.Response('<html><body>Log in</body></html>', 200));
      });

      test('for a 207 that is not a multistatus', () async {
        await expectUnexpected(_multistatus('<?xml version="1.0"?><html/>'));
      });

      test('without the folder entry', () async {
        await expectUnexpected(_multistatus(_listing(['/dav/b/a.yaml', '/dav/b/c.yaml'])));
      });

      test('for an href two levels down', () async {
        await expectUnexpected(_multistatus(_listing(['/dav/b/', '/dav/b/sub/a.yaml'])));
      });

      test('for an href outside the folder', () async {
        await expectUnexpected(_multistatus(_listing(['/dav/b/', '/dav/other.yaml'])));
      });

      test('for two entries with one name', () async {
        await expectUnexpected(
          _multistatus(_listing(['/dav/b/', '/dav/b/a.yaml', '/dav/b/a%2Eyaml'])),
        );
      });

      test('for a malformed escape', () async {
        await expectUnexpected(_multistatus(_listing(['/dav/b/', '/dav/b/a%zz.yaml'])));
        await expectUnexpected(_multistatus(_listing(['/dav/b/', '/dav/b/a%ff.yaml'])));
      });

      test('for a response with a status and no propstat', () async {
        await expectUnexpected(
          _multistatus('''<?xml version="1.0"?>
<d:multistatus xmlns:d="DAV:">
<d:response><d:href>/dav/b/</d:href><d:propstat><d:prop><d:resourcetype><d:collection/></d:resourcetype></d:prop><d:status>HTTP/1.1 200 OK</d:status></d:propstat></d:response>
<d:response><d:href>/dav/b/a.yaml</d:href><d:status>HTTP/1.1 403 Forbidden</d:status></d:response>
</d:multistatus>'''),
        );
      });

      test('for a body that is not UTF-8', () async {
        await expectUnexpected(http.Response.bytes([0x3c, 0xff, 0xfe, 0x3e], 207));
      });
    });

    test('404 is RemoteRequestFailed(404)', () async {
      final api = _api((_) async => http.Response('', 404));

      await expectLater(api.list(Uri.parse('https://nas.local/dav/b/')), _requestFailed(404));
    });
  });

  group('stat', () {
    test('asks for depth 0 and reads the one entry', () async {
      late http.Request seen;
      final api = _api((request) async {
        seen = request;
        return _multistatus(_listing(['/dav/b/']));
      });

      final entry = await api.stat(Uri.parse('https://nas.local/dav/b/'));

      expect(seen.method, 'PROPFIND');
      expect(seen.headers['Depth'], '0');
      expect(entry.isCollection, isTrue);
      expect(entry.etag, '"t0"');
    });

    test('an answer about another path is unexpected', () async {
      final api = _api((_) async => _multistatus(_listing(['/dav/other/'])));

      await expectLater(
        api.stat(Uri.parse('https://nas.local/dav/b/')),
        throwsUnexpectedAnswer(RemoteProvider.webdav),
      );
    });
  });

  group('the size of an answer', () {
    /// A server answering ten chunks of 100 bytes; [pulled] counts the
    /// chunks the client asked for.
    var pulled = 0;
    WebDavApi streaming({int? declared, int status = 200, int maxAnswerBytes = WebDavApi.defaultMaxAnswerBytes}) {
      pulled = 0;
      Stream<List<int>> chunks() async* {
        for (var i = 0; i < 10; i++) {
          pulled++;
          yield List.filled(100, 0x61);
        }
      }

      return WebDavApi(
        client: MockClient.streaming(
          (request, body) async => http.StreamedResponse(
            chunks(),
            status,
            contentLength: declared,
            headers: {'etag': '"x"', if (status == 207) 'content-type': 'application/xml'},
          ),
        ),
        username: 'alice',
        password: 'secret',
        maxAnswerBytes: maxAnswerBytes,
      );
    }

    test('a GET whose declared length is over the limit reads no body', () async {
      final api = streaming(declared: 1000);

      await expectLater(
        api.get(_file, maxBytes: 500),
        throwsA(isA<DavAnswerTooLarge>().having((e) => e.limit, 'limit', 500)),
      );
      expect(pulled, 0);
    });

    test('a GET stops reading once its body passes the limit', () async {
      final api = streaming();

      await expectLater(api.get(_file, maxBytes: 250), throwsA(isA<DavAnswerTooLarge>()));
      expect(pulled, lessThan(10));
    });

    test('a GET at the limit is read whole', () async {
      final api = streaming(declared: 1000);

      expect((await api.get(_file, maxBytes: 1000)).bytes, hasLength(1000));
    });

    test('the limit of a GET does not cut the error that answers it', () async {
      final api = streaming(status: 500);

      await expectLater(
        api.get(_file, maxBytes: 250),
        throwsA(isA<RemoteRequestFailed>().having((e) => e.status, 'status', 500)),
      );
    });

    test('an error answer over its own limit says nothing about the file', () async {
      final api = streaming(status: 500, declared: maxErrorAnswerBytes + 1);

      await expectLater(api.get(_file, maxBytes: 250), throwsUnexpectedAnswer(RemoteProvider.webdav));
      expect(pulled, 0);
    });

    test('any other answer past the limit is an unexpected answer', () async {
      final api = streaming(status: 207, maxAnswerBytes: 250);

      await expectLater(
        api.list(Uri.parse('https://nas.local/dav/b/')),
        throwsA(isA<RemoteUnexpectedAnswer>()),
      );
      expect(pulled, lessThan(10));
    });
  });

  group('files', () {
    test('get returns the bytes and the ETag', () async {
      final api = _api(
        (_) async => http.Response.bytes([1, 2, 3], 200, headers: {'etag': 'W/"x"'}),
      );

      final got = await api.get(_file);

      expect(got.bytes, [1, 2, 3]);
      expect(got.etag, 'W/"x"');
    });

    test('put sends the body and If-None-Match: *', () async {
      late http.Request seen;
      final api = _api((request) async {
        seen = request;
        return http.Response('', 201, headers: {'etag': '"n1"'});
      });

      final etag = await api.put(_file, utf8.encode('é'), ifNoneMatch: true);

      expect(seen.method, 'PUT');
      expect(seen.bodyBytes, utf8.encode('é'));
      expect(seen.headers['If-None-Match'], '*');
      expect(seen.headers.containsKey('If-Match'), isFalse);
      expect(seen.headers['Content-Type'], 'application/octet-stream');
      expect(etag, '"n1"');
    });

    test('put sends If-Match, and an answer without an ETag gives null', () async {
      late http.Request seen;
      final api = _api((request) async {
        seen = request;
        return http.Response('', 204);
      });

      final etag = await api.put(_file, utf8.encode('x'), ifMatch: '"t1"');

      expect(seen.headers['If-Match'], '"t1"');
      expect(seen.headers.containsKey('If-None-Match'), isFalse);
      expect(etag, isNull);
    });

    test('delete sends If-Match', () async {
      late http.Request seen;
      final api = _api((request) async {
        seen = request;
        return http.Response('', 204);
      });

      await api.delete(_file, ifMatch: '"t1"');

      expect(seen.method, 'DELETE');
      expect(seen.headers['If-Match'], '"t1"');
    });

    test('mkcol', () async {
      late http.Request seen;
      final api = _api((request) async {
        seen = request;
        return http.Response('', 201);
      });

      await api.mkcol(Uri.parse('https://nas.local/dav/b/'));

      expect(seen.method, 'MKCOL');
      expect(seen.url.path, '/dav/b/');
    });
  });
}

/// A client whose requests never answer; it keeps the last request.
class _HangingClient extends http.BaseClient {
  http.BaseRequest? seen;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    seen = request;
    return Completer<http.StreamedResponse>().future;
  }
}
