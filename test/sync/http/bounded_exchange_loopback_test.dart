import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flatplan/src/sync/git_host/git_host_exchange.dart';
import 'package:flatplan/src/sync/http/bounded_exchange.dart';
import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

/// What fakes cannot show: that a refused or abandoned answer really ends
/// its connection, and that `dart:io` hands an unpacked answer over in
/// pieces small enough to count.
void main() {
  const mib = 1024 * 1024;
  const patience = Duration(seconds: 10);

  late ServerSocket server;
  late http.Client client;
  late Completer<void> closed;

  /// Every byte the server received.
  late List<int> received;

  /// Starts a server that hands each connection to [onRequest] once the
  /// request's headers are in.
  Future<void> serve(FutureOr<void> Function(Socket socket) onRequest) async {
    server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(server.close);
    closed = Completer<void>();
    received = [];
    void onClosed() {
      if (!closed.isCompleted) closed.complete();
    }

    server.listen((socket) {
      // A write to a connection the client closed fails here.
      unawaited(socket.done.then((_) {}, onError: (_) => onClosed()));
      var answered = false;
      socket.listen(
        (data) {
          received.addAll(data);
          if (answered || !latin1.decode(received).contains('\r\n\r\n')) return;
          answered = true;
          unawaited(Future.sync(() => onRequest(socket)));
        },
        onError: (_) => onClosed(),
        onDone: () {
          onClosed();
          socket.destroy();
        },
      );
    });
  }

  setUp(() {
    client = IOClient(HttpClient());
    addTearDown(client.close);
  });

  Uri uri() => Uri.parse('http://127.0.0.1:${server.port}/a');

  /// The same exchange as the S3 and WebDAV clients send it (aborted at the
  /// deadline) and as the git hosts do.
  Future<http.Response> exchange({
    required bool abortable,
    int maxBytes = mib,
    Duration timeout = patience,
  }) {
    if (!abortable) {
      return boundedExchange(client, http.Request('GET', uri()), timeout: timeout, maxBytes: maxBytes);
    }
    final abort = Completer<void>();
    return boundedExchange(
      client,
      http.AbortableRequest('GET', uri(), abortTrigger: abort.future),
      timeout: timeout,
      maxBytes: maxBytes,
      abort: abort,
    );
  }

  final timedOut = throwsA(
    isA<RemoteUnreachable>().having((e) => e.reason, 'reason', UnreachableReason.timeout),
  );

  for (final abortable in [true, false]) {
    group(abortable ? 'an abortable request' : 'a plain request', () {
      test('an endless answer is cut off and its connection closed', () async {
        await serve((socket) async {
          socket.write('HTTP/1.1 200 OK\r\n\r\n');
          final chunk = Uint8List(64 * 1024);
          try {
            while (!closed.isCompleted) {
              socket.add(chunk);
              await socket.flush();
            }
          } on SocketException {
            // The client hung up, as it should.
          }
        });

        // It ends with the piece that passed the limit: what one read of
        // the socket gave.
        await expectLater(
          exchange(abortable: abortable),
          throwsA(isA<AnswerTooLarge>().having((e) => e.size, 'size', greaterThan(mib))),
        );
        await closed.future.timeout(patience);
      });

      test('an answer that declares too much is refused and its connection closed', () async {
        await serve((socket) => socket.write('HTTP/1.1 200 OK\r\nContent-Length: ${mib + 1}\r\n\r\n'));

        await expectLater(
          exchange(abortable: abortable),
          throwsA(isA<AnswerTooLarge>().having((e) => e.size, 'size', mib + 1)),
        );
        await closed.future.timeout(patience);
      });

      test('a packed answer is counted as it unpacks', () async {
        final packed = gzip.encode(Uint8List(64 * mib));
        expect(packed.length, lessThan(mib));
        // One byte short: an answer that is all here leaves its connection
        // fit for the next request, so only an unfinished one shows whether
        // it is closed.
        await serve((socket) {
          socket
            ..write(
              'HTTP/1.1 200 OK\r\nContent-Encoding: gzip\r\nContent-Length: ${packed.length + 1}\r\n\r\n',
            )
            ..add(packed);
        });

        await expectLater(
          exchange(abortable: abortable),
          throwsA(isA<AnswerTooLarge>().having((e) => e.size, 'size', lessThan(2 * mib))),
        );
        await closed.future.timeout(patience);
      });

      test('an answer that stalls is given up at the deadline and its connection closed', () async {
        await serve((socket) => socket.write('HTTP/1.1 200 OK\r\nContent-Length: 10\r\n\r\nabc'));

        await expectLater(
          exchange(abortable: abortable, timeout: const Duration(milliseconds: 300)),
          timedOut,
        );
        await closed.future.timeout(patience);
      });

      test('an answer read whole leaves the connection for the next request', () async {
        var requests = 0;
        final counted = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => counted.close(force: true));
        final ports = <int>{};
        counted.listen((request) {
          requests++;
          ports.add(request.connectionInfo!.remotePort);
          request.response
            ..write('ok')
            ..close();
        });
        final target = Uri.parse('http://127.0.0.1:${counted.port}/a');

        for (var i = 0; i < 3; i++) {
          final abort = Completer<void>();
          final response = await boundedExchange(
            client,
            abortable
                ? http.AbortableRequest('GET', target, abortTrigger: abort.future)
                : http.Request('GET', target),
            timeout: patience,
            maxBytes: 100,
            abort: abortable ? abort : null,
          );
          expect(response.body, 'ok');
        }
        expect(requests, 3);
        expect(ports, hasLength(1));
      });
    });
  }

  test('an abortable request with no answer at the deadline is cut off, its upload too', () async {
    const size = 32 * mib;
    var bytes = 0;
    final hungUp = Completer<void>();
    late StreamSubscription<List<int>> upload;
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(server.close);
    server.listen((socket) {
      void onClosed() {
        if (!hungUp.isCompleted) hungUp.complete();
        socket.destroy();
      }

      upload = socket.listen(
        (data) => bytes += data.length,
        onError: (_) => onClosed(),
        onDone: onClosed,
      )..pause();
    });
    final abort = Completer<void>();

    await expectLater(
      boundedExchange(
        client,
        http.AbortableRequest(
          'PUT',
          Uri.parse('http://127.0.0.1:${server.port}/a'),
          abortTrigger: abort.future,
        )..bodyBytes = Uint8List(size),
        timeout: const Duration(milliseconds: 300),
        maxBytes: mib,
        abort: abort,
      ),
      timedOut,
    );
    upload.resume();

    await hungUp.future.timeout(patience);
    expect(bytes, lessThan(size));
  });

  test('a git host\'s redirect with an endless body is given up at the deadline', () async {
    // `dart:io` reads a redirect's body to its end inside `send`, before
    // there is an answer to count: only the abort ends it.
    await serve((socket) async {
      socket.write('HTTP/1.1 302 Found\r\nLocation: /b\r\n\r\n');
      final chunk = Uint8List(64 * 1024);
      try {
        while (!closed.isCompleted) {
          socket.add(chunk);
          await socket.flush();
        }
      } on SocketException {
        // The client hung up, as it should.
      }
    });

    await expectLater(
      gitHostExchange(
        client,
        'GET',
        uri(),
        provider: RemoteProvider.gitlab,
        headers: const {},
        followRedirects: true,
        timeout: const Duration(milliseconds: 300),
        maxBytes: mib,
      ),
      timedOut,
    );
    await closed.future.timeout(patience);
  });

  test('a plain request past its deadline still arrives whole; its late answer is dropped', () async {
    // More than the socket buffers hold, so the upload waits for the server.
    const size = 32 * mib;
    final arrived = Completer<void>();
    final hungUp = Completer<void>();
    late StreamSubscription<List<int>> upload;
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(server.close);
    server.listen((socket) {
      var bytes = 0;
      upload = socket.listen(
        (data) {
          bytes += data.length;
          if (bytes < size || arrived.isCompleted) return;
          arrived.complete();
          // The start of an answer that never ends.
          socket.write('HTTP/1.1 200 OK\r\nContent-Length: 100\r\n\r\nabc');
        },
        onDone: () {
          hungUp.complete();
          socket.destroy();
        },
      )..pause();
    });

    await expectLater(
      boundedExchange(
        client,
        http.Request('POST', Uri.parse('http://127.0.0.1:${server.port}/a'))..bodyBytes = Uint8List(size),
        timeout: const Duration(milliseconds: 300),
        maxBytes: mib,
      ),
      timedOut,
    );
    upload.resume();

    await arrived.future.timeout(patience);
    await hungUp.future.timeout(patience);
  });
}
