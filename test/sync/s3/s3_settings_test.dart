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
    final pinned = aws.copyWith(
      certFingerprint: 'AB:CD',
      conditionalWrites: false,
    );
    final map = pinned.toSettings();
    expect(map, {
      'endpoint': 'https://s3.eu-central-1.amazonaws.com',
      'region': 'eu-central-1',
      'bucket': 'family-budget',
      'folder': 'budget',
      'addressing': 'virtual_host',
      'access_key_id': 'AKIDEXAMPLE',
      'cert_fingerprint': 'AB:CD',
      'conditional_writes': false,
    });
    final back = S3Settings.fromSettings(map);
    expect(back.toSettings(), map);
    expect(back.conditionalWrites, isFalse);
    expect(back.certFingerprint, 'AB:CD');
  });

  test('a settings map without conditional_writes reads it as true', () {
    final map = aws.toSettings()..remove('conditional_writes');
    expect(S3Settings.fromSettings(map).conditionalWrites, isTrue);
  });

  test('copyWith replaces the key and keeps the location', () {
    final other = aws.copyWith(accessKeyId: 'AKIDOTHER');
    expect(other.accessKeyId, 'AKIDOTHER');
    expect(other.bucket, aws.bucket);
    expect(other.folder, aws.folder);
    expect(other.endpoint, aws.endpoint);
  });

  group('normalizeEndpoint', () {
    test('trims, drops trailing slashes and defaults to https', () {
      expect(
        S3Settings.normalizeEndpoint('  s3.example.com/ '),
        'https://s3.example.com',
      );
      expect(
        S3Settings.normalizeEndpoint('http://10.0.0.5:3900//'),
        'http://10.0.0.5:3900',
      );
      expect(
        S3Settings.normalizeEndpoint('https://example.com/s3/'),
        'https://example.com/s3',
      );
    });

    test(
      'an endpoint must be http or https with a host and nothing after the path',
      () {
        expect(S3Settings.isValidEndpoint('https://s3.example.com'), isTrue);
        expect(S3Settings.isValidEndpoint('http://localhost:9444'), isTrue);
        expect(S3Settings.isValidEndpoint('https://example.com/s3'), isTrue);
        expect(S3Settings.isValidEndpoint('ftp://s3.example.com'), isFalse);
        expect(S3Settings.isValidEndpoint('https://'), isFalse);
        expect(
          S3Settings.isValidEndpoint('https://s3.example.com?x=1'),
          isFalse,
        );
        expect(S3Settings.isValidEndpoint('https://s3.example.com#x'), isFalse);
      },
    );
  });

  group('normalizeFolder', () {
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

  test('a bucket name has no slash or whitespace', () {
    expect(S3Settings.isValidBucket('family-budget'), isTrue);
    expect(S3Settings.isValidBucket('my.bucket'), isTrue);
    expect(S3Settings.isValidBucket(''), isFalse);
    expect(S3Settings.isValidBucket('a/b'), isFalse);
    expect(S3Settings.isValidBucket('a b'), isFalse);
  });

  test('virtual-hosted style is the default only for AWS endpoints', () {
    expect(
      S3Settings.defaultAddressingFor('https://s3.eu-central-1.amazonaws.com'),
      S3Addressing.virtualHost,
    );
    expect(
      S3Settings.defaultAddressingFor('https://s3.amazonaws.com'),
      S3Addressing.virtualHost,
    );
    expect(
      S3Settings.defaultAddressingFor('https://0123.r2.cloudflarestorage.com'),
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

  group('request host and keys', () {
    test('virtual-hosted style puts the bucket in the host', () {
      expect(aws.requestHost, 'family-budget.s3.eu-central-1.amazonaws.com');
      expect(
        aws.keyOf('2026-09-september.yaml'),
        'budget/2026-09-september.yaml',
      );
      expect(aws.prefix, 'budget/');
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
