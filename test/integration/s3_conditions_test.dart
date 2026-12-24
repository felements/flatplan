@Tags(['integration'])
library;

import 'package:flatplan/src/sync/s3/s3_api.dart';
import 'package:flatplan/src/sync/s3/s3_probe.dart';
import 'package:flatplan/src/sync/s3/s3_settings.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/s3_servers.dart';

/// What each probe finding promises, checked against what the server does
/// with a stale condition sent straight through the API.
void main() {
  final servers = S3IntegrationServers.load();

  group('S3 conditions', skip: s3SkipReason(servers), () {
    for (final server in s3ServersToDeclare(servers)) {
      test(
        '${server.target}: the probe says what the server does, and leaves nothing',
        () async {
          final secret = secretOf(server);
          final settings = s3SettingsFor(
            server,
            servers!,
            folder: freshFolder(),
          );
          final api = realApi(settings, secret);

          final findings = await S3WriteProbe(api).run() as S3ProbePassed;
          final left = await api.listFolder(settings.prefix);
          expect(left.objects, isEmpty, reason: 'the probe left an object');
          // Recorded, for the PR and the design's measured table.
          printOnFailure(
            '${server.target}: put If-None-Match ${findings.putIfNoneMatch.name}, '
            'put If-Match ${findings.putIfMatch.name}, delete If-Match ${findings.deleteIfMatch.name}',
          );

          final key = settings.keyOf('x.yaml');
          Future<String> content() async =>
              String.fromCharCodes((await api.getObject(key)).bytes);

          await api.putObject(key, 'base');
          final createOver = api.putObject(
            key,
            'created over',
            ifNoneMatch: '*',
          );
          switch (findings.putIfNoneMatch) {
            case S3Condition.honoured:
              await expectLater(
                createOver,
                throwsA(isA<S3PreconditionFailed>()),
              );
              expect(await content(), 'base');
            case S3Condition.ignored:
              await createOver;
              expect(await content(), 'created over');
              await api.putObject(key, 'base');
            case S3Condition.refused:
              await expectLater(createOver, throwsA(anything));
          }

          final staleUpdate = api.putObject(
            key,
            'stale update',
            ifMatch: S3WriteProbe.bogusEtag,
          );
          switch (findings.putIfMatch) {
            case S3Condition.honoured:
              await expectLater(
                staleUpdate,
                throwsA(isA<S3PreconditionFailed>()),
              );
              expect(await content(), 'base');
            case S3Condition.ignored:
              await staleUpdate;
              expect(await content(), 'stale update');
            case S3Condition.refused:
              await expectLater(staleUpdate, throwsA(anything));
          }

          final staleDelete = api.deleteObject(
            key,
            ifMatch: S3WriteProbe.bogusEtag,
          );
          switch (findings.deleteIfMatch) {
            case S3Condition.honoured:
              await expectLater(
                staleDelete,
                throwsA(isA<S3PreconditionFailed>()),
              );
              expect(
                (await api.listFolder(
                  settings.prefix,
                )).objects.map((o) => o.key),
                [key],
              );
            case S3Condition.ignored:
              await staleDelete;
              expect((await api.listFolder(settings.prefix)).objects, isEmpty);
            case S3Condition.refused:
              await expectLater(staleDelete, throwsA(anything));
          }

          // Measured on 2026-12-24 (the design's appendix A).
          final expected = switch (server.target) {
            'seaweedfs' => S3Condition.honoured,
            'garage' => S3Condition.ignored,
            _ => null,
          };
          if (expected != null) {
            expect([
              findings.putIfNoneMatch,
              findings.putIfMatch,
              findings.deleteIfMatch,
            ], everyElement(expected));
          }
        },
      );
    }
  });
}
