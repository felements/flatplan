import 'package:material_ui/material_ui.dart';

/// Splits a translated [text] at each key of [parts] and puts the part in
/// place of its key, so a sentence styled in pieces stays one message a
/// translation may reorder.
///
/// A message passes private-use characters (`'\u{E000}'`, `'\u{E001}'`) as
/// the values of its placeholders and the view maps each of them to a styled
/// span: for `Spent {first} of {second}` the text arrives as
/// `Spent \u{E000} of \u{E001}`. What lies between the markers becomes a
/// plain [TextSpan]; the parts come out in the order the text has them. A
/// marker the text lacks leaves its part out; text without a marker is one
/// plain span.
List<InlineSpan> styledMessage(String text, Map<String, InlineSpan> parts) {
  if (parts.isEmpty) return text.isEmpty ? const [] : [TextSpan(text: text)];
  final marker = RegExp(parts.keys.map(RegExp.escape).join('|'));
  final spans = <InlineSpan>[];
  var start = 0;
  for (final match in marker.allMatches(text)) {
    if (match.start > start) {
      spans.add(TextSpan(text: text.substring(start, match.start)));
    }
    spans.add(parts[match.group(0)]!);
    start = match.end;
  }
  if (start < text.length) spans.add(TextSpan(text: text.substring(start)));
  return spans;
}
