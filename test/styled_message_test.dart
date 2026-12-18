import 'package:flatplan/src/components/styled_message.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const first = '\u{E000}';
  const second = '\u{E001}';
  const a = TextSpan(
    text: '€12',
    style: TextStyle(fontWeight: FontWeight.bold),
  );
  const b = TextSpan(text: '€40');
  const parts = <String, InlineSpan>{first: a, second: b};

  test('a part lands where its marker stands', () {
    expect(styledMessage('Spent $first of $second', parts), [
      const TextSpan(text: 'Spent '),
      a,
      const TextSpan(text: ' of '),
      b,
    ]);
  });

  test('a translation may put the parts in another order', () {
    expect(styledMessage('$second – $first', parts), [
      b,
      const TextSpan(text: ' – '),
      a,
    ]);
  });

  test('text without a marker is one plain span', () {
    expect(styledMessage('plain', parts), [const TextSpan(text: 'plain')]);
  });

  test('a part whose marker the text lacks is dropped', () {
    final spans = styledMessage('Only $first here', parts);
    expect(spans, [
      const TextSpan(text: 'Only '),
      a,
      const TextSpan(text: ' here'),
    ]);
    expect(spans, isNot(contains(b)));
  });

  test('a marker used twice gives the part to both places', () {
    expect(styledMessage('$first, then $first again, not $second', parts), [
      a,
      const TextSpan(text: ', then '),
      a,
      const TextSpan(text: ' again, not '),
      b,
    ]);
  });

  test('adjacent markers leave no empty span between them', () {
    expect(styledMessage('$first$second', parts), [a, b]);
  });
}
