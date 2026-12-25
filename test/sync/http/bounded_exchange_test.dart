import 'dart:async';
import 'dart:io';

import 'package:flatplan/src/sync/http/bounded_exchange.dart';
import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

/// Answers every request with [answer].
class _Client extends http.BaseClient {
  final Future<http.StreamedResponse> Function() answer;

  _Client(this.answer);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) => answer();
}

/// A body whose chunks the test sends, and what the reader did with it.
class _Body {
  late final StreamController<List<int>> _chunks = StreamController(
    onListen: () => listened = true,
    onCancel: () => cancelled = true,
    sync: true,
  );
  bool listened = false;
  bool cancelled = false;

  void send(int bytes) => _chunks.add(List.filled(bytes, 0x61));

  void end() => unawaited(_chunks.close());

  http.StreamedResponse answer({int status = 200, int? declared}) => http.StreamedResponse(
    _chunks.stream,
    status,
    contentLength: declared,
    headers: {'etag': '"x"'},
    reasonPhrase: 'Fine',
  );
}

Stream<List<int>> _chunksOf(int count, int size) => Stream.fromIterable([
  for (var i = 0; i < count; i++) List.filled(size, 0x61),
]);

void main() {
  final uri = Uri.parse('https://files.example.org/a');

  Future<http.Response> exchange(
    Future<http.StreamedResponse> Function() answer, {
    int maxBytes = 1000,
    Duration timeout = const Duration(seconds: 5),
    Completer<void>? abort,
    CertificateRejected? Function()? takeRejectedCertificate,
  }) => boundedExchange(
    _Client(answer),
    http.Request('GET', uri),
    timeout: timeout,
    maxBytes: maxBytes,
    abort: abort,
    takeRejectedCertificate: takeRejectedCertificate,
  );

  Matcher tooLarge({required int limit, required Object size, required int status}) => throwsA(
    isA<AnswerTooLarge>()
        .having((e) => e.limit, 'limit', limit)
        .having((e) => e.size, 'size', size)
        .having((e) => e.statusCode, 'statusCode', status),
  );

  Matcher unreachable(UnreachableReason reason, {Object? detail, Object? seconds}) => throwsA(
    isA<RemoteUnreachable>()
        .having((e) => e.reason, 'reason', reason)
        .having((e) => e.host, 'host', 'files.example.org')
        .having((e) => e.detail, 'detail', detail)
        .having((e) => e.seconds, 'seconds', seconds),
  );

  group('the size of an answer', () {
    test('a body at the limit is read whole, with everything the answer says', () async {
      final response = await exchange(
        () async => http.StreamedResponse(
          _chunksOf(10, 100),
          206,
          contentLength: 1000,
          headers: {'etag': '"x"'},
          reasonPhrase: 'Fine',
          isRedirect: true,
          persistentConnection: false,
        ),
      );

      expect(response.bodyBytes, List.filled(1000, 0x61));
      expect(response.statusCode, 206);
      expect(response.headers, {'etag': '"x"'});
      expect(response.reasonPhrase, 'Fine');
      expect(response.isRedirect, isTrue);
      expect(response.persistentConnection, isFalse);
    });

    test('a body over the limit is cut off', () async {
      final body = _Body();
      final result = exchange(() async => body.answer());
      final refused = expectLater(result, tooLarge(limit: 1000, size: 1001, status: 200));
      await pumpEventQueue();
      body.send(1000);
      await pumpEventQueue();
      expect(body.cancelled, isFalse);
      body.send(1);

      await refused;
      expect(body.cancelled, isTrue);
    });

    test('an answer that declares more than the limit is refused unread', () async {
      final abort = Completer<void>();
      final body = _Body();

      await expectLater(
        exchange(() async => body.answer(declared: 1001), abort: abort),
        tooLarge(limit: 1000, size: 1001, status: 200),
      );
      expect(body.listened, isFalse);
      expect(abort.isCompleted, isTrue);
    });

    test('without an abort, a refused answer is dropped: nobody else would free its connection', () async {
      final body = _Body();

      await expectLater(
        exchange(() async => body.answer(declared: 1001)),
        tooLarge(limit: 1000, size: 1001, status: 200),
      );
      expect(body.cancelled, isTrue);
    });

    test('the limit of an answer does not cut an error answer', () async {
      final response = await exchange(() async => http.StreamedResponse(_chunksOf(10, 100), 404), maxBytes: 10);

      expect(response.statusCode, 404);
      expect(response.bodyBytes, hasLength(1000));
    });

    test('an error answer has a limit of its own, however much an answer may hold', () async {
      await expectLater(
        exchange(
          () async => http.StreamedResponse(
            const Stream.empty(),
            500,
            contentLength: maxErrorAnswerBytes + 1,
          ),
          maxBytes: maxErrorAnswerBytes * 10,
        ),
        tooLarge(limit: maxErrorAnswerBytes, size: maxErrorAnswerBytes + 1, status: 500),
      );
    });

    test('an oversized answer reads as an unexpected one', () {
      final problem = unexpectedlyLarge(
        RemoteProvider.gitea,
        const AnswerTooLarge(limit: 1000, size: 5000, statusCode: 200),
      );

      expect(problem.provider, RemoteProvider.gitea);
      expect(problem.detail, 'an answer of more than 1000 bytes');
    });
  });

  group('the deadline', () {
    const soon = Duration(milliseconds: 20);

    test('no answer in time', () async {
      await expectLater(
        exchange(() => Completer<http.StreamedResponse>().future, timeout: soon),
        unreachable(UnreachableReason.timeout, seconds: 0),
      );
    });

    test('an answer still arriving is read no further', () async {
      final body = _Body();
      final result = exchange(() async => body.answer(), timeout: soon);
      final timedOut = expectLater(result, unreachable(UnreachableReason.timeout, seconds: 0));
      await pumpEventQueue();
      body.send(10);

      await timedOut;
      expect(body.cancelled, isTrue);
    });

    test('an answer that comes later is dropped', () async {
      final late = Completer<http.StreamedResponse>();
      await expectLater(
        exchange(() => late.future, timeout: soon),
        unreachable(UnreachableReason.timeout, seconds: 0),
      );

      final body = _Body();
      late.complete(body.answer());
      await pumpEventQueue();
      expect(body.cancelled, isTrue);
    });

    test('a failure that comes later goes nowhere', () async {
      final late = Completer<http.StreamedResponse>();
      await expectLater(
        exchange(() => late.future, timeout: soon),
        unreachable(UnreachableReason.timeout, seconds: 0),
      );

      late.completeError(http.ClientException('reset'));
      await pumpEventQueue();
    });
  });

  group('the abort', () {
    test('comes only once the answer is read', () async {
      final abort = Completer<void>();
      final body = _Body();
      final result = exchange(() async => body.answer(), abort: abort);
      await pumpEventQueue();
      body.send(10);
      await pumpEventQueue();
      expect(abort.isCompleted, isFalse);

      body.end();
      expect((await result).bodyBytes, hasLength(10));
      expect(abort.isCompleted, isTrue);
    });

    test('comes at the deadline', () async {
      final abort = Completer<void>();

      await expectLater(
        exchange(
          () => Completer<http.StreamedResponse>().future,
          timeout: const Duration(milliseconds: 20),
          abort: abort,
        ),
        unreachable(UnreachableReason.timeout, seconds: 0),
      );
      expect(abort.isCompleted, isTrue);
    });

    test('an aborted request ran out of time', () async {
      await expectLater(
        exchange(() async => throw http.RequestAbortedException(uri)),
        unreachable(UnreachableReason.timeout, seconds: 5),
      );
    });
  });

  group('a connection that fails', () {
    test('is a network failure with its reason', () async {
      for (final error in <Object>[
        http.ClientException('refused'),
        const SocketException('refused'),
        const HttpException('refused'),
      ]) {
        await expectLater(
          exchange(() async => throw error),
          unreachable(UnreachableReason.network, detail: 'refused'),
          reason: '$error',
        );
      }
    });

    test('while the answer arrives is one too', () async {
      await expectLater(
        exchange(
          () async => http.StreamedResponse(Stream.error(http.ClientException('cut')), 200),
        ),
        unreachable(UnreachableReason.network, detail: 'cut'),
      );
    });

    test('in the handshake is a TLS failure', () async {
      await expectLater(
        exchange(() async => throw const HandshakeException('no protocol')),
        unreachable(UnreachableReason.tls, detail: 'no protocol'),
      );
      await expectLater(
        exchange(
          () async => throw const HandshakeException('no protocol'),
          takeRejectedCertificate: () => null,
        ),
        unreachable(UnreachableReason.tls, detail: 'no protocol'),
      );
    });

    test('over a certificate offers that certificate', () async {
      const offer = CertificateRejected(host: 'files.example.org', fingerprint: 'AA', subject: 'CN=x');

      await expectLater(
        exchange(
          () async => throw const HandshakeException('bad certificate'),
          takeRejectedCertificate: () => offer,
        ),
        throwsA(same(offer)),
      );
    });
  });
}
