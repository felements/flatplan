import 'package:flatplan/src/components/card_rows.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// A card whose content is [height] tall; it fills what its row gives it.
Widget _card(int index, double height) => ColoredBox(
  key: ValueKey('card$index'),
  color: const Color(0xFF000000),
  child: Align(
    alignment: Alignment.topLeft,
    child: SizedBox(width: 10, height: height),
  ),
);

Future<void> _pump(WidgetTester tester, double width, List<Widget> cards) =>
    tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: width,
            child: CardRows(cards: cards),
          ),
        ),
      ),
    );

Size _size(WidgetTester tester, int index) =>
    tester.getSize(find.byKey(ValueKey('card$index')));

double _top(WidgetTester tester, int index) =>
    tester.getTopLeft(find.byKey(ValueKey('card$index'))).dy;

void main() {
  testWidgets('cards in a row take the tallest card\'s height', (tester) async {
    // 600 px holds two 260 px cards and the 16 px gap between them.
    await _pump(tester, 600, [_card(0, 100), _card(1, 150), _card(2, 120)]);

    expect(_size(tester, 0), const Size(260, 150));
    expect(_size(tester, 1), const Size(260, 150));
    expect(_top(tester, 1), _top(tester, 0));
    expect(tester.getTopLeft(find.byKey(const ValueKey('card1'))).dx, 276);

    expect(_size(tester, 2), const Size(260, 120));
    expect(_top(tester, 2), _top(tester, 0) + 150 + 16);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a window narrower than a card gets one card per row, '
      'as wide as the window', (tester) async {
    await _pump(tester, 200, [_card(0, 100), _card(1, 150)]);

    expect(_size(tester, 0), const Size(200, 100));
    expect(_size(tester, 1), const Size(200, 150));
    expect(_top(tester, 1), 100 + 16);
    expect(tester.takeException(), isNull);
  });
}
