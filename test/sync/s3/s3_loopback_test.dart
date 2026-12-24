import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flatplan/src/sync/s3/s3_api.dart';
import 'package:flatplan/src/sync/s3/s3_settings.dart';
import 'package:flatplan/src/sync/s3/sigv4.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/io_client.dart';

/// What `MockClient` cannot show: the headers `dart:io` really sends. A
/// server on 127.0.0.1 recomputes each request's signature from what it
/// received, `Host` with the port included.
void main() {
  const keyId = 'AKIDLOOP';
  const secret = 'loop-secret';
  const region = 'loop-1';

  late HttpServer server;
  final verdicts = <String>[];

  setUp(() async {
    verdicts.clear();
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      final body = await request.fold<List<int>>(
        [],
        (all, chunk) => all..addAll(chunk),
      );
      final auth = request.headers.value('authorization') ?? '';
      final match = RegExp(
        r'SignedHeaders=([^,]+), Signature=([0-9a-f]+)',
      ).firstMatch(auth);
      final amzDate = request.headers.value('x-amz-date')!;
      final time = DateTime.utc(
        int.parse(amzDate.substring(0, 4)),
        int.parse(amzDate.substring(4, 6)),
        int.parse(amzDate.substring(6, 8)),
        int.parse(amzDate.substring(9, 11)),
        int.parse(amzDate.substring(11, 13)),
        int.parse(amzDate.substring(13, 15)),
      );
      final signer = SigV4Signer(
        accessKeyId: keyId,
        secretAccessKey: secret,
        region: region,
      );
      final names = match!.group(1)!.split(';');
      final received = {
        for (final name in names) name: request.headers.value(name) ?? '',
      };
      // The raw target as sent, not a re-encoding of it.
      final target = Uri.parse(
        'http://${request.headers.value('host')}${request.uri}',
      );
      final canonical = signer.canonicalRequest(
        method: request.method,
        uri: target,
        headers: received,
        payloadHash: payloadHashOf(body),
      );
      final expected = signer.signature(
        signer.stringToSign(canonical, time),
        time,
      );
      verdicts.add(
        '${request.method} host=${request.headers.value('host')} '
        'signed=${names.join(';')} ok=${expected == match.group(2)} '
        'hash=${request.headers.value('x-amz-content-sha256') == payloadHashOf(body)}',
      );

      final response = request.response;
      if (request.method == 'GET') {
        response
          ..headers.contentType = ContentType(
            'application',
            'xml',
            charset: 'utf-8',
          )
          ..write(
            '<ListBucketResult><Name>b</Name><Prefix>${request.uri.queryParameters['prefix']}</Prefix>'
            '<IsTruncated>false</IsTruncated></ListBucketResult>',
          );
      } else if (request.method == 'PUT') {
        response.headers.set('etag', '"e-${body.length}"');
      } else {
        response.statusCode = 204;
      }
      await response.close();
    });
  });

  tearDown(() => server.close(force: true));

  S3Api apiOn(int port, {Duration timeout = const Duration(seconds: 5)}) =>
      S3Api(
        client: IOClient(HttpClient()),
        settings: S3Settings(
          endpoint: 'http://127.0.0.1:$port',
          region: region,
          bucket: 'b',
          folder: 'мой бюджет',
          addressing: S3Addressing.path,
          accessKeyId: keyId,
        ),
        secretAccessKey: secret,
        timeout: timeout,
      );

  test(
    'a listing, a conditional put with a body and a delete verify on the wire',
    () async {
      final api = apiOn(server.port);

      await api.listFolder('мой бюджет/');
      final etag = await api.putObject(
        'мой бюджет/2026 (1).yaml',
        'note: Café – 5 €\n',
        ifMatch: 'old',
      );
      await api.deleteObject('мой бюджет/2026 (1).yaml', ifMatch: 'e-1');

      expect(etag, startsWith('e-'));
      expect(verdicts, [
        'GET host=127.0.0.1:${server.port} signed=host;x-amz-content-sha256;x-amz-date ok=true hash=true',
        'PUT host=127.0.0.1:${server.port} signed=content-type;host;if-match;x-amz-content-sha256;x-amz-date '
            'ok=true hash=true',
        'DELETE host=127.0.0.1:${server.port} signed=host;if-match;x-amz-content-sha256;x-amz-date ok=true hash=true',
      ]);
    },
  );

  test(
    'a request past its deadline is aborted: the connection closes',
    () async {
      // A server that reads the request and never answers.
      final silent = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final closed = Completer<void>();
      silent.listen((socket) {
        socket.listen(
          (_) {},
          onDone: () {
            if (!closed.isCompleted) closed.complete();
            socket.destroy();
          },
        );
      });
      addTearDown(silent.close);

      final watch = Stopwatch()..start();
      await expectLater(
        apiOn(
          silent.port,
          timeout: const Duration(milliseconds: 300),
        ).putObject('мой бюджет/a.yaml', 'x'),
        throwsA(
          isA<RemoteUnreachable>().having(
            (e) => e.reason,
            'reason',
            UnreachableReason.timeout,
          ),
        ),
      );
      await closed.future.timeout(const Duration(seconds: 5));
      expect(watch.elapsed, lessThan(const Duration(seconds: 5)));
    },
  );

  test('the signed body is the one sent', () async {
    final api = apiOn(server.port);
    await api.putObject('мой бюджет/b.yaml', utf8.decode(utf8.encode('ёжик')));
    expect(verdicts.single, endsWith('ok=true hash=true'));
  });
}
