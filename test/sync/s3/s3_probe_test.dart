import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flatplan/src/sync/s3/s3_api.dart';
import 'package:flatplan/src/sync/s3/s3_probe.dart';
import 'package:flatplan/src/sync/s3/s3_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'fake_s3.dart';

const probeName = '.flatplan-probe-0011223344556677';
const probeKey = 'budget/$probeName';

void main() {
  late FakeS3 s3;

  setUp(() => s3 = FakeS3());

  S3Api api() => S3Api(
    client: s3.client,
    settings: S3Settings(
      endpoint: FakeS3.endpoint,
      region: FakeS3.region,
      bucket: s3.bucket,
      folder: 'budget',
      addressing: S3Addressing.path,
      accessKeyId: s3.accessKeyId,
    ),
    secretAccessKey: s3.secretAccessKey,
  );

  Future<S3ProbeOutcome> probe() =>
      S3WriteProbe(api(), objectName: probeName).run();

  List<String> trace() => [
    for (final r in s3.requests)
      [
        r.method,
        if (r.headers['if-none-match'] case final v?) 'If-None-Match: $v',
        if (r.headers['if-match'] case final v?) 'If-Match: $v',
      ].join(' '),
  ];

  const bogus = '"${S3WriteProbe.bogusEtag}"';

  test('a random object name under the folder, starting with a dot', () {
    final key = S3WriteProbe(api()).key;
    expect(key, matches(RegExp(r'^budget/\.flatplan-probe-[0-9a-f]{16}$')));
    expect(S3WriteProbe(api()).key, isNot(key));
  });

  test(
    'a server that checks every condition: all honoured, the object deleted with its ETag',
    () async {
      final outcome = await probe() as S3ProbePassed;

      expect([
        outcome.putIfNoneMatch,
        outcome.putIfMatch,
        outcome.deleteIfMatch,
      ], everyElement(S3Condition.honoured));
      // Each If-Match is proven both ways: refused when wrong, let through
      // with the ETag the listing shows, which is what the store sends.
      expect(trace(), [
        'PUT If-None-Match: *',
        'PUT If-None-Match: *',
        'PUT If-Match: $bogus',
        'GET',
        startsWith('PUT If-Match: "'),
        'DELETE If-Match: $bogus',
        'GET',
        startsWith('DELETE If-Match: "'),
      ]);
      expect(s3.requests[4].headers['if-match'], isNot(bogus));
      expect(s3.requests.last.headers['if-match'], isNot(bogus));
      expect(s3.objects.containsKey(probeKey), isFalse);
    },
  );

  test(
    'a server that ignores them, like Garage: all ignored, the bogus delete removes the object',
    () async {
      s3.conditions = ConditionSupport.ignored;
      final outcome = await probe() as S3ProbePassed;

      expect([
        outcome.putIfNoneMatch,
        outcome.putIfMatch,
        outcome.deleteIfMatch,
      ], everyElement(S3Condition.ignored));
      expect(trace(), [
        'PUT If-None-Match: *',
        'PUT If-None-Match: *',
        'PUT If-Match: $bogus',
        'DELETE If-Match: $bogus',
      ]);
      expect(s3.objects.containsKey(probeKey), isFalse);
    },
  );

  for (final status in [501, 400, 405]) {
    test(
      'a server refusing them with $status: all refused, written and deleted plainly',
      () async {
        s3
          ..conditions = ConditionSupport.refused
          ..refusalStatus = status;
        final outcome = await probe() as S3ProbePassed;

        expect([
          outcome.putIfNoneMatch,
          outcome.putIfMatch,
          outcome.deleteIfMatch,
        ], everyElement(S3Condition.refused));
        expect(trace(), [
          'PUT If-None-Match: *',
          'PUT',
          'PUT If-Match: $bogus',
          'DELETE If-Match: $bogus',
          'DELETE',
        ]);
        expect(s3.objects.containsKey(probeKey), isFalse);
      },
    );
  }

  test('a server whose DELETE ignores If-Match while PUT checks it', () async {
    s3.deleteConditions = false;
    final outcome = await probe() as S3ProbePassed;

    expect(outcome.putIfMatch, S3Condition.honoured);
    expect(outcome.deleteIfMatch, S3Condition.ignored);
    expect(s3.objects.containsKey(probeKey), isFalse);
  });

  test('a server whose DELETE refuses If-Match while PUT checks it', () async {
    s3.refuseDeleteConditions = true;
    final outcome = await probe() as S3ProbePassed;

    expect(outcome.putIfMatch, S3Condition.honoured);
    expect(outcome.deleteIfMatch, S3Condition.refused);
    expect(trace().last, 'DELETE');
    expect(s3.objects.containsKey(probeKey), isFalse);
  });

  test('a read-only key: nothing else is sent and nothing is left', () async {
    s3.denied['write'] = {'budget/'};
    final outcome = await probe();

    expect(
      outcome,
      isA<S3ProbeReadOnly>().having(
        (o) => o.detail,
        'detail',
        'Access Denied.',
      ),
    );
    expect(trace(), ['PUT If-None-Match: *']);
    expect(s3.objects, isEmpty);
  });

  test('a read-only key on a server refusing conditions', () async {
    s3
      ..conditions = ConditionSupport.refused
      ..denied['write'] = {'budget/'};
    // Whether the server checks the permission or the condition first, the
    // key reads as read-only and nothing is left.
    expect(await probe(), isA<S3ProbeReadOnly>());
    expect(trace().every((r) => r.startsWith('PUT')), isTrue);
    expect(s3.objects, isEmpty);
  });

  test(
    'a key that cannot delete: the object stays, named by the outcome',
    () async {
      s3.denied['delete'] = {'budget/'};
      final outcome = await probe();

      expect(
        outcome,
        isA<S3ProbeCannotDelete>().having(
          (o) => o.detail,
          'detail',
          'Access Denied.',
        ),
      );
      expect(s3.objects.containsKey(probeKey), isTrue);
    },
  );

  test('a 403 to a condition alone reads as a refused condition', () async {
    s3.override = (request) =>
        request.headers['if-match'] == bogus && request.method == 'PUT'
        ? http.Response(
            '<Error><Code>AccessDenied</Code><Message>Denied by policy</Message></Error>',
            403,
          )
        : null;
    final outcome = await probe() as S3ProbePassed;
    expect(outcome.putIfMatch, S3Condition.refused);
    expect(outcome.putIfNoneMatch, S3Condition.honoured);
  });

  test(
    'a failure after the first write cleans up once, then the failure shows',
    () async {
      s3.override = (request) =>
          request.headers['if-match'] == bogus && request.method == 'PUT'
          ? http.Response('<Error><Code>InternalError</Code></Error>', 503)
          : null;
      await expectLater(probe(), throwsA(isA<RemoteUnreachable>()));
      expect(trace().last, 'DELETE');
      expect(s3.objects.containsKey(probeKey), isFalse);
    },
  );

  test(
    'a failed cleanup leaves the object and still shows the first failure',
    () async {
      s3.denied['delete'] = {'budget/'};
      s3.override = (request) =>
          request.headers['if-match'] == bogus && request.method == 'PUT'
          ? http.Response('<Error><Code>InternalError</Code></Error>', 503)
          : null;
      await expectLater(probe(), throwsA(isA<RemoteUnreachable>()));
      expect(s3.objects.containsKey(probeKey), isTrue);
    },
  );

  test('a refused key is that problem, before anything is written', () async {
    s3.override = (request) => http.Response(
      '<Error><Code>InvalidAccessKeyId</Code><Message>No such key.</Message></Error>',
      403,
    );
    await expectLater(probe(), throwsA(isA<S3KeyRejected>()));
    expect(s3.objects, isEmpty);
  });

  test('a put answer without an ETag: the listing\'s ETag proves each '
      'condition, and the object goes', () async {
    s3.omitPutEtag = true;
    final outcome = await probe() as S3ProbePassed;
    expect(outcome.putIfMatch, S3Condition.honoured);
    expect(outcome.deleteIfMatch, S3Condition.honoured);
    expect(trace().last, startsWith('DELETE If-Match: "'));
    expect(s3.objects.containsKey(probeKey), isFalse);
  });

  test('a server that answers 412 to every If-Match, the right ETag too: '
      'neither If-Match is sent at sync, and the object goes', () async {
    s3.override = (request) =>
        request.headers.containsKey('if-match') &&
            request.headers['if-match'] != '"${S3WriteProbe.bogusEtag}"'
        ? http.Response('<Error><Code>PreconditionFailed</Code></Error>', 412)
        : null;
    final outcome = await probe() as S3ProbePassed;

    expect(outcome.putIfNoneMatch, S3Condition.honoured);
    expect(outcome.putIfMatch, S3Condition.refused);
    expect(outcome.deleteIfMatch, S3Condition.refused);
    expect(trace().last, 'DELETE');
    expect(s3.objects.containsKey(probeKey), isFalse);
  });

  test('a fresh random name that "already exists" is a typed answer fault, '
      'and nothing is left', () async {
    s3.override = (request) => request.method == 'PUT'
        ? http.Response('<Error><Code>PreconditionFailed</Code></Error>', 412)
        : null;
    await expectLater(
      probe(),
      throwsA(
        isA<S3UnexpectedAnswer>().having(
          (e) => e.fault,
          'fault',
          S3AnswerFault.probeObjectExists,
        ),
      ),
    );
    expect(s3.objects.containsKey(probeKey), isFalse);
    expect(trace(), ['PUT If-None-Match: *']);
  });
}
