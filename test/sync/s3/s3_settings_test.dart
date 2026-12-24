import 'package:flatplan/src/sync/s3/s3_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const aws = S3Settings(
    endpoint: 'https://s3.eu-central-1.amazonaws.com',
    region: 'eu-central-1',
    bucket: 'family-budget',
    folder: 'budget',
    addressing: S3Addressing.virtualHost,
    accessKeyId: 'AKIDEXAMPLE',
  );

  test('round-trips through the settings map', () {
    final full = aws.copyWith(
      certFingerprint: 'AB:CD',
      markerId: '0123456789abcdef0123456789abcdef',
      markerEtag: 'e1',
      putIfMatch: S3Condition.honoured,
      putIfNoneMatch: S3Condition.ignored,
      deleteIfMatch: S3Condition.refused,
    );
    final map = full.toSettings();
    expect(map, {
      'endpoint': 'https://s3.eu-central-1.amazonaws.com',
      'region': 'eu-central-1',
      'bucket': 'family-budget',
      'folder': 'budget',
      'addressing': 'virtual_host',
      'access_key_id': 'AKIDEXAMPLE',
      'cert_fingerprint': 'AB:CD',
      'marker_id': '0123456789abcdef0123456789abcdef',
      'marker_etag': 'e1',
      'put_if_match': 'honoured',
      'put_if_none_match': 'ignored',
      'delete_if_match': 'refused',
    });
    final back = S3Settings.fromSettings(map);
    expect(back.toSettings(), map);
    expect(back.deleteIfMatch, S3Condition.refused);
    expect(back.allConditionsHonoured, isFalse);
  });

  test('a finding that is absent or unknown reads as ignored', () {
    final map = aws.toSettings()
      ..remove('put_if_match')
      ..['delete_if_match'] = 'from-the-future';
    final read = S3Settings.fromSettings(map);
    expect(read.putIfMatch, S3Condition.ignored);
    expect(read.deleteIfMatch, S3Condition.ignored);
  });

  test('every condition honoured', () {
    expect(aws.allConditionsHonoured, isFalse);
    expect(
      aws
          .copyWith(
            putIfMatch: S3Condition.honoured,
            putIfNoneMatch: S3Condition.honoured,
            deleteIfMatch: S3Condition.honoured,
          )
          .allConditionsHonoured,
      isTrue,
    );
  });

  test(
    'copyWith replaces the key, keeps the location and can drop the pin',
    () {
      final pinned = aws.copyWith(certFingerprint: 'AB');
      final other = pinned.copyWith(accessKeyId: 'AKIDOTHER');
      expect(other.accessKeyId, 'AKIDOTHER');
      expect(other.bucket, aws.bucket);
      expect(other.certFingerprint, 'AB');
      expect(
        other.copyWith(clearCertFingerprint: true).certFingerprint,
        isNull,
      );
    },
  );

  group('endpoint', () {
    test('trims, drops trailing slashes and defaults to https', () {
      expect(
        S3Settings.normalizeEndpoint('  s3.example.com/ '),
        'https://s3.example.com',
      );
      expect(
        S3Settings.normalizeEndpoint('http://10.0.0.5:3900//'),
        'http://10.0.0.5:3900',
      );
      expect(S3Settings.normalizeEndpoint(''), '');
    });

    test('is http or https with a host and nothing else', () {
      expect(S3Settings.isValidEndpoint('https://s3.example.com'), isTrue);
      expect(S3Settings.isValidEndpoint('http://localhost:9444'), isTrue);
      expect(S3Settings.isValidEndpoint('https://[::1]:9000'), isTrue);
      expect(S3Settings.isValidEndpoint('https://example.com/s3'), isFalse);
      expect(S3Settings.isValidEndpoint('ftp://s3.example.com'), isFalse);
      expect(S3Settings.isValidEndpoint('https://'), isFalse);
      expect(S3Settings.isValidEndpoint('https://s3.example.com?x=1'), isFalse);
      expect(S3Settings.isValidEndpoint('https://s3.example.com#x'), isFalse);
      expect(
        S3Settings.isValidEndpoint('https://user@s3.example.com'),
        isFalse,
      );
    });

    test('names the region where the host does', () {
      expect(
        S3Settings.regionFor('https://s3.eu-west-3.amazonaws.com'),
        'eu-west-3',
      );
      expect(
        S3Settings.regionFor('https://s3.dualstack.eu-west-3.amazonaws.com'),
        'eu-west-3',
      );
      expect(
        S3Settings.regionFor('https://s3.us-west-004.backblazeb2.com'),
        'us-west-004',
      );
      expect(
        S3Settings.regionFor('https://0123abc.r2.cloudflarestorage.com'),
        'auto',
      );
      expect(
        S3Settings.regionFor('https://0123abc.eu.r2.cloudflarestorage.com'),
        'auto',
      );
      expect(S3Settings.regionFor('https://s3.amazonaws.com'), 'us-east-1');
      expect(S3Settings.regionFor('http://localhost:9444'), isNull);
      expect(S3Settings.regionFor('not a url'), isNull);
    });
  });

  group('folder', () {
    test('trims slashes and collapses repeated ones', () {
      expect(S3Settings.normalizeFolder(' /budget/ '), 'budget');
      expect(S3Settings.normalizeFolder('family//budget'), 'family/budget');
      expect(S3Settings.normalizeFolder('/'), '');
    });

    test('a dot segment is not a folder', () {
      expect(S3Settings.isValidFolder('budget'), isTrue);
      expect(S3Settings.isValidFolder(''), isTrue);
      expect(S3Settings.isValidFolder('a/b.c'), isTrue);
      expect(S3Settings.isValidFolder('a/./b'), isFalse);
      expect(S3Settings.isValidFolder('..'), isFalse);
      expect(S3Settings.isValidFolder('a/..'), isFalse);
    });
  });

  test('a bucket name has only letters, digits, dots, dashes and '
      'underscores, and cannot move the request elsewhere', () {
    for (final bucket in [
      'family-budget',
      'my.bucket',
      'Old_Bucket',
      'a',
      '...',
    ]) {
      expect(S3Settings.isValidBucket(bucket), isTrue, reason: bucket);
    }
    for (final bucket in [
      '',
      '.',
      '..',
      'a/b',
      'a b',
      'a#b',
      'a?b',
      'a@evil.example',
      'a:443',
      'a%2Fb',
      'бюджет',
      'a\nb',
    ]) {
      expect(S3Settings.isValidBucket(bucket), isFalse, reason: bucket);
    }
  });

  group('addressing', () {
    test('virtual-hosted style is the default only for AWS endpoints', () {
      expect(
        S3Settings.defaultAddressingFor(
          'https://s3.eu-central-1.amazonaws.com',
        ),
        S3Addressing.virtualHost,
      );
      expect(
        S3Settings.defaultAddressingFor('https://s3.amazonaws.com'),
        S3Addressing.virtualHost,
      );
      expect(
        S3Settings.defaultAddressingFor(
          'https://0123.r2.cloudflarestorage.com',
        ),
        S3Addressing.path,
      );
      expect(
        S3Settings.defaultAddressingFor('http://localhost:9444'),
        S3Addressing.path,
      );
      expect(
        S3Settings.defaultAddressingFor('https://notamazonaws.com'),
        S3Addressing.path,
      );
    });

    test(
      'virtual-hosted style needs a host name the bucket can go in front of',
      () {
        S3VirtualHostProblem? problem(String endpoint, String bucket) =>
            S3Settings.virtualHostProblem(endpoint, bucket);
        expect(problem('https://s3.amazonaws.com', 'family-budget'), isNull);
        expect(problem('http://s3.garage.localhost:9444', 'flatplan'), isNull);
        expect(
          problem('http://localhost:9444', 'flatplan'),
          S3VirtualHostProblem.ipOrLocalhost,
        );
        expect(
          problem('http://10.0.0.5:3900', 'flatplan'),
          S3VirtualHostProblem.ipOrLocalhost,
        );
        expect(
          problem('http://[::1]:3900', 'flatplan'),
          S3VirtualHostProblem.ipOrLocalhost,
        );
        expect(
          problem('https://s3.amazonaws.com', 'my.bucket'),
          S3VirtualHostProblem.dottedBucketOverHttps,
        );
        expect(problem('http://s3.lan', 'my.bucket'), isNull);
        expect(
          problem('https://s3.amazonaws.com', 'MyBucket'),
          S3VirtualHostProblem.capitals,
        );
        expect(
          problem('https://s3.amazonaws.com', 'my_bucket'),
          S3VirtualHostProblem.capitals,
        );
      },
    );
  });

  group('request host and keys', () {
    test('virtual-hosted style puts the bucket in the host', () {
      expect(aws.requestHost, 'family-budget.s3.eu-central-1.amazonaws.com');
      expect(
        aws.keyOf('2026-09-september.yaml'),
        'budget/2026-09-september.yaml',
      );
      expect(aws.prefix, 'budget/');
      expect(aws.markerKey, 'budget/.flatplan-vault');
    });

    test('path style keeps the endpoint host', () {
      final local = aws.copyWith(
        addressing: S3Addressing.path,
        endpoint: 'http://localhost:9444',
      );
      expect(local.requestHost, 'localhost');
    });

    test('the bucket root has an empty prefix', () {
      final root = aws.copyWith(folder: '');
      expect(root.prefix, '');
      expect(root.keyOf('a.yaml'), 'a.yaml');
      expect(root.markerKey, '.flatplan-vault');
    });
  });

  test('the location line names the endpoint host, bucket and folder', () {
    expect(
      aws.locationLine,
      's3.eu-central-1.amazonaws.com · family-budget/budget',
    );
    expect(
      aws.copyWith(folder: '').locationLine,
      's3.eu-central-1.amazonaws.com · family-budget',
    );
  });
}
