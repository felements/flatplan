import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../remote_store.dart';

/// The most an error answer may hold, whatever the request allows a good
/// one. Error bodies are a few kilobytes; a request that expects a tiny
/// answer must still get to read why it was refused.
const maxErrorAnswerBytes = 16 * 1024 * 1024;

/// An answer held more than it may. Nothing of it is kept.
class AnswerTooLarge implements Exception {
  /// The limit it passed, in bytes.
  final int limit;

  /// The length it declared, or the bytes that had arrived when it was cut
  /// off.
  final int size;

  final int statusCode;

  const AnswerTooLarge({
    required this.limit,
    required this.size,
    required this.statusCode,
  });

  bool get isSuccess => _isSuccess(statusCode);
}

/// What an answer over [limit] bytes is where [provider] has no better name
/// for it; [file] is the file it was asked for, if any.
RemoteUnexpectedAnswer unexpectedlyLarge(
  RemoteProvider provider,
  int limit, {
  String? file,
}) => RemoteUnexpectedAnswer(
  provider: provider,
  detail:
      '${file == null ? '' : '$file: '}an answer of more than $limit bytes',
);

/// Sends [request] and reads its answer, all within [timeout], of which
/// earlier requests of the same exchange (the ones that were redirected) took
/// [spent].
///
/// A 2xx answer may hold [maxBytes], any other [maxErrorAnswerBytes], counted
/// after `dart:io` unpacked it. One that declares more is refused before its
/// body is read, and one that sends more is cut off as it passes the limit;
/// both are an [AnswerTooLarge]. A connection that fails is the certificate
/// [takeRejectedCertificate] gives for a failed handshake, or a
/// [RemoteUnreachable].
///
/// However it ends, nothing of the answer is read afterwards. [abort] is
/// completed at the end: a request built with `abortTrigger: abort.future`
/// is then aborted at the deadline. That cannot take back a body the server
/// already read: a write can still land after its timeout. A request without
/// it goes on being sent, and its answer is dropped when it comes.
Future<http.Response> boundedExchange(
  http.Client client,
  http.BaseRequest request, {
  required Duration timeout,
  Duration spent = Duration.zero,
  required int maxBytes,
  Completer<void>? abort,
  CertificateRejected? Function()? takeRejectedCertificate,
}) async {
  final host = request.url.host;
  RemoteUnreachable network(String detail) => RemoteUnreachable(
    reason: UnreachableReason.network,
    host: host,
    detail: detail,
  );
  RemoteUnreachable timedOut() => RemoteUnreachable(
    reason: UnreachableReason.timeout,
    host: host,
    seconds: timeout.inSeconds,
  );

  final reader = _AnswerReader(maxBytes);
  try {
    // One deadline for the whole exchange: one for the sending and another
    // for the reading would let a slow server take twice as long.
    return await Future(
      () async => reader.read(await client.send(request)),
    ).timeout(timeout - spent);
  } on HandshakeException catch (e) {
    final rejected = takeRejectedCertificate?.call();
    if (rejected != null) throw rejected;
    throw RemoteUnreachable(
      reason: UnreachableReason.tls,
      host: host,
      detail: e.message,
    );
  } on TimeoutException {
    throw timedOut();
  } on http.RequestAbortedException {
    throw timedOut();
  } on http.ClientException catch (e) {
    throw network(e.message);
  } on SocketException catch (e) {
    throw network(e.message);
  } on HttpException catch (e) {
    throw network(e.message);
  } finally {
    reader.stop();
    if (abort != null && !abort.isCompleted) abort.complete();
  }
}

bool _isSuccess(int statusCode) => statusCode >= 200 && statusCode < 300;

/// Reads one answer up to its limit, until it is told to stop.
class _AnswerReader {
  final int maxBytes;

  StreamSubscription<List<int>>? _reading;
  bool _stopped = false;

  _AnswerReader(this.maxBytes);

  Future<http.Response> read(http.StreamedResponse answer) {
    if (_stopped) {
      _drop(answer);
      // Nobody waits for this any more.
      throw TimeoutException(null);
    }
    final status = answer.statusCode;
    final limit = _isSuccess(status) ? maxBytes : maxErrorAnswerBytes;
    final declared = answer.contentLength;
    if (declared != null && declared > limit) {
      _drop(answer);
      throw AnswerTooLarge(limit: limit, size: declared, statusCode: status);
    }

    final result = Completer<http.Response>();
    // Copied into one buffer: kept apart, chunks of a byte each would cost
    // many times what they hold.
    final bytes = BytesBuilder();
    // A listener, not `await for`: one packed chunk can unpack into a great
    // many, and `await for` would queue them all before this counts any.
    _reading = answer.stream.listen(
      (chunk) {
        if (result.isCompleted) return;
        final size = bytes.length + chunk.length;
        if (size > limit) {
          stop();
          result.completeError(
            AnswerTooLarge(limit: limit, size: size, statusCode: status),
          );
          return;
        }
        bytes.add(chunk);
      },
      onError: (Object error, StackTrace stackTrace) {
        if (!result.isCompleted) result.completeError(error, stackTrace);
      },
      onDone: () {
        if (result.isCompleted) return;
        result.complete(
          http.Response.bytes(
            bytes.takeBytes(),
            status,
            request: answer.request,
            headers: answer.headers,
            isRedirect: answer.isRedirect,
            persistentConnection: answer.persistentConnection,
            reasonPhrase: answer.reasonPhrase,
          ),
        );
      },
      cancelOnError: true,
    );
    return result.future;
  }

  /// Reads nothing more. Cancelling a body that has not ended closes its
  /// connection.
  void stop() {
    _stopped = true;
    _reading?.cancel().ignore();
    _reading = null;
  }

  /// Frees the connection of an answer nobody reads. Aborting its request is
  /// not enough: `package:http` 1.6.0 lets go of it only once somebody
  /// listened.
  static void _drop(http.StreamedResponse answer) =>
      answer.stream.listen(null, onError: (_, _) {}).cancel().ignore();
}
