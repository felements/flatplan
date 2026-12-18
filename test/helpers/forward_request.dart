import 'package:http/http.dart' as http;

/// Sends a fresh copy of [request] to [inner] and reads the answer in full.
///
/// A request a `MockClient` hands over is already finalized, and a request
/// can only be finalized once, so a test that passes some requests on to a
/// fake server sends a copy.
Future<http.Response> forward(http.Client inner, http.Request request) {
  final copy = http.Request(request.method, request.url)
    ..followRedirects = request.followRedirects
    ..headers.addAll(request.headers)
    ..bodyBytes = request.bodyBytes;
  return inner.send(copy).then(http.Response.fromStream);
}
