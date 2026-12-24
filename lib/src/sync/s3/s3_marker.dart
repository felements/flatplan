import 'dart:math';

/// [bytes] random bytes as lowercase hex digits.
String randomHex(int bytes) {
  final random = Random.secure();
  return [
    for (var i = 0; i < bytes; i++)
      random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ].join();
}

/// A new vault marker id: 32 hex digits.
String newMarkerId() => randomHex(16);

/// What a vault folder's `.flatplan-vault` object holds for [id].
String markerContent(String id) => '$id\n';

/// The id a marker object's [text] holds, or null when it is not a marker
/// FlatPlan wrote.
String? markerIdIn(String text) {
  final id = text.trim();
  return RegExp(r'^[0-9a-f]{32}$').hasMatch(id) ? id : null;
}
