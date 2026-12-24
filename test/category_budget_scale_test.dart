import 'package:flatplan/l10n/app_localizations.dart';
import 'package:flatplan/src/app_fonts.dart';
import 'package:flatplan/src/app_theme.dart';
import 'package:flatplan/src/components/category_budget_scale.dart';
import 'package:flatplan/src/logic/basket_insight.dart';
import 'package:flatplan/src/logic/period_stats.dart';
import 'package:flatplan/src/logic/spending_trend.dart';
import 'package:flatplan/src/logic/typical_purchase.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/localized_app.dart';
import 'support/scale_fixtures.dart';

const _card = Key('budget-scale-card');
const _forecast = Key('budget-scale-forecast');
const _limitLabel = Key('budget-scale-limit-label');

Future<void> _pump(
  WidgetTester tester,
  CategoryStats stats, {
  double width = 1000,
  bool stacked = false,
  ThemeData? theme,
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = Size(width < 800 ? 800 : width, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    localizedApp(
      Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: width,
            child: CategoryBudgetScale(
              stats: stats,
              currency: 'CZK',
              stacked: stacked,
            ),
          ),
        ),
      ),
      theme: theme ?? AppTheme.darkTheme,
      locale: locale,
    ),
  );
}

Finder _rich(String text) => find.text(text, findRichText: true);

/// The basket state of the spec's first example, with the history [periods]
/// long and a shop every [spacing] days.
CategoryStats _basketStats({double spacing = 1.8, int periods = 3}) =>
    scaleStats(
      basket: BasketAdvice(
        snackReserve: 7299,
        basketBudget: 11544,
        tripsLeft: 14.3,
        safeBasket: 810,
        stats: BasketStats(
          snackShare: 0.32,
          tripSpacingDays: spacing,
          usualBasket: 1480,
          periodsUsed: periods,
        ),
      ),
    );

/// The typical-purchase state, with [purchases] purchases behind the median
/// and a purchase every [everyDays] days.
CategoryStats _typicalStats({int everyDays = 2, int purchases = 34}) =>
    scaleStats(
      limit: 4000,
      spent: 1450,
      daily: 150,
      typical: TypicalPurchase(
        amount: 280,
        everyDays: everyDays,
        purchasesUsed: purchases,
      ),
    );

void main() {
  // Widths decide where the limit label goes and when the legend wraps, so
  // measure with the app's own fonts rather than the test font.
  setUpAll(() async {
    for (final (family, asset) in [
      (AppFonts.primary, 'assets/fonts/Outfit-VariableFont_wght.ttf'),
      (
        AppFonts.companion,
        'assets/fonts/GoogleSans-Companion-VariableFont_wght.ttf',
      ),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
    }
  });

  testWidgets('basket and a trend over the limit', (tester) async {
    await _pump(tester, stateBasketOver);

    for (final text in [
      'Kč810',
      'safe per shop',
      'usual shop Kč1,480',
      'Kč725',
      'per day left',
      'Budget',
      'Forecast',
      'Limit Kč25,000',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    for (final text in [
      'Spent Kč6,157',
      'Small purchases Kč7,299 · 32% of limit',
      'Shops Kč11,544 = 14.3 × Kč810 · one every 1.8 days',
      "At last period's pace, Kč1,026 / day → Kč32,825 · Kč7,825 over budget",
    ]) {
      expect(_rich(text), findsOneWidget, reason: text);
    }
    expect(find.byTooltip('Based on your last 3 periods.'), findsOneWidget);
    expect(
      find.byTooltip(
        'Small purchases took up to 32% of the budget in your last 3 periods.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a trend under the limit says how far under', (tester) async {
    await _pump(tester, stateEarlyUnder);

    expect(
      _rich(
        "At last period's pace, Kč760 / day → Kč23,280 · Kč1,720 under the limit",
      ),
      findsOneWidget,
    );
  });

  testWidgets('a used-up reserve is said in words', (tester) async {
    await _pump(tester, stateReserveUsedUp);

    expect(_rich('Small purchases reserve used up'), findsOneWidget);
    expect(find.textContaining('% of limit', findRichText: true), findsNothing);
  });

  testWidgets('a typical purchase comes second', (tester) async {
    await _pump(tester, stateTypical);

    expect(
      tester.getTopLeft(find.text('per day left')).dy,
      lessThan(tester.getTopLeft(find.text('typical purchase')).dy),
    );
    expect(find.text('Kč280'), findsOneWidget);
    expect(find.text('one every 2 days'), findsOneWidget);
    expect(
      _rich('Remaining Kč2,550 ≈ 9 × Kč280 · from 34 past purchases'),
      findsOneWidget,
    );
  });

  testWidgets('less than one typical purchase left is not called zero', (
    tester,
  ) async {
    await _pump(
      tester,
      scaleStats(
        limit: 4000,
        spent: 3800,
        daily: 50,
        typical: const TypicalPurchase(
          amount: 280,
          everyDays: 6,
          purchasesUsed: 34,
        ),
      ),
    );

    expect(
      _rich('Remaining Kč200 < 1 × Kč280 · from 34 past purchases'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  group('the cadence is a plural message', () {
    for (final (days, text) in [
      (1.0, 'one every day'),
      (2.0, 'one every 2 days'),
      (2.5, 'one every 2.5 days'),
      (1.8, 'one every 1.8 days'),
      // Rounded to one decimal before it is said, as before.
      (2.33, 'one every 2.3 days'),
      (2.04, 'one every 2 days'),
      // A cadence that rounds to a day is a day, not "1.0 days".
      (1.04, 'one every day'),
    ]) {
      testWidgets('$days days reads "$text"', (tester) async {
        await _pump(tester, _basketStats(spacing: days));

        expect(_rich('Shops Kč11,544 = 14.3 × Kč810 · $text'), findsOneWidget);
      });
    }

    testWidgets('a typical purchase every day and every 2 days', (
      tester,
    ) async {
      await _pump(tester, _typicalStats(everyDays: 1));
      expect(find.text('one every day'), findsOneWidget);

      await _pump(tester, _typicalStats(everyDays: 2));
      expect(find.text('one every 2 days'), findsOneWidget);
    });
  });

  group('the history length is a plural message', () {
    for (final (periods, tooltip, reserve) in [
      (
        1,
        'Based on your last 1 period.',
        'Small purchases took up to 32% of the budget in your last 1 period.',
      ),
      (
        2,
        'Based on your last 2 periods.',
        'Small purchases took up to 32% of the budget in your last 2 periods.',
      ),
      (
        3,
        'Based on your last 3 periods.',
        'Small purchases took up to 32% of the budget in your last 3 periods.',
      ),
    ]) {
      testWidgets('$periods period(s)', (tester) async {
        await _pump(tester, _basketStats(periods: periods));

        expect(find.byTooltip(tooltip), findsOneWidget);
        expect(find.byTooltip(reserve), findsOneWidget);
      });
    }
  });

  group('the purchases behind the typical purchase are a plural message', () {
    for (final (purchases, text) in [
      (1, 'Remaining Kč2,550 ≈ 9 × Kč280 · from 1 past purchase'),
      (2, 'Remaining Kč2,550 ≈ 9 × Kč280 · from 2 past purchases'),
      (34, 'Remaining Kč2,550 ≈ 9 × Kč280 · from 34 past purchases'),
    ]) {
      testWidgets('$purchases purchase(s)', (tester) async {
        await _pump(tester, _typicalStats(purchases: purchases));

        expect(_rich(text), findsOneWidget);
      });
    }
  });

  testWidgets('styled figures keep their words and their style', (
    tester,
  ) async {
    await _pump(tester, stateBasketOver);

    List<TextSpan> spansOf(String start) {
      final rich = tester.widget<RichText>(
        find.byWidgetPredicate(
          (w) => w is RichText && w.text.toPlainText().startsWith(start),
        ),
      );
      // Text.rich wraps the span it is given in one of its own.
      final inner = (rich.text as TextSpan).children!.single as TextSpan;
      return inner.children!.cast<TextSpan>();
    }

    // The forecast sentence: the rate and the verdict are the strong parts.
    final forecast = spansOf("At last period's pace");
    expect(
      [for (final span in forecast) span.text],
      [
        "At last period's pace, ",
        'Kč1,026 / day',
        ' → Kč32,825 · ',
        'Kč7,825 over budget',
      ],
    );
    expect(
      [for (final span in forecast) span.style?.fontWeight],
      [null, FontWeight.w600, null, FontWeight.w600],
    );
    expect(forecast[3].style?.color, AppTheme.darkTheme.colorScheme.error);

    // A legend item: the amount is the strong part, the rest is plain.
    final spent = spansOf('Spent');
    expect([for (final span in spent) span.text], ['Spent ', 'Kč6,157']);
    expect(spent[0].style, isNull);
    expect(spent[1].style?.fontWeight, FontWeight.w600);

    final shops = spansOf('Shops');
    expect(
      [for (final span in shops) span.text],
      ['Shops ', 'Kč11,544', ' = 14.3 × Kč810 · one every 1.8 days'],
    );
    expect(shops[2].style, isNull);

    // The Small purchases item: the amount is strong, the share is plain.
    final reserve = spansOf('Small purchases');
    expect(
      [for (final span in reserve) span.text],
      ['Small purchases ', 'Kč7,299', ' · 32% of limit'],
    );
    expect(reserve[0].style, isNull);
    expect(reserve[1].style?.fontWeight, FontWeight.w600);
    expect(reserve[2].style, isNull);

    // Under the limit the verdict is strong but not red.
    await _pump(tester, stateEarlyUnder);
    final under = spansOf("At last period's pace");
    expect(
      [for (final span in under) span.text],
      [
        "At last period's pace, ",
        'Kč760 / day',
        ' → Kč23,280 · ',
        'Kč1,720 under the limit',
      ],
    );
    expect(under[3].style?.fontWeight, FontWeight.w600);
    expect(
      under[3].style?.color,
      AppTheme.darkTheme.colorScheme.onSecondaryContainer,
    );

    // The Remaining item: its amount is strong, the rest of the sentence not.
    await _pump(tester, stateTypical);
    final remaining = spansOf('Remaining');
    expect(
      [for (final span in remaining) span.text],
      ['Remaining ', 'Kč2,550', ' ≈ 9 × Kč280 · from 34 past purchases'],
    );
    expect(remaining[0].style, isNull);
    expect(remaining[1].style?.fontWeight, FontWeight.w600);
    expect(remaining[2].style, isNull);
  });

  testWidgets('no history shows one figure and one bar', (tester) async {
    await _pump(tester, stateNoHistory);

    expect(find.text('Kč725'), findsOneWidget);
    expect(_rich('Remaining Kč18,843'), findsOneWidget);
    expect(find.text('Forecast'), findsNothing);
    expect(find.byKey(_forecast), findsNothing);
  });

  testWidgets('a limit already exceeded', (tester) async {
    await _pump(tester, stateOverLimit);

    expect(find.text('Kč0'), findsOneWidget);
    // Under the figure and in the legend.
    expect(_rich('Kč1,400 over the limit'), findsNWidgets(2));
    expect(
      _rich(
        "At last period's pace, Kč1,026 / day → Kč32,556 · Kč7,556 over budget",
      ),
      findsOneWidget,
    );
  });

  testWidgets('a finished period', (tester) async {
    await _pump(tester, stateFinished);

    expect(find.text('Kč890'), findsOneWidget);
    expect(find.text('averaged per day'), findsOneWidget);
    expect(find.text('Kč806 / day planned'), findsOneWidget);
    expect(_rich('Kč2,590 over the limit'), findsOneWidget);
    expect(find.text('per day left'), findsNothing);
    expect(find.text('Forecast'), findsNothing);
  });

  testWidgets('nothing spent still names the spent figure', (tester) async {
    await _pump(tester, scaleStats(spent: 0));

    expect(_rich('Spent Kč0'), findsOneWidget);
  });

  testWidgets('no limit shows the figures without a card', (tester) async {
    await _pump(tester, scaleStats(limit: 0, spent: 500, over: true, daily: 0));

    expect(find.text('per day left'), findsOneWidget);
    expect(find.byKey(_card), findsNothing);
  });

  testWidgets('figures sit beside the card when wide, above it when stacked', (
    tester,
  ) async {
    await _pump(tester, stateBasketOver);
    expect(
      tester.getTopRight(find.text('safe per shop')).dx,
      lessThanOrEqualTo(tester.getTopLeft(find.byKey(_card)).dx),
    );

    await _pump(tester, stateBasketOver, width: 540, stacked: true);
    expect(
      tester.getBottomLeft(find.text('per day left')).dy,
      lessThanOrEqualTo(tester.getTopLeft(find.byKey(_card)).dy),
    );
  });

  testWidgets('the limit label sits beside the mark, whole, in the card', (
    tester,
  ) async {
    for (final (name, stats, fraction, width, stacked, rightOfMark) in [
      // 165 px of bar right of the mark: room for the label there.
      ('over', stateBasketOver, 25000 / 32825, 1000.0, false, true),
      // 62 px right of the mark: too little, so it goes left.
      ('over', stateBasketOver, 25000 / 32825, 352.0, true, false),
      // The mark is the bar's right end.
      ('under', stateEarlyUnder, 1.0, 1000.0, false, false),
      ('under', stateEarlyUnder, 1.0, 352.0, true, false),
    ]) {
      await _pump(tester, stats, width: width, stacked: stacked);
      final reason = '$name at $width';
      final bar = tester.getRect(find.byKey(_forecast));
      final mark = bar.left + bar.width * fraction;
      final label = tester.getRect(find.byKey(_limitLabel));
      final card = tester.getRect(find.byKey(_card));

      if (rightOfMark) {
        expect(label.left, greaterThanOrEqualTo(mark + 7.5), reason: reason);
      } else {
        expect(label.right, lessThanOrEqualTo(mark - 7.5), reason: reason);
      }
      expect(label.left, greaterThanOrEqualTo(card.left), reason: reason);
      expect(label.right, lessThanOrEqualTo(card.right), reason: reason);
      expect(
        tester
            .renderObject<RenderParagraph>(
              find.descendant(
                of: find.byKey(_limitLabel),
                matching: find.byType(RichText),
              ),
            )
            .didExceedMaxLines,
        isFalse,
        reason: reason,
      );
    }
  });

  group('at text scale 1.5', () {
    tearDown(() {
      TestWidgetsFlutterBinding.instance.platformDispatcher
          .clearTextScaleFactorTestValue();
    });

    testWidgets('six-figure amounts fit a 400 px screen', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      await _pump(
        tester,
        scaleStats(
          limit: 250000,
          spent: 61570,
          daily: 7250,
          basket: const BasketAdvice(
            snackReserve: 72990,
            basketBudget: 115440,
            tripsLeft: 14.3,
            safeBasket: 8100,
            stats: basketHistory,
          ),
          trend: const SpendingTrend(
            recentDailyRate: 10260,
            projectedTotal: 328250,
            overshoot: 78250,
          ),
        ),
        width: 352,
        stacked: true,
      );

      expect(tester.takeException(), isNull);
      final label = tester.getRect(find.byKey(_limitLabel));
      final card = tester.getRect(find.byKey(_card));
      expect(label.left, greaterThanOrEqualTo(card.left));
      expect(label.right, lessThanOrEqualTo(card.right));
      // One line of 18 px text, not a word broken over two.
      for (final rowLabel in ['Budget', 'Forecast']) {
        expect(
          tester.getSize(find.text(rowLabel)).height,
          lessThan(30),
          reason: rowLabel,
        );
      }
    });
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('${locale.languageCode}: the row labels stay on one line', (
      tester,
    ) async {
      final l10n = lookupAppLocalizations(locale);
      for (final (width, stacked) in [(1000.0, false), (352.0, true)]) {
        await _pump(
          tester,
          stateBasketOver,
          width: width,
          stacked: stacked,
          locale: locale,
        );

        expect(tester.takeException(), isNull);
        for (final label in [
          l10n.budgetScaleBudgetRow,
          l10n.budgetScaleForecastRow,
        ]) {
          // One line of 12 px text is under 20 px high, two are over 24.
          expect(
            tester.getSize(find.text(label)).height,
            lessThan(22),
            reason: '$label, stacked: $stacked',
          );
        }
      }
    });
  }

  testWidgets('an overshoot under one unit keeps its cents', (tester) async {
    await _pump(
      tester,
      scaleStats(limit: 300, spent: 300.3, over: true, daily: 0),
    );

    // Under the figure and in the legend; "Kč0 over the limit" would say
    // nothing is over.
    expect(_rich('Kč0.30 over the limit'), findsNWidgets(2));
  });

  testWidgets('a trend with nothing to draw still shows its row', (
    tester,
  ) async {
    await _pump(
      tester,
      scaleStats(
        spent: 0,
        trend: const SpendingTrend(
          recentDailyRate: 0,
          projectedTotal: 0,
          overshoot: -25000,
        ),
      ),
    );

    expect(find.text('Forecast'), findsOneWidget);
    expect(find.byKey(_forecast), findsOneWidget);
    expect(
      _rich(
        "At last period's pace, Kč0 / day → Kč0 · Kč25,000 under the limit",
      ),
      findsOneWidget,
    );
  });

  testWidgets('renders in the light theme', (tester) async {
    await _pump(tester, stateBasketOver, theme: AppTheme.lightTheme);

    expect(find.text('safe per shop'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('drawsSlices', () {
    expect(drawsSlices(slices: 14.3, width: 400), isTrue);
    // Too many to read as shops.
    expect(drawsSlices(slices: 45, width: 400), isFalse);
    // Each slice would be under 6 px.
    expect(drawsSlices(slices: 14.3, width: 60), isFalse);
    // One shop or less is the whole segment.
    expect(drawsSlices(slices: 1.0, width: 400), isFalse);
    expect(drawsSlices(slices: 0.4, width: 400), isFalse);
  });

  test('scaleSegmentWidths', () {
    final widths = scaleSegmentWidths(
      amounts: [6157, 7299, 11544],
      axisMax: 32825,
      width: 1000,
    );
    expect(widths[0], closeTo(187.57, 0.01));
    expect(widths[1], closeTo(222.36, 0.01));
    expect(widths[2], closeTo(351.68, 0.01));

    // A sliver gets 3 px, taken off the widest.
    expect(
      scaleSegmentWidths(amounts: [50, 24950], axisMax: 25000, width: 500),
      [3, 497],
    );
    expect(scaleSegmentWidths(amounts: [0, 100], axisMax: 100, width: 200), [
      0,
      200,
    ]);
  });
}
