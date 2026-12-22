import 'dart:typed_data';

/// Reads the two tables of a TrueType / OpenType font file the font tests
/// need: which characters it draws (`cmap`) and its weight axis (`fvar`).
///
/// Only what a test asks about is parsed: a `cmap` subtable of format 4 or
/// 12 (every font Flutter bundles has one) and the `wght` axis record.

/// The code points [font] maps to a real glyph (not glyph 0, `.notdef`).
Set<int> fontCodePoints(Uint8List font) {
  final data = ByteData.sublistView(font);
  final cmap = _tableOffset(data, 'cmap');
  if (cmap == null) throw const FormatException('font has no cmap table');

  final count = data.getUint16(cmap + 2);
  int? format12;
  int? format4;
  for (var i = 0; i < count; i++) {
    final record = cmap + 4 + i * 8;
    final platform = data.getUint16(record);
    final encoding = data.getUint16(record + 2);
    final subtable = cmap + data.getUint32(record + 4);
    final format = data.getUint16(subtable);
    final unicode = platform == 0 || (platform == 3 && (encoding == 1 || encoding == 10));
    if (!unicode) continue;
    if (format == 12) format12 ??= subtable;
    if (format == 4) format4 ??= subtable;
  }

  if (format12 != null) return _format12(data, format12);
  if (format4 != null) return _format4(data, format4);
  throw const FormatException('font has no Unicode cmap of format 4 or 12');
}

/// The range of [font]'s `wght` axis, or null when the font has no such
/// axis (a static font).
({double min, double max})? fontWeightAxis(Uint8List font) {
  final data = ByteData.sublistView(font);
  final fvar = _tableOffset(data, 'fvar');
  if (fvar == null) return null;
  final axesOffset = data.getUint16(fvar + 4);
  final axisCount = data.getUint16(fvar + 8);
  final axisSize = data.getUint16(fvar + 10);
  for (var i = 0; i < axisCount; i++) {
    final axis = fvar + axesOffset + i * axisSize;
    if (_tag(data, axis) != 'wght') continue;
    double fixed(int at) => data.getInt32(at) / 65536;
    return (min: fixed(axis + 4), max: fixed(axis + 12));
  }
  return null;
}

int? _tableOffset(ByteData data, String tag) {
  final tables = data.getUint16(4);
  for (var i = 0; i < tables; i++) {
    final record = 12 + i * 16;
    if (_tag(data, record) == tag) return data.getUint32(record + 8);
  }
  return null;
}

String _tag(ByteData data, int at) =>
    String.fromCharCodes([for (var i = 0; i < 4; i++) data.getUint8(at + i)]);

Set<int> _format12(ByteData data, int at) {
  final groups = data.getUint32(at + 12);
  final result = <int>{};
  for (var i = 0; i < groups; i++) {
    final group = at + 16 + i * 12;
    final start = data.getUint32(group);
    final end = data.getUint32(group + 4);
    final glyph = data.getUint32(group + 8);
    for (var c = start; c <= end; c++) {
      if (glyph + (c - start) != 0) result.add(c);
    }
  }
  return result;
}

Set<int> _format4(ByteData data, int at) {
  final segments = data.getUint16(at + 6) ~/ 2;
  final ends = at + 14;
  final starts = ends + segments * 2 + 2;
  final deltas = starts + segments * 2;
  final rangeOffsets = deltas + segments * 2;
  final result = <int>{};
  for (var i = 0; i < segments; i++) {
    final end = data.getUint16(ends + i * 2);
    final start = data.getUint16(starts + i * 2);
    final delta = data.getInt16(deltas + i * 2);
    final rangeOffsetAt = rangeOffsets + i * 2;
    final rangeOffset = data.getUint16(rangeOffsetAt);
    for (var c = start; c <= end && c != 0xFFFF; c++) {
      int glyph;
      if (rangeOffset == 0) {
        glyph = (c + delta) & 0xFFFF;
      } else {
        final glyphAt = rangeOffsetAt + rangeOffset + (c - start) * 2;
        glyph = data.getUint16(glyphAt);
        if (glyph != 0) glyph = (glyph + delta) & 0xFFFF;
      }
      if (glyph != 0) result.add(c);
    }
  }
  return result;
}
