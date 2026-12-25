/// A redirect's `Location` made absolute against the [request] it answered,
/// for a problem to name. A value that does not parse as a URI is kept as
/// sent rather than thrown.
String? resolveLocation(Uri request, String? location) {
  if (location == null) return null;
  final target = Uri.tryParse(location);
  return target == null ? location : request.resolveUri(target).toString();
}
