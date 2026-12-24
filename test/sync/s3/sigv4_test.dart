import 'dart:convert';
import 'dart:io';

import 'package:flatplan/src/sync/s3/sigv4.dart';
import 'package:flutter_test/flutter_test.dart';

/// AWS's own signing test suite (awslabs/aws-c-auth,
/// tests/aws-signing-test-suite/v4), copied verbatim on 2026-12-24. Service
/// "service", region us-east-1, 2015-08-30T12:36:00Z.
const _suiteKeyId = 'AKIDEXAMPLE';
const _suiteSecret = 'wJalrXUtnFEMI/K7MDENG+bPxRfiCYEXAMPLEKEY';
final _suiteTime = DateTime.utc(2015, 8, 30, 12, 36);
const _emptyHash =
    'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855';

void main() {
  group('AWS signing test suite', () {
    final signer = SigV4Signer(
      accessKeyId: _suiteKeyId,
      secretAccessKey: _suiteSecret,
      region: 'us-east-1',
      service: 'service',
      now: () => _suiteTime,
    );

    test('get-vanilla', () {
      final canonical = signer.canonicalRequest(
        method: 'GET',
        uri: Uri.parse('https://example.amazonaws.com/'),
        headers: {
          'host': 'example.amazonaws.com',
          'x-amz-date': '20150830T123600Z',
        },
        payloadHash: _emptyHash,
      );
      expect(
        canonical,
        'GET\n/\n\nhost:example.amazonaws.com\nx-amz-date:20150830T123600Z\n\nhost;x-amz-date\n$_emptyHash',
      );
      final toSign = signer.stringToSign(canonical, _suiteTime);
      expect(
        toSign,
        'AWS4-HMAC-SHA256\n20150830T123600Z\n20150830/us-east-1/service/aws4_request\n'
        'bb579772317eb040ac9ed261061d46c1f17a8133879d6129b6e1c25292927e63',
      );
      expect(
        signer.signature(toSign, _suiteTime),
        '5fa00fa31553b73ebf1942676e86291e8372ff2a2260956d9b8aae1d763fbf31',
      );
    });

    test('get-vanilla-query-order-key-case', () {
      final canonical = signer.canonicalRequest(
        method: 'GET',
        uri: Uri.parse(
          'https://example.amazonaws.com/?Param2=value2&Param1=value1',
        ),
        headers: {
          'host': 'example.amazonaws.com',
          'x-amz-date': '20150830T123600Z',
        },
        payloadHash: _emptyHash,
      );
      expect(
        canonical,
        'GET\n/\nParam1=value1&Param2=value2\nhost:example.amazonaws.com\nx-amz-date:20150830T123600Z\n\n'
        'host;x-amz-date\n$_emptyHash',
      );
      final toSign = signer.stringToSign(canonical, _suiteTime);
      expect(
        toSign.split('\n').last,
        '816cd5b414d056048ba4f7c5386d6e0533120fb1fcfa93762cf0fc39e2cf19e0',
      );
      expect(
        signer.signature(toSign, _suiteTime),
        'b97d918cfa904a5beff61c982a1b6f458b799221646efd99d3219ec94cdf2500',
      );
    });

    test('post-x-www-form-urlencoded', () {
      const bodyHash =
          '9095672bbd1f56dfc5b65f3e153adc8731a4a654192329106275f4c7b24d0b6e';
      expect(payloadHashOf(utf8.encode('Param1=value1')), bodyHash);
      final canonical = signer.canonicalRequest(
        method: 'POST',
        uri: Uri.parse('https://example.amazonaws.com/'),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'host': 'example.amazonaws.com',
          'Content-Length': '13',
          'x-amz-content-sha256': bodyHash,
          'x-amz-date': '20150830T123600Z',
        },
        payloadHash: bodyHash,
      );
      expect(
        canonical,
        'POST\n/\n\ncontent-length:13\ncontent-type:application/x-www-form-urlencoded\nhost:example.amazonaws.com\n'
        'x-amz-content-sha256:$bodyHash\nx-amz-date:20150830T123600Z\n\n'
        'content-length;content-type;host;x-amz-content-sha256;x-amz-date\n$bodyHash',
      );
      final toSign = signer.stringToSign(canonical, _suiteTime);
      expect(
        toSign.split('\n').last,
        'b1edd1d03544c25390e32085d55b57acc9a3961bb59415ff86c45c3d89d16cfb',
      );
      expect(
        signer.signature(toSign, _suiteTime),
        'd3875051da38690788ef43de4db0d8f280229d82040bfac253562e56c3f20e0b',
      );
    });
  });

  // The worked examples of the S3 API Reference ("Signature Calculations
  // for the Authorization Header: Transferring Payload in a Single Chunk"):
  // bucket examplebucket, 2013-05-24, AWS's documentation key. The page
  // could not be fetched as text on 2026-12-24; the four signatures are the
  // published ones, which other S3 clients hold as test vectors as well.
  group('the S3 API Reference examples', () {
    final time = DateTime.utc(2013, 5, 24);
    final signer = SigV4Signer(
      accessKeyId: 'AKIAIOSFODNN7EXAMPLE',
      secretAccessKey: 'wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY',
      region: 'us-east-1',
      now: () => time,
    );

    String signatureOf(
      String method,
      String url,
      Map<String, String> headers,
      String body,
    ) {
      final uri = Uri.parse(url);
      final hash = payloadHashOf(utf8.encode(body));
      final canonical = signer.canonicalRequest(
        method: method,
        uri: uri,
        headers: {
          ...headers,
          'host': canonicalHost(uri),
          'x-amz-date': '20130524T000000Z',
          'x-amz-content-sha256': hash,
        },
        payloadHash: hash,
      );
      return signer.signature(signer.stringToSign(canonical, time), time);
    }

    test('GET Object with a Range header', () {
      expect(
        signatureOf('GET', 'https://examplebucket.s3.amazonaws.com/test.txt', {
          'Range': 'bytes=0-9',
        }, ''),
        'f0e8bdb87c964420e857bd35b5d6ed310bd44f0170aba48dd91039c6036bdb41',
      );
    });

    test(r'PUT Object test$file.text', () {
      expect(
        signatureOf(
          'PUT',
          'https://examplebucket.s3.amazonaws.com/test%24file.text',
          {
            'Date': 'Fri, 24 May 2013 00:00:00 GMT',
            'x-amz-storage-class': 'REDUCED_REDUNDANCY',
          },
          'Welcome to Amazon S3.',
        ),
        '98ad721746da40c64f1a55b78f14c238d841ea1380cd77a1b5971af0ece108bd',
      );
    });

    // These two go through sign(), the entry point the client uses.
    test('GET Bucket lifecycle', () {
      expect(
        signer.sign(
          method: 'GET',
          uri: Uri.parse('https://examplebucket.s3.amazonaws.com/?lifecycle'),
        )['authorization'],
        'AWS4-HMAC-SHA256 Credential=AKIAIOSFODNN7EXAMPLE/20130524/us-east-1/s3/aws4_request, '
        'SignedHeaders=host;x-amz-content-sha256;x-amz-date, '
        'Signature=fea454ca298b7da1c68078a5d1bdbfbbe0d65c699e0f91ac7a200a0136783543',
      );
    });

    test('GET Bucket (list objects)', () {
      expect(
        signer.sign(
          method: 'GET',
          uri: Uri.parse(
            'https://examplebucket.s3.amazonaws.com/?max-keys=2&prefix=J',
          ),
        )['authorization'],
        endsWith(
          'Signature=34b48302e7b5fa45bde8084f4b7868a86f0a534bc59db6670ed5711ef69dc6f7',
        ),
      );
    });
  });

  // Computed once with botocore 1.45.8's S3SigV4Auth by
  // tool/s3/sigv4_vectors.py; every value is botocore's.
  group('S3 requests signed as botocore signs them', () {
    final vectors =
        (jsonDecode(
                  File(
                    'test/fixtures/s3/sigv4_botocore.json',
                  ).readAsStringSync(),
                )
                as List)
            .cast<Map<String, dynamic>>();

    for (final v in vectors) {
      test(v['name'] as String, () {
        final signer = SigV4Signer(
          accessKeyId: _suiteKeyId,
          secretAccessKey: _suiteSecret,
          region: v['region'] as String,
          now: () => DateTime.utc(2026, 12, 24, 10),
        );
        final uri = Uri.parse(v['url'] as String);
        final headers = (v['headers'] as Map).cast<String, String>();
        final body = utf8.encode(v['body'] as String);

        final signed = signer.sign(
          method: v['method'] as String,
          uri: uri,
          headers: headers,
          body: body,
        );

        expect(signed['x-amz-date'], v['x_amz_date']);
        expect(signed['x-amz-content-sha256'], v['x_amz_content_sha256']);
        expect(signed['authorization'], v['authorization']);
        final hostAndRest = {...headers, ...signed}..remove('authorization');
        hostAndRest['host'] = canonicalHost(uri);
        expect(
          signer.canonicalRequest(
            method: v['method'] as String,
            uri: uri,
            headers: hostAndRest,
            payloadHash: signed['x-amz-content-sha256']!,
          ),
          v['canonical_request'],
        );
      });
    }
  });

  group('sigV4Encode', () {
    test('keeps only the unreserved characters', () {
      expect(sigV4Encode('AZaz09-_.~'), 'AZaz09-_.~');
      expect(
        sigV4Encode("a b+c=d&e/f!'()*"),
        'a%20b%2Bc%3Dd%26e%2Ff%21%27%28%29%2A',
      );
      expect(sigV4Encode('a/b', keepSlash: true), 'a/b');
    });

    test('encodes UTF-8 bytes with uppercase hex', () {
      expect(sigV4Encode('мой'), '%D0%BC%D0%BE%D0%B9');
      expect(sigV4Encode('€'), '%E2%82%AC');
    });

    test('Uri.parse keeps an encoded path and query as they are', () {
      final path =
          '/b/${sigV4Encode("мой бюджет!(1)", keepSlash: true)}/a.yaml';
      final query =
          'prefix=${sigV4Encode("a/b+c")}&continuation-token=${sigV4Encode("]x=")}';
      final uri = Uri.parse('https://h$path?$query');
      expect(uri.path, path);
      expect(uri.query, query);
    });
  });

  group('canonical request details', () {
    final signer = SigV4Signer(
      accessKeyId: 'id',
      secretAccessKey: 's',
      region: 'r',
      now: () => _suiteTime,
    );

    test('header values are trimmed and inner runs of spaces collapsed', () {
      final canonical = signer.canonicalRequest(
        method: 'GET',
        uri: Uri.parse('https://h/'),
        headers: {'host': 'h', 'X-Amz-Meta-A': '  one   two  '},
        payloadHash: _emptyHash,
      );
      expect(canonical, contains('x-amz-meta-a:one two\n'));
    });

    test('an empty path is /, and a query value may be empty', () {
      final canonical = signer.canonicalRequest(
        method: 'GET',
        uri: Uri.parse('https://h?prefix=&list-type=2'),
        headers: {'host': 'h'},
        payloadHash: _emptyHash,
      );
      expect(canonical.split('\n').take(3), [
        'GET',
        '/',
        'list-type=2&prefix=',
      ]);
    });

    test('the path is not encoded twice', () {
      final canonical = signer.canonicalRequest(
        method: 'GET',
        uri: Uri.parse('https://h/b/a%20b/%D0%BC%21/x.yaml'),
        headers: {'host': 'h'},
        payloadHash: _emptyHash,
      );
      expect(canonical.split('\n')[1], '/b/a%20b/%D0%BC%21/x.yaml');
    });

    // Why S3Settings refuses a folder with a `.` or `..` segment: the URI
    // would address another key than the one typed.
    test('Uri.parse drops dot segments before anything is signed', () {
      expect(Uri.parse('https://h/b/./x/../y.yaml').path, '/b/y.yaml');
    });
  });

  group('canonicalHost', () {
    test('adds the port only when it is not the default', () {
      expect(
        canonicalHost(Uri.parse('https://s3.example.com/x')),
        's3.example.com',
      );
      expect(
        canonicalHost(Uri.parse('https://s3.example.com:443/x')),
        's3.example.com',
      );
      expect(canonicalHost(Uri.parse('http://localhost:80/x')), 'localhost');
      expect(
        canonicalHost(Uri.parse('http://localhost:9444/x')),
        'localhost:9444',
      );
      expect(
        canonicalHost(Uri.parse('https://localhost:9443/x')),
        'localhost:9443',
      );
    });

    test('brackets an IPv6 literal', () {
      expect(canonicalHost(Uri.parse('http://[::1]:9000/x')), '[::1]:9000');
      expect(canonicalHost(Uri.parse('https://[fd00::1]/x')), '[fd00::1]');
    });
  });

  test('sign signs the content type and conditions but not other headers', () {
    final signer = SigV4Signer(
      accessKeyId: 'id',
      secretAccessKey: 's',
      region: 'r',
      now: () => _suiteTime,
    );
    final signed = signer.sign(
      method: 'PUT',
      uri: Uri.parse('https://h/b/k'),
      headers: {
        'Content-Type': 'text/plain',
        'If-None-Match': '*',
        'User-Agent': 'x',
      },
      body: utf8.encode('x'),
    );
    expect(
      signed['authorization'],
      contains(
        'SignedHeaders=content-type;host;if-none-match;x-amz-content-sha256;x-amz-date,',
      ),
    );
    expect(
      signed['authorization'],
      startsWith('AWS4-HMAC-SHA256 Credential=id/20150830/r/s3/aws4_request, '),
    );
  });
}
