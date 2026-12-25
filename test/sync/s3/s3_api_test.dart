import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flatplan/src/sync/http/bounded_exchange.dart';
import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flatplan/src/sync/s3/s3_api.dart';
import 'package:flatplan/src/sync/s3/s3_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'fake_s3.dart';

void main() {
  late FakeS3 s3;

  S3Settings settings({
    S3Addressing addressing = S3Addressing.path,
    String folder = 'budget',
    String? endpoint,
  }) => S3Settings(
    endpoint: endpoint ?? FakeS3.endpoint,
    region: FakeS3.region,
    bucket: s3.bucket,
    folder: folder,
    addressing: addressing,
    accessKeyId: s3.accessKeyId,
  );

  S3Api api({
    S3Settings? using,
    String? secret,
    http.Client? client,
    CertificateRejected? Function()? takeRejected,
    Duration timeout = const Duration(seconds: 30),
    int maxAnswerBytes = S3Api.defaultMaxAnswerBytes,
    int maxListingBytes = S3Api.defaultMaxListingBytes,
  }) => S3Api(
    client: client ?? s3.client,
    settings: using ?? settings(),
    secretAccessKey: secret ?? s3.secretAccessKey,
    takeRejectedCertificate: takeRejected,
    timeout: timeout,
    maxAnswerBytes: maxAnswerBytes,
    maxListingBytes: maxListingBytes,
  );

  setUp(() => s3 = FakeS3());

  /// A listing page of the bucket for [prefix] around [inner].
  String page(
    String inner, {
    String prefix = 'budget/',
    bool truncated = false,
  }) =>
      '<ListBucketResult xmlns="http://s3.amazonaws.com/doc/2006-03-01/"><Name>family-budget</Name>'
      '<Prefix>$prefix</Prefix><IsTruncated>$truncated</IsTruncated>$inner</ListBucketResult>';

  group('addressing', () {
    test('path style puts the bucket in the path', () async {
      s3.put('budget/a.yaml', 'a');
      await api().listFolder('budget/');
      await api().getObject('budget/a.yaml');

      expect(
        s3.requests.first.url.toString(),
        'https://s3.test/family-budget?delimiter=%2F&list-type=2&prefix=budget%2F',
      );
      expect(
        s3.requests.last.url.toString(),
        'https://s3.test/family-budget/budget/a.yaml',
      );
    });

    test('virtual-hosted style puts it in the host', () async {
      s3.put('budget/a.yaml', 'a');
      final vhost = api(using: settings(addressing: S3Addressing.virtualHost));
      expect(
        (await vhost.listFolder('budget/')).objects.single.key,
        'budget/a.yaml',
      );
      await vhost.getObject('budget/a.yaml');

      expect(
        s3.requests.first.url.toString(),
        'https://family-budget.s3.test/?delimiter=%2F&list-type=2&prefix=budget%2F',
      );
      expect(
        s3.requests.last.url.toString(),
        'https://family-budget.s3.test/budget/a.yaml',
      );
    });

    test('an IPv6 endpoint keeps its brackets in path style', () async {
      final v6 = api(
        using: settings(endpoint: 'http://[::1]:9000'),
        client: MockClient((request) async {
          s3.requests.add(request);
          return http.Response(page('', prefix: ''), 200);
        }),
      );
      await v6.listFolder('');
      expect(
        s3.requests.single.url.toString(),
        startsWith('http://[::1]:9000/family-budget?'),
      );
    });

    test(
      'a key is encoded once, slashes kept, and the server finds it',
      () async {
        const key = 'мой бюджет/2026 (1)+x.yaml';
        s3.put(key, 'content');

        final file = await api().getObject(key);

        expect(utf8.decode(file.bytes), 'content');
        expect(
          s3.requests.single.url.path,
          '/family-budget/%D0%BC%D0%BE%D0%B9%20%D0%B1%D1%8E%D0%B4%D0%B6%D0%B5%D1%82/2026%20%281%29%2Bx.yaml',
        );
      },
    );
  });

  group('listFolder', () {
    test(
      "asks for the page size it is given, and the server's own otherwise",
      () async {
        for (var i = 0; i < 5; i++) {
          s3.put('budget/$i.yaml', '$i');
        }
        final paged = S3Api(
          client: s3.client,
          settings: settings(),
          secretAccessKey: s3.secretAccessKey,
          listPageSize: 2,
        );
        expect((await paged.listFolder('budget/')).objects, hasLength(5));
        expect(s3.requests.map((r) => r.url.queryParameters['max-keys']), [
          '2',
          '2',
          '2',
        ]);
        expect(paged.forProbe().listPageSize, 2);

        s3.requests.clear();
        await api().listFolder('budget/');
        expect(
          s3.requests.single.url.queryParameters.containsKey('max-keys'),
          isFalse,
        );
      },
    );

    test(
      'returns the objects and subfolders directly under the prefix',
      () async {
        s3.put('budget/a.yaml', 'a');
        s3.put('budget/', '');
        s3.put('budget/old/x.yaml', 'x');
        s3.put('other/b.yaml', 'b');

        final listing = await api().listFolder('budget/');

        expect(listing.objects.map((o) => o.key), ['budget/', 'budget/a.yaml']);
        expect(listing.objects.last.etag, s3.etags['budget/a.yaml']);
        expect(listing.commonPrefixes, ['budget/old/']);
      },
    );

    test('follows every page, with tokens that need encoding', () async {
      s3.pageSize = 2;
      for (var i = 0; i < 7; i++) {
        s3.put('budget/$i.yaml', '$i');
      }

      final listing = await api().listFolder('budget/');

      expect(listing.objects.map((o) => o.key), [
        for (var i = 0; i < 7; i++) 'budget/$i.yaml',
      ]);
      expect(s3.requests, hasLength(4));
      expect(s3.requests[1].url.query, contains('continuation-token='));
    });

    test('reads ETags quoted with either entity', () async {
      s3.quotedEntities = true;
      s3.put('budget/a.yaml', 'a');
      expect(
        (await api().listFolder('budget/')).objects.single.etag,
        s3.etags['budget/a.yaml'],
      );
    });

    test('reads a listing without the S3 namespace', () async {
      final listing = await api(
        client: MockClient(
          (_) async => http.Response(
            '<ListBucketResult><Name>family-budget</Name><Prefix></Prefix><IsTruncated>false</IsTruncated>'
            '<Contents><Key>a.yaml</Key><ETag>"e1"</ETag><Size>1</Size></Contents></ListBucketResult>',
            200,
          ),
        ),
      ).listFolder('');
      expect(listing.objects.single.etag, 'e1');
      expect(listing.objects.single.size, 1);
    });

    test('a root listing may leave out its empty Prefix', () async {
      final listing = await api(
        client: MockClient(
          (_) async => http.Response(
            '<ListBucketResult><IsTruncated>false</IsTruncated></ListBucketResult>',
            200,
          ),
        ),
      ).listFolder('');
      expect(listing.objects, isEmpty);
    });

    test('reads a weak ETag as the same version', () async {
      final listing = await api(
        client: MockClient(
          (_) async => http.Response(
            page(
              '<Contents><Key>budget/a.yaml</Key><ETag>W/"e1"</ETag><Size>1</Size></Contents>',
            ),
            200,
          ),
        ),
      ).listFolder('budget/');
      expect(listing.objects.single.etag, 'e1');
    });

    // Each of these is a 200 answer that would otherwise read as an empty
    // folder, and the engine would empty the mirror. Each names its fault,
    // and the server's own word where it has one, never an English phrase.
    const notThisListing = {
      'a bucket listing (an unrouted virtual host)': (
        '<ListAllMyBucketsResult><Buckets><Bucket><Name>family-budget</Name></Bucket></Buckets></ListAllMyBucketsResult>',
        S3AnswerFault.notAListing,
        'ListAllMyBucketsResult',
      ),
      'an XHTML portal page': (
        '<html xmlns="http://www.w3.org/1999/xhtml"><body>Sign in</body></html>',
        S3AnswerFault.notAListing,
        'html',
      ),
      'another bucket': (
        '<ListBucketResult><Name>other</Name><Prefix>budget/</Prefix><IsTruncated>false</IsTruncated></ListBucketResult>',
        S3AnswerFault.otherBucket,
        'other',
      ),
      'no Prefix': (
        '<ListBucketResult><Name>family-budget</Name><IsTruncated>false</IsTruncated></ListBucketResult>',
        S3AnswerFault.otherPrefix,
        '',
      ),
      'another Prefix': (
        '<ListBucketResult><Prefix>budget2/</Prefix><IsTruncated>false</IsTruncated></ListBucketResult>',
        S3AnswerFault.otherPrefix,
        'budget2/',
      ),
      'no IsTruncated': (
        '<ListBucketResult><Prefix>budget/</Prefix></ListBucketResult>',
        S3AnswerFault.noTruncationFlag,
        null,
      ),
      'IsTruncated not a boolean': (
        '<ListBucketResult><Prefix>budget/</Prefix><IsTruncated>maybe</IsTruncated></ListBucketResult>',
        S3AnswerFault.noTruncationFlag,
        null,
      ),
      'an entry without Size': (
        '<ListBucketResult><Prefix>budget/</Prefix><IsTruncated>false</IsTruncated>'
            '<Contents><Key>budget/a.yaml</Key><ETag>"e"</ETag></Contents></ListBucketResult>',
        S3AnswerFault.entryIncomplete,
        null,
      ),
      'an entry with an empty ETag': (
        '<ListBucketResult><Prefix>budget/</Prefix><IsTruncated>false</IsTruncated>'
            '<Contents><Key>budget/a.yaml</Key><ETag>""</ETag><Size>1</Size></Contents></ListBucketResult>',
        S3AnswerFault.entryIncomplete,
        null,
      ),
      'a subfolder without Prefix': (
        '<ListBucketResult><Prefix>budget/</Prefix><IsTruncated>false</IsTruncated>'
            '<CommonPrefixes></CommonPrefixes></ListBucketResult>',
        S3AnswerFault.subfolderIncomplete,
        null,
      ),
    };
    for (final MapEntry(key: name, value: (body, fault, value))
        in notThisListing.entries) {
      test('$name is an unexpected answer', () async {
        await expectLater(
          api(
            client: MockClient((_) async => http.Response(body, 200)),
          ).listFolder('budget/'),
          throwsA(
            isA<S3UnexpectedAnswer>()
                .having((e) => e.fault, 'fault', fault)
                .having((e) => e.value, 'value', value),
          ),
        );
      });
    }

    S3Api answering(List<String> pages) {
      var i = 0;
      return api(
        client: MockClient(
          (_) async => http.Response(pages[i++ % pages.length], 200),
        ),
      );
    }

    test('a truncated page without a token is a partial listing', () async {
      await expectLater(
        answering([page('', truncated: true)]).listFolder('budget/'),
        throwsA(
          isA<S3PartialListing>()
              .having((p) => p.bucket, 'bucket', 'family-budget')
              .having((p) => p.folder, 'folder', 'budget'),
        ),
      );
    });

    test('a token that repeats is a partial listing', () async {
      await expectLater(
        answering([
          page(
            '<NextContinuationToken>t1</NextContinuationToken>',
            truncated: true,
          ),
        ]).listFolder('budget/'),
        throwsA(isA<S3PartialListing>()),
      );
    });

    test('more pages than any vault has is a partial listing', () async {
      var n = 0;
      final endless = api(
        client: MockClient(
          (_) async => http.Response(
            page(
              '<NextContinuationToken>t${n++}</NextContinuationToken>',
              truncated: true,
            ),
            200,
          ),
        ),
      );
      await expectLater(
        endless.listFolder('budget/'),
        throwsA(isA<S3PartialListing>()),
      );
      expect(n, S3Api.maxListPages);
    });

    test('a key outside the prefix is an unexpected answer', () async {
      await expectLater(
        answering([
          page(
            '<Contents><Key>other/a.yaml</Key><ETag>"e"</ETag><Size>1</Size></Contents>',
          ),
        ]).listFolder('budget/'),
        throwsA(
          isA<S3UnexpectedAnswer>()
              .having((e) => e.fault, 'fault', S3AnswerFault.keyOutsideFolder)
              .having((e) => e.value, 'value', 'other/a.yaml'),
        ),
      );
    });

    test('an object without an ETag is an unexpected answer', () async {
      await expectLater(
        answering([
          page('<Contents><Key>budget/a.yaml</Key><Size>1</Size></Contents>'),
        ]).listFolder('budget/'),
        throwsA(
          isA<S3UnexpectedAnswer>().having(
            (e) => e.fault,
            'fault',
            S3AnswerFault.entryIncomplete,
          ),
        ),
      );
    });

    test('a body that is not a listing is an unexpected answer', () async {
      await expectLater(
        answering(['<html>Login</html>']).listFolder(''),
        throwsA(
          isA<S3UnexpectedAnswer>()
              .having((e) => e.fault, 'fault', S3AnswerFault.notAListing)
              .having((e) => e.value, 'value', 'html'),
        ),
      );
      // Not XML at all: the parser's own message, as the git providers
      // report it.
      for (final body in ['not xml', '']) {
        await expectLater(
          answering([body]).listFolder(''),
          throwsA(
            isA<RemoteUnexpectedAnswer>().having(
              (e) => e.provider,
              'provider',
              RemoteProvider.s3,
            ),
          ),
          reason: body,
        );
      }
    });

    test('a listing answered NoSuchKey reached an object, not the bucket: '
        'a failed request, never the store\'s own exception', () async {
      await expectLater(
        answering([
          '<Error><Code>NoSuchKey</Code><Message>The specified key does not exist.</Message></Error>',
        ]).listFolder('budget/'),
        throwsA(isA<S3UnexpectedAnswer>()),
      );
      final notFound = api(
        client: MockClient(
          (_) async => http.Response(
            '<Error><Code>NoSuchKey</Code><Message>The specified key does not exist.</Message></Error>',
            404,
          ),
        ),
      );
      await expectLater(
        notFound.listFolder('budget/'),
        throwsA(
          isA<RemoteRequestFailed>()
              .having((e) => e.status, 'status', 404)
              .having(
                (e) => e.detail,
                'detail',
                'NoSuchKey: The specified key does not exist.',
              ),
        ),
      );
      await expectLater(
        notFound.putObject('budget/a.yaml', 'a'),
        throwsA(isA<RemoteRequestFailed>()),
      );
      await expectLater(
        notFound.getObject('budget/a.yaml'),
        throwsA(isA<S3NoSuchKey>()),
      );
      await expectLater(
        notFound.deleteObject('budget/a.yaml'),
        throwsA(isA<S3NoSuchKey>()),
      );
    });
  });

  group('objects', () {
    test('getObject returns the content and its ETag', () async {
      final etag = s3.put('budget/a.yaml', 'Café – 5 €');
      final file = await api().getObject('budget/a.yaml');
      expect(utf8.decode(file.bytes), 'Café – 5 €');
      expect(file.etag, etag);
    });

    test('an object without an ETag has none, which is no error', () async {
      final bare = api(
        client: MockClient((_) async => http.Response('x', 200)),
      );
      expect((await bare.getObject('a.yaml')).etag, isNull);
    });

    test(
      'putObject sends the content type and condition, signed, and returns the ETag',
      () async {
        final etag = await api().putObject(
          'budget/a.yaml',
          'id: p1\n',
          ifNoneMatch: '*',
        );

        final request = s3.requests.single;
        expect(
          request.headers['content-type'],
          'application/yaml; charset=utf-8',
        );
        expect(request.headers['if-none-match'], '*');
        expect(request.headers['authorization'], contains('if-none-match'));
        expect(etag, s3.etags['budget/a.yaml']);
        expect(s3.objects['budget/a.yaml'], 'id: p1\n');
      },
    );

    test('putObject quotes an If-Match ETag', () async {
      final old = s3.put('budget/a.yaml', 'a');
      await api().putObject('budget/a.yaml', 'b', ifMatch: old);
      expect(s3.requests.single.headers['if-match'], '"$old"');
    });

    test('the content type follows the extension', () async {
      await api().putObject('budget/current_stats.md', '# x');
      await api().putObject('budget/notes.txt', 'x');
      expect(
        s3.requests[0].headers['content-type'],
        'text/markdown; charset=utf-8',
      );
      expect(
        s3.requests[1].headers['content-type'],
        'text/plain; charset=utf-8',
      );
    });

    test('putObject returns null when the answer has no ETag', () async {
      s3.omitPutEtag = true;
      expect(await api().putObject('budget/a.yaml', 'x'), isNull);
    });

    test('a failed condition is S3PreconditionFailed', () async {
      s3.put('budget/a.yaml', 'a');
      await expectLater(
        api().putObject('budget/a.yaml', 'b', ifNoneMatch: '*'),
        throwsA(
          isA<S3PreconditionFailed>().having(
            (e) => e.key,
            'key',
            'budget/a.yaml',
          ),
        ),
      );
      await expectLater(
        api().putObject('budget/a.yaml', 'b', ifMatch: 'nope'),
        throwsA(isA<S3PreconditionFailed>()),
      );
      // If-Match on a key that is gone: AWS and SeaweedFS answer 404 NoSuchKey.
      await expectLater(
        api().putObject('budget/gone.yaml', 'b', ifMatch: 'e'),
        throwsA(isA<S3PreconditionFailed>()),
      );
      await expectLater(
        api().deleteObject('budget/a.yaml', ifMatch: 'nope'),
        throwsA(isA<S3PreconditionFailed>()),
      );
      expect(s3.objects['budget/a.yaml'], 'a');
    });

    test('409 ConditionalRequestConflict is S3PreconditionFailed', () async {
      final conflicting = api(
        client: MockClient(
          (_) async => http.Response(
            '<Error><Code>ConditionalRequestConflict</Code><Message>m</Message></Error>',
            409,
          ),
        ),
      );
      await expectLater(
        conflicting.putObject('a.yaml', 'x', ifMatch: 'e'),
        throwsA(isA<S3PreconditionFailed>()),
      );
    });

    test('404 NoSuchKey without a condition is S3NoSuchKey', () async {
      await expectLater(
        api().getObject('budget/gone.yaml'),
        throwsA(
          isA<S3NoSuchKey>().having((e) => e.key, 'key', 'budget/gone.yaml'),
        ),
      );
    });

    test('501 to a condition is S3ConditionsNotImplemented', () async {
      s3.conditions = ConditionSupport.refused;
      await expectLater(
        api().putObject('budget/a.yaml', 'x', ifNoneMatch: '*'),
        throwsA(isA<S3ConditionsNotImplemented>()),
      );
      expect(await api().putObject('budget/a.yaml', 'x'), isNotNull);
    });

    test('deleteObject deletes, with the condition when given', () async {
      final etag = s3.put('budget/a.yaml', 'a');
      await api().deleteObject('budget/a.yaml', ifMatch: etag);
      expect(s3.objects, isEmpty);
      expect(s3.requests.single.headers['if-match'], '"$etag"');
    });
  });

  group('answers mapped to problems', () {
    test('an unknown key', () async {
      s3.accessKeyId = 'AKIDOTHER';
      await expectLater(
        api(using: settings().copyWith(accessKeyId: 'AKIDFAKE')).listFolder(''),
        throwsA(
          isA<S3KeyRejected>()
              .having((e) => e.reason, 'reason', S3KeyRejection.unknownKey)
              .having((e) => e.accessKeyId, 'id', 'AKIDFAKE'),
        ),
      );
    });

    test('a wrong secret', () async {
      await expectLater(
        api(secret: 'wrong').listFolder(''),
        throwsA(
          isA<S3KeyRejected>().having(
            (e) => e.reason,
            'reason',
            S3KeyRejection.signatureMismatch,
          ),
        ),
      );
    });

    test("Garage's wording of both", () async {
      s3.garageErrors = true;
      await expectLater(
        api(secret: 'wrong').listFolder(''),
        throwsA(
          isA<S3KeyRejected>().having(
            (e) => e.reason,
            'reason',
            S3KeyRejection.signatureMismatch,
          ),
        ),
      );
      s3.accessKeyId = 'GKOTHER';
      await expectLater(
        api(using: settings().copyWith(accessKeyId: 'GKFAKE')).listFolder(''),
        throwsA(
          isA<S3KeyRejected>().having(
            (e) => e.reason,
            'reason',
            S3KeyRejection.unknownKey,
          ),
        ),
      );
    });

    test(
      '401 without an S3 code is a failed request, not a rejected key',
      () async {
        final proxy = api(
          client: MockClient(
            (_) async => http.Response('<html>Login</html>', 401),
          ),
        );
        await expectLater(
          proxy.listFolder(''),
          throwsA(
            isA<RemoteRequestFailed>().having((e) => e.status, 'status', 401),
          ),
        );
      },
    );

    test('401 with an S3 code is a rejected key', () async {
      final unauthorized = api(
        client: MockClient(
          (_) async =>
              http.Response('<Error><Code>Unauthorized</Code></Error>', 401),
        ),
      );
      await expectLater(
        unauthorized.listFolder(''),
        throwsA(
          isA<S3KeyRejected>().having(
            (e) => e.reason,
            'reason',
            S3KeyRejection.unknownKey,
          ),
        ),
      );
    });

    test('a denied request names the operation and the place', () async {
      s3.denied['list'] = {'budget/'};
      s3.denied['read'] = {'budget/'};
      s3.denied['write'] = {'budget/'};
      s3.denied['delete'] = {'budget/'};
      s3.put('budget/a.yaml', 'a');

      Future<void> expectDenied(
        Future<void> request,
        S3Operation operation,
        String key,
      ) => expectLater(
        request,
        throwsA(
          isA<S3AccessDenied>()
              .having((e) => e.operation, 'operation', operation)
              .having((e) => e.bucket, 'bucket', 'family-budget')
              .having((e) => e.key, 'key', key)
              .having((e) => e.detail, 'detail', 'Access Denied.'),
        ),
      );
      await expectDenied(
        api().listFolder('budget/'),
        S3Operation.list,
        'budget/',
      );
      await expectDenied(
        api().getObject('budget/a.yaml'),
        S3Operation.read,
        'budget/a.yaml',
      );
      await expectDenied(
        api().putObject('budget/a.yaml', 'x'),
        S3Operation.write,
        'budget/a.yaml',
      );
      await expectDenied(
        api().deleteObject('budget/a.yaml'),
        S3Operation.delete,
        'budget/a.yaml',
      );
    });

    test('a 403 without a body is a denied request without detail', () async {
      final bare = api(client: MockClient((_) async => http.Response('', 403)));
      await expectLater(
        bare.getObject('a.yaml'),
        throwsA(
          isA<S3AccessDenied>().having((e) => e.detail, 'detail', isNull),
        ),
      );
    });

    test('a skewed clock', () async {
      final skewed = api(
        client: MockClient(
          (_) async => http.Response(
            '<Error><Code>RequestTimeTooSkewed</Code><Message>The difference is too large.</Message></Error>',
            403,
          ),
        ),
      );
      await expectLater(
        skewed.listFolder(''),
        throwsA(isA<S3ClockSkewed>().having((e) => e.host, 'host', 's3.test')),
      );
    });

    test('a missing bucket', () async {
      s3.bucketExists = false;
      await expectLater(
        api().listFolder('budget/'),
        throwsA(
          isA<S3BucketMissing>().having(
            (e) => e.bucket,
            'bucket',
            'family-budget',
          ),
        ),
      );
    });

    test('a wrong region, named in the error', () async {
      await expectLater(
        api(using: settings().copyWith(region: 'us-east-1')).listFolder(''),
        throwsA(
          isA<S3WrongRegion>().having((e) => e.region, 'region', FakeS3.region),
        ),
      );
    });

    test(
      'a redirect naming the region is a wrong region; one without is a redirect',
      () async {
        final regional = api(
          client: MockClient(
            (_) async => http.Response(
              '<Error><Code>PermanentRedirect</Code><Endpoint>b.s3.eu-west-1.amazonaws.com</Endpoint></Error>',
              301,
              headers: {'x-amz-bucket-region': 'eu-west-1'},
            ),
          ),
        );
        await expectLater(
          regional.listFolder(''),
          throwsA(
            isA<S3WrongRegion>().having((e) => e.region, 'region', 'eu-west-1'),
          ),
        );

        final bodyRegion = api(
          client: MockClient(
            (_) async => http.Response(
              '<Error><Code>TemporaryRedirect</Code><Region>eu-west-2</Region></Error>',
              307,
            ),
          ),
        );
        await expectLater(
          bodyRegion.listFolder(''),
          throwsA(
            isA<S3WrongRegion>().having((e) => e.region, 'region', 'eu-west-2'),
          ),
        );

        final elsewhere = api(
          client: MockClient(
            (_) async =>
                http.Response('', 302, headers: {'location': '/login'}),
          ),
        );
        await expectLater(
          elsewhere.listFolder(''),
          throwsA(
            isA<RemoteRedirected>()
                .having((e) => e.provider, 'provider', RemoteProvider.s3)
                .having((e) => e.location, 'location', 'https://s3.test/login'),
          ),
        );
      },
    );

    test('a busy server', () async {
      for (final status in [429, 500, 502, 503, 504]) {
        final busy = api(
          client: MockClient(
            (_) async => http.Response(
              '<Error><Code>SlowDown</Code><Message>Reduce your rate.</Message></Error>',
              status,
            ),
          ),
        );
        await expectLater(
          busy.listFolder(''),
          throwsA(
            isA<RemoteUnreachable>().having(
              (e) => e.reason,
              'reason',
              UnreachableReason.busy,
            ),
          ),
          reason: '$status',
        );
      }
    });

    test('anything else carries the code and the message', () async {
      final failing = api(
        client: MockClient(
          (_) async => http.Response(
            '<Error><Code>InvalidRequest</Code><Message>Bad request.</Message></Error>',
            400,
          ),
        ),
      );
      await expectLater(
        failing.listFolder(''),
        throwsA(
          isA<RemoteRequestFailed>()
              .having((e) => e.provider, 'provider', RemoteProvider.s3)
              .having((e) => e.status, 'status', 400)
              .having(
                (e) => e.detail,
                'detail',
                'InvalidRequest: Bad request.',
              ),
        ),
      );
      final html = api(
        client: MockClient(
          (_) async => http.Response('<html>oops</html>', 400),
        ),
      );
      await expectLater(
        html.listFolder(''),
        throwsA(
          isA<RemoteRequestFailed>().having((e) => e.detail, 'detail', isNull),
        ),
      );
    });
  });

  group('the size of an answer', () {
    /// Answers every request [status] with [body], declaring [declared].
    http.Client answering(String body, {int status = 200, int? declared}) =>
        MockClient.streaming(
          (_, _) async => http.StreamedResponse(
            Stream.value(utf8.encode(body)),
            status,
            contentLength: declared,
          ),
        );

    Matcher tooLarge(int size) => throwsA(
      isA<S3ObjectTooLarge>()
          .having((e) => e.bucket, 'bucket', 'family-budget')
          .having((e) => e.key, 'key', 'budget/a.yaml')
          .having((e) => e.size, 'size', size),
    );

    Matcher unexpected(int limit) => throwsA(
      isA<RemoteUnexpectedAnswer>()
          .having((e) => e.provider, 'provider', RemoteProvider.s3)
          .having(
            (e) => e.detail,
            'detail',
            'an answer of more than $limit bytes',
          ),
    );

    test('an object over the limit is named, as in a listing', () async {
      await expectLater(
        api(
          client: answering('x', declared: s3MaxObjectBytes + 1),
        ).getObject('budget/a.yaml'),
        tooLarge(s3MaxObjectBytes + 1),
      );
      await expectLater(
        api(
          client: answering('x' * (s3MaxObjectBytes + 1)),
        ).getObject('budget/a.yaml'),
        tooLarge(s3MaxObjectBytes + 1),
      );
    });

    test('an object at the limit is read', () async {
      final file = await api(
        client: answering('x' * s3MaxObjectBytes, declared: s3MaxObjectBytes),
      ).getObject('budget/a.yaml');
      expect(file.bytes, hasLength(s3MaxObjectBytes));
    });

    test('a read may ask for less, and still learns why it failed', () async {
      await expectLater(
        api(
          client: answering('x' * 101),
        ).getObject('budget/a.yaml', maxBytes: 100),
        tooLarge(101),
      );
      final gone =
          '<Error><Code>NoSuchKey</Code><Message>${'m' * 500}</Message></Error>';
      await expectLater(
        api(
          client: answering(gone, status: 404),
        ).getObject('budget/a.yaml', maxBytes: 100),
        throwsA(isA<S3NoSuchKey>()),
      );
    });

    test('an error answer over its own limit is an unexpected one', () async {
      await expectLater(
        api(
          client: answering(
            '',
            status: 404,
            declared: maxErrorAnswerBytes + 1,
          ),
        ).getObject('budget/a.yaml'),
        unexpected(maxErrorAnswerBytes),
      );
    });

    test('a listing page over the limit is an unexpected answer', () async {
      await expectLater(
        api(
          client: answering(page(' ' * 1000)),
          maxAnswerBytes: 1000,
        ).listFolder('budget/'),
        unexpected(1000),
      );
    });

    test('a page of 50,000 keys, as old MinIO sends, is read', () async {
      // 383 bytes an entry, the longest names FlatPlan makes.
      final entry =
          '<Contents><Key>budget/${'k' * 80}.yaml</Key>'
          '<LastModified>2026-01-01T00:00:00.000Z</LastModified>'
          '<ETag>&quot;${'e' * 32}&quot;</ETag><Size>1234</Size>'
          '<Owner><ID>${'0' * 64}</ID><DisplayName>minio</DisplayName></Owner>'
          '<StorageClass>STANDARD</StorageClass></Contents>';
      expect(entry.length * 50000, lessThan(S3Api.defaultMaxAnswerBytes));
      final listing = await api(
        client: answering(
          page('<Contents><Key>budget/a.yaml</Key><ETag>e</ETag>'
              '<Size>1</Size></Contents>'),
          declared: entry.length * 50000,
        ),
      ).listFolder('budget/');
      expect(listing.objects, hasLength(1));
    });

    test('pages over the limit together are a partial listing', () async {
      var pages = 0;
      final endless = MockClient((_) async {
        pages++;
        return http.Response(
          page(
            '${' ' * 1000}<NextContinuationToken>t$pages</NextContinuationToken>',
            truncated: true,
          ),
          200,
        );
      });
      final size = page(
        '${' ' * 1000}<NextContinuationToken>t1</NextContinuationToken>',
        truncated: true,
      ).length;

      await expectLater(
        api(
          client: endless,
          maxListingBytes: size * 3,
        ).listFolder('budget/'),
        throwsA(
          isA<S3PartialListing>().having((e) => e.folder, 'folder', 'budget'),
        ),
      );
      expect(pages, 4);
    });

    test('the probe keeps the limits', () {
      final probe = api(maxAnswerBytes: 1000, maxListingBytes: 5000).forProbe();
      expect(probe.maxAnswerBytes, 1000);
      expect(probe.maxListingBytes, 5000);
    });
  });

  group('the network', () {
    test('the deadline aborts the request', () async {
      final hanging = _HangingClient();
      final slow = api(
        timeout: const Duration(milliseconds: 20),
        client: hanging,
      );
      await expectLater(
        slow.putObject('budget/a.yaml', 'x'),
        throwsA(
          isA<RemoteUnreachable>().having(
            (e) => e.reason,
            'reason',
            UnreachableReason.timeout,
          ),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(hanging.aborted, isTrue);
    });

    test('an answer in time is not aborted while it arrives', () async {
      final quick = _HangingClient(
        answer: http.Response('', 200, headers: {'etag': '"e1"'}),
      );
      final etag = await api(
        client: quick,
        timeout: const Duration(seconds: 5),
      ).putObject('budget/a.yaml', 'x');
      expect(etag, 'e1');
      expect(quick.sawAbortTrigger, isTrue);
      expect(quick.triggerFiredBeforeAnswer, isFalse);
    });

    test('a 401 that names a wrong signature or a skewed clock says so, '
        'not "unknown key"', () async {
      S3Api answering401(String code) => api(
        client: MockClient(
          (_) async => http.Response(
            '<Error><Code>$code</Code><Message>m</Message></Error>',
            401,
          ),
        ),
      );
      await expectLater(
        answering401('SignatureDoesNotMatch').listFolder(''),
        throwsA(
          isA<S3KeyRejected>().having(
            (e) => e.reason,
            'reason',
            S3KeyRejection.signatureMismatch,
          ),
        ),
      );
      await expectLater(
        answering401('RequestTimeTooSkewed').listFolder(''),
        throwsA(isA<S3ClockSkewed>()),
      );
      await expectLater(
        answering401('Unauthorized').listFolder(''),
        throwsA(
          isA<S3KeyRejected>().having(
            (e) => e.reason,
            'reason',
            S3KeyRejection.unknownKey,
          ),
        ),
      );
    });

    test('a timeout covers the whole exchange', () async {
      final slow = api(
        timeout: const Duration(milliseconds: 20),
        client: MockClient((_) => Completer<http.Response>().future),
      );
      await expectLater(
        slow.listFolder(''),
        throwsA(
          isA<RemoteUnreachable>().having(
            (e) => e.reason,
            'reason',
            UnreachableReason.timeout,
          ),
        ),
      );
    });

    test('socket, client and HTTP errors are a network failure', () async {
      for (final error in <Object>[
        const SocketException('Connection refused'),
        http.ClientException('closed'),
        const HttpException('bad'),
      ]) {
        final broken = api(client: MockClient((_) async => throw error));
        await expectLater(
          broken.listFolder(''),
          throwsA(
            isA<RemoteUnreachable>()
                .having((e) => e.reason, 'reason', UnreachableReason.network)
                .having((e) => e.host, 'host', 's3.test'),
          ),
          reason: '$error',
        );
      }
    });

    test(
      'a handshake failure is a certificate to trust when the client saw one',
      () async {
        const offer = CertificateRejected(
          host: 's3.test',
          subject: 'CN=s3.test',
          fingerprint: 'AB',
        );
        final pinned = api(
          client: MockClient(
            (_) async => throw const HandshakeException('bad cert'),
          ),
          takeRejected: () => offer,
        );
        await expectLater(pinned.listFolder(''), throwsA(same(offer)));

        final tls = api(
          client: MockClient(
            (_) async => throw const HandshakeException('bad cert'),
          ),
        );
        await expectLater(
          tls.listFolder(''),
          throwsA(
            isA<RemoteUnreachable>().having(
              (e) => e.reason,
              'reason',
              UnreachableReason.tls,
            ),
          ),
        );
      },
    );

    test('redirects are never followed', () async {
      await api().listFolder('');
      expect(s3.requests.single.followRedirects, isFalse);
    });
  });

  test('the signature covers what is sent', () async {
    s3.put('budget/a b.yaml', 'x');
    final listed = await api().listFolder('budget/');
    expect(listed.objects.single.key, 'budget/a b.yaml');
    expect(
      jsonEncode(s3.requests.single.headers.keys.toList()),
      contains('x-amz-content-sha256'),
    );
  });
}

/// A client that keeps every request open until its abort trigger fires,
/// as a stalled connection would, and records the abort; or answers at once
/// with [answer].
class _HangingClient extends http.BaseClient {
  final http.Response? answer;
  bool sawAbortTrigger = false;
  bool aborted = false;

  /// With [answer]: whether the abort trigger fired while the answer was
  /// on its way, which would cut a request that was in time.
  bool? triggerFiredBeforeAnswer;

  _HangingClient({this.answer});

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final trigger = request is http.Abortable ? request.abortTrigger : null;
    sawAbortTrigger = trigger != null;
    final reply = answer;
    if (reply != null) {
      var fired = false;
      unawaited(trigger?.then((_) => fired = true));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      triggerFiredBeforeAnswer = fired;
      return http.StreamedResponse(
        Stream.value(reply.bodyBytes),
        reply.statusCode,
        headers: reply.headers,
      );
    }
    if (trigger == null) return Completer<http.StreamedResponse>().future;
    await trigger;
    aborted = true;
    throw http.RequestAbortedException(request.url);
  }
}
