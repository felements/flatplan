import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../http/bounded_exchange.dart';
import '../remote_store.dart';

/// The most that is read of a git host's answers, in bytes.
class GitAnswerLimits {
  /// Any answer but the ones below: a page of 100 projects, branches or
  /// files, a commit. The request itself keeps these small; the most room is
  /// taken by the commit message a branch is listed with.
  final int answer;

  /// A file, a folder listed without pages, or the answer to a push that
  /// repeats what it sent (Gitea) or lists the whole tree (GitHub).
  ///
  /// GitHub's blob API serves files up to 100 MB, and the free tier of
  /// gitlab.com takes files up to 100 MiB; as base64 with a line break every
  /// 60 characters, each two bytes in JSON, 100 MiB make 137.8 MiB. Gitea
  /// lists a whole folder at once with some 1.5 KB for each file, so 160 MiB
  /// hold about 100,000 files, and answers a push with the files it was sent.
  ///
  /// It is far above any budget file on purpose. The git stores put no limit
  /// on a file, so a folder that also holds a large text file syncs, and has
  /// to go on doing so.
  final int file;

  /// The pages of one listing together: over a million files at GitLab's 300
  /// bytes for each.
  final int listing;

  const GitAnswerLimits({
    this.answer = 16 * 1024 * 1024,
    this.file = 160 * 1024 * 1024,
    this.listing = 512 * 1024 * 1024,
  });
}

/// Adds up the pages of one listing, so that a host which never stops
/// naming a next page ends in an error, not in a listing cut short: a file
/// missing from a listing reads as deleted.
class ListingSize {
  final RemoteProvider provider;
  final int limit;
  int _bytes = 0;

  ListingSize(this.provider, this.limit);

  void add(http.Response page) {
    _bytes += page.bodyBytes.length;
    if (_bytes > limit) throw unexpectedlyLarge(provider, limit);
  }
}

/// Sends one request to a git host and reads its answer; see
/// [boundedExchange]. An answer over [maxBytes] is an unexpected answer,
/// which names [file] when the request was for one.
///
/// A redirect is an answer like any other and never followed here: `dart:io`
/// would send [headers] on to another host, all but `Authorization` and the
/// cookies.
///
/// A read is aborted at the deadline: nothing is lost, and an answer that
/// never ends would otherwise keep its connection busy for ever. A write is
/// not: a commit that takes longer to send may still land, and the next pull
/// then adopts it.
Future<http.Response> gitHostExchange(
  http.Client client,
  String method,
  Uri uri, {
  required RemoteProvider provider,
  required Map<String, String> headers,
  Map<String, dynamic>? jsonBody,
  required Duration timeout,
  Duration spent = Duration.zero,
  required int maxBytes,
  String? file,
  CertificateRejected? Function()? takeRejectedCertificate,
}) async {
  final abort = method == 'GET' ? Completer<void>() : null;
  final request =
      abort == null
            ? http.Request(method, uri)
            : http.AbortableRequest(method, uri, abortTrigger: abort.future)
        ..followRedirects = false
        ..headers.addAll(headers);
  if (jsonBody != null) {
    request.headers['Content-Type'] = 'application/json';
    request.body = jsonEncode(jsonBody);
  }
  try {
    return await boundedExchange(
      client,
      request,
      timeout: timeout,
      spent: spent,
      maxBytes: maxBytes,
      abort: abort,
      takeRejectedCertificate: takeRejectedCertificate,
    );
  } on AnswerTooLarge catch (e) {
    throw unexpectedlyLarge(provider, e.limit, file: file);
  }
}
