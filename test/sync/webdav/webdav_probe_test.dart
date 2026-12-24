import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flatplan/src/sync/webdav/webdav_api.dart';
import 'package:flatplan/src/sync/webdav/webdav_probe.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'fake_webdav.dart';

const id = '1a2b3c4d';
const a = '.flatplan-check-1a2b3c4d-a';
const b = '.flatplan-check-1a2b3c4d-b';

void main() {
  for (final flavor in WebDavFlavor.values) {
    group(flavor.name, () {
      late FakeWebDav server;

      setUp(() => server = FakeWebDav(flavor: flavor));

      Future<WebDavProbeResult> probe() => probeWebDavWrites(
        WebDavApi(client: server.client, username: 'alice', password: 'secret'),
        server.folderUri,
        id: id,
        settleDelay: Duration.zero,
      );

      void expectCleanedUp() {
        expect(server.names.where((n) => n.startsWith('.flatplan-check-')), isEmpty);
      }

      bool isPut(http.Request r, String name) => r.method == 'PUT' && r.url.pathSegments.last == name;
      bool isDelete(http.Request r, String name) => r.method == 'DELETE' && r.url.pathSegments.last == name;

      test('passes, and leaves nothing behind', () async {
        server.write('2026-12-december.yaml', 'keep');

        final result = await probe();

        expect(result, isA<WebDavProbePassed>());
        expect(result.leftovers, isEmpty);
        expectCleanedUp();
        expect(server.content('2026-12-december.yaml'), 'keep');
      });

      test('passes with tags that are weak for a moment', () async {
        server.weakAnswers = 1;

        expect(await probe(), isA<WebDavProbePassed>());
        expectCleanedUp();
      });

      test('a refused write is read-only', () async {
        server.readOnly = true;

        final result = await probe();

        expect(result, isA<WebDavProbeReadOnly>());
        expectCleanedUp();
      });

      Future<void> expectUnsafe(WebDavUnsafeReason reason) async {
        final result = await probe();
        expect(
          result,
          isA<WebDavProbeUnsafe>().having((r) => r.reason, 'reason', reason),
        );
        expectCleanedUp();
      }

      test('a create over an existing file that goes through', () async {
        var creates = 0;
        server.answerOverride = (r) =>
            isPut(r, a) && r.headers['If-None-Match'] == '*' && ++creates == 2 ? http.Response('', 204) : null;
        await expectUnsafe(WebDavUnsafeReason.ignoresIfNoneMatch);
      });

      test('a write with a wrong If-Match that goes through', () async {
        server.answerOverride = (r) =>
            isPut(r, a) && r.headers['If-Match'] == '"flatplan-never"' ? http.Response('', 204) : null;
        await expectUnsafe(WebDavUnsafeReason.ignoresIfMatch);
      });

      test('a delete with a wrong If-Match that goes through', () async {
        server.answerOverride = (r) =>
            isDelete(r, b) && r.headers['If-Match'] == '"flatplan-never"' ? http.Response('', 204) : null;
        await expectUnsafe(WebDavUnsafeReason.ignoresIfMatch);
      });

      test('the wrong-tag checks run once the tags are strong', () async {
        // A server that refuses every If-Match while a tag is weak, and
        // ignores If-Match after: probing in the weak second would pass it.
        server.weakAnswers = 1;
        server.answerOverride = (r) =>
            isPut(r, a) && r.headers['If-Match'] == '"flatplan-never"'
            ? http.Response('', server.isWeak(a) ? 412 : 204)
            : null;
        await expectUnsafe(WebDavUnsafeReason.ignoresIfMatch);
      });

      test('dot-files that are not listed', () async {
        server.hideDotFiles = true;
        await expectUnsafe(WebDavUnsafeReason.hidesDotFiles);
      });

      test('a listing without tags', () async {
        server.noEtagFor.addAll([a, b]);
        await expectUnsafe(WebDavUnsafeReason.noVersions);
      });

      test('tags that stay weak', () async {
        server.weakAnswers = 99;
        await expectUnsafe(WebDavUnsafeReason.weakVersions);
      });

      test('a GET tag unlike the listed one', () async {
        server.answerOverride = (r) =>
            r.method == 'GET' ? http.Response('x', 200, headers: {'etag': '"gzip-other"'}) : null;
        await expectUnsafe(WebDavUnsafeReason.tagsDiffer);
      });

      test('a PUT answer tag unlike the listed one', () async {
        var first = true;
        server.answerOverride = (r) {
          if (isPut(r, a) && first) {
            first = false;
            server.write(a, 'FlatPlan check');
            return http.Response('', 201, headers: {'etag': '"put-tag"'});
          }
          return null;
        };
        await expectUnsafe(WebDavUnsafeReason.tagsDiffer);
      });

      test('a write at the current tag that is refused', () async {
        server.answerOverride = (r) =>
            isPut(r, a) && r.headers['If-Match'] != null && r.headers['If-Match'] == server.etagOf(a)
            ? http.Response('', 412)
            : null;
        await expectUnsafe(WebDavUnsafeReason.refusesCurrentVersion);
      });

      test('a delete at the current tag that is refused', () async {
        server.answerOverride = (r) =>
            isDelete(r, b) && r.headers['If-Match'] != null && r.headers['If-Match'] == server.etagOf(b)
            ? http.Response('', 412)
            : null;
        await expectUnsafe(WebDavUnsafeReason.refusesCurrentVersion);
      });

      test('a test file it could not delete is reported', () async {
        server.answerOverride = (r) =>
            isDelete(r, a) && r.headers['If-Match'] == null ? http.Response('', 500) : null;

        final result = await probe();

        expect(result, isA<WebDavProbePassed>());
        expect(result.leftovers, [a]);
      });

      test('cleans up when the server fails midway', () async {
        server.answerOverride = (r) => r.method == 'PROPFIND' ? http.Response('', 500) : null;

        await expectLater(probe(), throwsA(isA<RemoteRequestFailed>()));
        expectCleanedUp();
      });
    });
  }
}
