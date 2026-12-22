import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Cards [cardWidth] wide, as many to a row as fit, every card as tall as
/// the tallest in its row: a title that wraps in a long language makes its
/// whole row a line taller, not one card. A window narrower than a card gets
/// one card per row, as wide as the window.
///
/// The dashboard's summary row. Each card fills the height its row gives it,
/// so a card's background reaches the row's bottom.
class CardRows extends StatelessWidget {
  const CardRows({
    super.key,
    required this.cards,
    this.cardWidth = 260,
    this.gap = 16,
  });

  final List<Widget> cards;

  /// The width of every card.
  final double cardWidth;

  /// The space between two cards, across and down.
  final double gap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = math.min(cardWidth, constraints.maxWidth);
      final perRow = math.max(
        1,
        ((constraints.maxWidth + gap) / (width + gap)).floor(),
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var start = 0; start < cards.length; start += perRow) ...[
            if (start > 0) SizedBox(height: gap),
            IntrinsicHeight(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (
                    var i = start;
                    i < math.min(start + perRow, cards.length);
                    i++
                  ) ...[
                    if (i > start) SizedBox(width: gap),
                    SizedBox(width: width, child: cards[i]),
                  ],
                ],
              ),
            ),
          ],
        ],
      );
    },
  );
}
