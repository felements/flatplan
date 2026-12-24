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
  S3FolderChanged(
    bucket: 'b',
    folder: 'budget',
    change: S3FolderChange.markerMissing,
  ),
  S3FolderChanged(
    bucket: 'b',
    folder: '',
    change: S3FolderChange.markerReplaced,
  ),
  S3ObjectTooLarge(
    bucket: 'b',
    key: 'budget/photos.zip',
    size: 12 * 1024 * 1024 + 1,
  ),
  S3ObjectNotText(bucket: 'b', key: 'budget/receipt.jpg'),
  S3UnexpectedAnswer(
    fault: S3AnswerFault.notAListing,
    value: 'ListAllMyBucketsResult',
  ),
  S3UnexpectedAnswer(fault: S3AnswerFault.noTruncationFlag),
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
        {
          'kind': 's3_folder_changed',
          'bucket': 'b',
          'folder': 'f',
          'change': 'gone',
        },
        {
          'kind': 's3_object_too_large',
          'bucket': 'b',
          'key': 'k',
          'size': '12',
        },
        {'kind': 's3_object_not_text', 'bucket': 'b'},
        {'kind': 's3_unexpected_answer'},
        {'kind': 's3_unexpected_answer', 'fault': 'noSuchFault'},
      ]) {
        final problem = SyncProblem.fromJson(damaged);
        expect(problem, isA<UnknownSyncProblem>(), reason: '$damaged');
        expect((problem! as UnknownSyncProblem).detail, isNull);
      }
    });

    test('every one but an unreadable answer needs the user', () {
      for (final problem in _samples) {
        expect(
          problem.needsAttention,
          problem is! S3UnexpectedAnswer,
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
        'The S3 server did not accept the signature of the access key AKIDX: the secret key is wrong, '
        'or a proxy changes the requests. Check the key in the vault settings.',
      );
      expect(
        text(_samples[2]),
        'The access key may not list b/budget. Give it that permission, or check the key in the vault settings.',
      );
      expect(
        text(_samples[3]),
        'The access key may not write b/budget/a.yaml (Forbidden: Operation is not allowed for this key). '
        'Give it that permission, or check the key in the vault settings.',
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
        'Bucket b is in region eu-central-1. Create a new vault with that region and its endpoint.',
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
        'The server listed b/budget only in part, so FlatPlan will not sync it. '
        'Check the server, or use a folder with fewer files.',
      );
      expect(
        text(const S3PartialListing(bucket: 'b', folder: '')),
        startsWith('The server listed b only in part,'),
      );
      expect(
        text(_samples[9]),
        'The marker file .flatplan-vault is gone from b/budget: the folder was emptied or replaced, '
        'a lifecycle rule expired its files, or the key now sees another bucket. FlatPlan will not '
        'sync it, so nothing is removed from this device. Turn off any lifecycle rule that expires '
        "the folder's files, then create a new vault for the folder.",
      );
      expect(
        text(_samples[10]),
        'b now belongs to another vault: its marker file .flatplan-vault changed. '
        'FlatPlan will not sync it. Create a new vault for the folder.',
      );
      expect(
        text(_samples[11]),
        'b/budget/photos.zip is 13 MB, larger than any file FlatPlan writes. '
        "Move it out of the vault's folder.",
      );
      expect(
        text(_samples[12]),
        'b/budget/receipt.jpg is not a text file, so it cannot be a budget file. '
        "Move it out of the vault's folder.",
      );
      expect(
        text(_samples[13]),
        "The server answered with ListAllMyBucketsResult instead of the folder's listing. "
        'Check the endpoint and addressing. FlatPlan does not sync with an answer it cannot trust.',
      );
      expect(
        text(_samples[14]),
        "The server's listing does not say whether more of it follows. "
        'FlatPlan does not sync with an answer it cannot trust.',
      );
    });

    test('every answer fault has a sentence of its own', () {
      final texts = {
        for (final fault in S3AnswerFault.values)
          text(S3UnexpectedAnswer(fault: fault, value: 'v')),
      };
      expect(texts, hasLength(S3AnswerFault.values.length));
      expect(texts, everyElement(isNot(contains("cannot be read."))));
    });

    test('an answer fault needs no attention beyond the next sync, like '
        'any unexpected answer', () {
      expect(
        const S3UnexpectedAnswer(fault: S3AnswerFault.otherBucket),
        isNot(isA<RemoteNeedsAttention>()),
      );
    });

    test('a quoted detail loses its own full stop, not a dotted name', () {
      expect(inParentheses('Access Denied.'), 'Access Denied');
      expect(inParentheses(' Forbidden. '), 'Forbidden');
      expect(inParentheses('see ..'), 'see ..');
      expect(inParentheses('no stop'), 'no stop');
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
