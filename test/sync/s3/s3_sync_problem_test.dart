import 'dart:convert';

import 'package:flatplan/src/components/sync_texts.dart';
import 'package:flatplan/src/sync/sync_problem.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/localized_app.dart';

/// One of every S3 variant, with a branch of each optional field.
const _samples = <SyncProblem>[
  S3KeyRejected(reason: S3KeyRejection.unknownKey, accessKeyId: 'AKIDX'),
  S3KeyRejected(reason: S3KeyRejection.signatureMismatch, accessKeyId: 'AKIDX'),
  S3AccessDenied(operation: S3Operation.list, bucket: 'b', key: 'budget/'),
  S3AccessDenied(
    operation: S3Operation.write,
    bucket: 'b',
    key: 'budget/a.yaml',
    detail: 'Forbidden: Operation is not allowed for this key.',
  ),
  S3BucketMissing(bucket: 'b'),
  S3WrongRegion(bucket: 'b', region: 'eu-central-1'),
  S3WrongRegion(bucket: 'b'),
  S3ClockSkewed(host: 's3.test'),
  S3PartialListing(bucket: 'b', folder: 'budget'),
];

void main() {
  group('the stored form', () {
    for (final problem in _samples) {
      test('${jsonEncode(problem.toJson())} round-trips', () {
        final read = SyncProblem.fromJson(
          jsonDecode(jsonEncode(problem.toJson())),
        );

        expect(read.runtimeType, problem.runtimeType);
        expect(read!.toJson(), problem.toJson());
        expect(read, problem);
      });
    }

    test('names its kind with snake_case fields and enums by name', () {
      expect(
        const S3AccessDenied(
          operation: S3Operation.delete,
          bucket: 'b',
          key: 'k',
          detail: 'd',
        ).toJson(),
        {
          'kind': 's3_access_denied',
          'operation': 'delete',
          'bucket': 'b',
          'key': 'k',
          'detail': 'd',
        },
      );
      expect(
        const S3KeyRejected(
          reason: S3KeyRejection.unknownKey,
          accessKeyId: 'A',
        ).toJson(),
        {
          'kind': 's3_key_rejected',
          'reason': 'unknownKey',
          'access_key_id': 'A',
        },
      );
    });

    test('a missing field is an unknown problem without detail', () {
      for (final damaged in [
        {'kind': 's3_key_rejected', 'reason': 'unknownKey'},
        {'kind': 's3_access_denied', 'operation': 'read', 'bucket': 'b'},
        {
          'kind': 's3_access_denied',
          'operation': 'rename',
          'bucket': 'b',
          'key': 'k',
        },
        {'kind': 's3_bucket_missing'},
        {'kind': 's3_clock_skewed'},
        {'kind': 's3_partial_listing', 'bucket': 'b'},
      ]) {
        final problem = SyncProblem.fromJson(damaged);
        expect(problem, isA<UnknownSyncProblem>(), reason: '$damaged');
        expect((problem! as UnknownSyncProblem).detail, isNull);
      }
    });

    test('every one but a partial listing needs the user', () {
      for (final problem in _samples) {
        expect(
          problem.needsAttention,
          problem is! S3PartialListing,
          reason: '$problem',
        );
      }
    });

    test('S3 is a provider of its own', () {
      expect(RemoteProvider.values.byName('s3'), RemoteProvider.s3);
      const failed = RemoteRequestFailed(
        provider: RemoteProvider.s3,
        status: 500,
        detail: 'InternalError: x',
      );
      expect(SyncProblem.fromJson(failed.toJson()), failed);
    });
  });

  group('the English text', () {
    String text(SyncProblem p) => syncProblemText(enL10n, p);

    test('names the key, the bucket and the place', () {
      expect(
        text(_samples[0]),
        'The S3 server does not know the access key AKIDX. Replace it in the vault settings.',
      );
      expect(
        text(_samples[1]),
        'The S3 server rejected the secret key of AKIDX. Replace the key in the vault settings.',
      );
      expect(
        text(_samples[2]),
        'The access key may not list b/budget. Give it that permission, or replace it in the vault settings.',
      );
      expect(
        text(_samples[3]),
        'The access key may not write b/budget/a.yaml (Forbidden: Operation is not allowed for this key.). '
        'Give it that permission, or replace it in the vault settings.',
      );
      expect(
        text(
          const S3AccessDenied(
            operation: S3Operation.delete,
            bucket: 'b',
            key: 'old.yaml',
          ),
        ),
        startsWith('The access key may not delete b/old.yaml.'),
      );
      expect(
        text(
          const S3AccessDenied(
            operation: S3Operation.list,
            bucket: 'b',
            key: '',
          ),
        ),
        startsWith('The access key may not list b.'),
      );
      expect(
        text(_samples[4]),
        'Bucket b was not found. It may have been deleted, or the access key cannot see it.',
      );
      expect(
        text(_samples[5]),
        'Bucket b is in region eu-central-1. Create a new vault with that region.',
      );
      expect(
        text(_samples[6]),
        startsWith('The server sends bucket b to another address.'),
      );
      expect(
        text(_samples[7]),
        startsWith(
          "s3.test refused the request because this device's clock is wrong.",
        ),
      );
      expect(
        text(_samples[8]),
        'The server listed b/budget only in part, so FlatPlan will not sync it.',
      );
      expect(
        text(const S3PartialListing(bucket: 'b', folder: '')),
        'The server listed b only in part, so FlatPlan will not sync it.',
      );
    });

    test('a shared problem from S3 reads as from any server', () {
      expect(
        text(
          const RemoteUnexpectedAnswer(
            provider: RemoteProvider.s3,
            detail: 'no ETag',
          ),
        ),
        'Unexpected answer from the server: no ETag',
      );
    });
  });
}
