/// A redirect's `Location` made absolute against the [request] it answered,
/// for a problem to name. A value that does not parse as a URI is kept as
/// sent rather than thrown.
String? resolveLocation(Uri request, String? location) {
  if (location == null) return null;
  final target = Uri.tryParse(location);
  return target == null ? location : request.resolveUri(target).toString();
}

/// Whether [a] and [b] are on one origin: the same scheme, host and port.
/// Credentials meant for one must not be sent to the other otherwise.
bool isSameOrigin(Uri a, Uri b) =>
    a.scheme == b.scheme && a.host == b.host && a.port == b.port;
