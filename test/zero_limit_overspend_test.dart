import 'package:flatplan/src/app_theme.dart';
import 'package:flatplan/src/components/category_tile.dart';
import 'package:flatplan/src/logic/period_extensions.dart';
import 'package:flatplan/src/logic/period_stats.dart';
import 'package:flatplan/src/logic/period_stats_markdown.dart';
import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/providers/repository_provider.dart';
import 'package:flatplan/src/storage/period_repository.dart';
import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flatplan/src/views/category_detail_view.dart';
import 'package:flatplan/src/views/dashboard_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/localized_app.dart';

const _green = Color(0xFF6ABF69);
const _amber = Color(0xFFE0A030);

DateTime _midnightDaysAgo(int days) {
  final d = DateTime.now().subtract(Duration(days: days));
  return DateTime(d.year, d.month, d.day);
}

/// A category named [name], also its id, with one payment of [spent].
Category _category(
  String name, {
  required double limit,
  double spent = 0,
  CategoryType type = CategoryType.optionalExpense,
}) => Category(
  id: name,
  name: name,
  type: type,
  limit: limit,
  factExpenses: [
    if (spent > 0)
      FactExpense(
        id: '$name-payment',
        amount: spent,
        timestamp: _midnightDaysAgo(1).add(const Duration(hours: 12)),
      ),
  ],
);

Period _period(List<Category> categories) => Period(
  id: 'current',
  name: 'Current',
  startDate: _midnightDaysAgo(5),
  baseCurrency: 'EUR',
  lastModified: _midnightDaysAgo(5),
  categories: categories,
);

Future<void> _pump(
  WidgetTester tester,
  Widget view,
  List<Category> categories,
) async {
  tester.view.physicalSize = const Size(2400, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final repo = PeriodRepository(workspace: MemoryWorkspace());
  // The repository loads asynchronously, so the whole load runs on the real
  // clock rather than the test's fake one.
  await tester.runAsync(() async {
    await repo.savePeriod(_period(categories));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [periodRepositoryProvider.overrideWith((ref) => repo)],
        child: localizedApp(view, theme: AppTheme.darkTheme),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 300));
    await tester.pump();
    await Future<void>.delayed(const Duration(milliseconds: 300));
    await tester.pump();
  });
}

Future<void> _pumpDashboard(WidgetTester tester, List<Category> categories) =>
    _pump(tester, const DashboardView(periodId: 'current'), categories);

Future<void> _pumpDetail(WidgetTester tester, Category category) => _pump(
  tester,
  CategoryDetailView(periodId: 'current', categoryId: category.id),
  [category],
);

/// How full the bar of the tile named [name] is, and its colour.
({double? value, Color? color}) _bar(WidgetTester tester, String name) {
  final bar = tester.widget<LinearProgressIndicator>(
    find.descendant(
      of: find.widgetWithText(CategoryTile, name),
      matching: find.byType(LinearProgressIndicator),
    ),
  );
  return (value: bar.value, color: bar.valueColor?.value);
}

/// The background and text colour of the header badge reading [text].
({Color? background, Color? text}) _badge(WidgetTester tester, Pattern text) {
  final label = find.textContaining(text);
  final box = tester.widget<Container>(
    find.ancestor(of: label, matching: find.byType(Container)).first,
  );
  return (
    background: (box.decoration! as BoxDecoration).color,
    text: tester.widget<Text>(label).style?.color,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final colors = AppTheme.darkTheme.colorScheme;

  group('dashboard tile', () {
    for (final type in [
      CategoryType.optionalExpense,
      CategoryType.mandatoryExpense,
    ]) {
      testWidgets('spending against a zero limit fills the bar in the error '
          'colour (${type.name})', (tester) async {
        await _pumpDashboard(tester, [
          _category('No-buy', limit: 0, spent: 40, type: type),
        ]);

        expect(_bar(tester, 'No-buy'), (value: 1.0, color: colors.error));
        final amounts = tester.widget<Text>(
          find.descendant(
            of: find.widgetWithText(CategoryTile, 'No-buy'),
            matching: find.textContaining(' / '),
          ),
        );
        expect(amounts.style?.color, colors.error);
      });
    }

    testWidgets('a zero limit nothing was spent against keeps an empty bar', (
      tester,
    ) async {
      await _pumpDashboard(tester, [_category('No-buy', limit: 0)]);

      expect(_bar(tester, 'No-buy'), (value: 0.0, color: _green));
    });

    testWidgets('a category with a limit turns red 5% past it, as before', (
      tester,
    ) async {
      await _pumpDashboard(tester, [
        _category('Slightly', limit: 100, spent: 104),
        _category('Clearly', limit: 100, spent: 105),
      ]);

      expect(_bar(tester, 'Slightly'), (value: 1.0, color: _amber));
      expect(_bar(tester, 'Clearly'), (value: 1.0, color: colors.error));
    });

    testWidgets('an unplanned income is no overspend', (tester) async {
      await _pumpDashboard(tester, [
        _category('Gift', limit: 0, spent: 40, type: CategoryType.income),
      ]);

      expect(_bar(tester, 'Gift'), (value: 0.0, color: _green));
    });
  });

  group('category header', () {
    testWidgets('spending against a zero limit turns the badge red', (
      tester,
    ) async {
      await _pumpDetail(tester, _category('No-buy', limit: 0, spent: 40));

      expect(_badge(tester, 'Remaining:'), (
        background: colors.errorContainer,
        text: colors.onErrorContainer,
      ));
    });

    testWidgets('a zero limit nothing was spent against keeps the gold badge', (
      tester,
    ) async {
      await _pumpDetail(tester, _category('No-buy', limit: 0));

      expect(_badge(tester, 'Remaining:'), (
        background: colors.primary.withValues(alpha: 0.15),
        text: colors.primary,
      ));
    });

    testWidgets('an unplanned income keeps the green Extra badge', (
      tester,
    ) async {
      await _pumpDetail(
        tester,
        _category('Gift', limit: 0, spent: 40, type: CategoryType.income),
      );

      expect(_badge(tester, 'Extra:'), (
        background: _green.withValues(alpha: 0.15),
        text: _green,
      ));
    });
  });

  group('what the colour must not change', () {
    final period = _period([
      _category('No-buy', limit: 0, spent: 40),
      _category('Within', limit: 100, spent: 50),
      _category('Over', limit: 100, spent: 150),
    ]);
    final now = _midnightDaysAgo(0);
    final stats = periodStatsFor(
      period: period,
      allPeriods: [period],
      now: now,
    );

    test('a zero limit has no heat, so it sorts below the rest', () {
      expect(
        [for (final c in stats.categoryStats) (c.name, c.heatPercentage)],
        [('Over', 1.5), ('Within', 0.5), ('No-buy', 0.0)],
      );
    });

    test('the export states the overspend without a made-up heat', () {
      final md = formatCurrentPeriodStatsMarkdown(
        period: period,
        stats: stats,
        endDate: effectiveEndDate(period, [period]),
        now: now,
      );

      expect(
        md,
        contains('| No-buy | Optional | no | 0 | 40 | -40 | 0% | yes |'),
      );
      expect(
        md,
        contains('- No-buy (Optional): spent 40 with no budget — over by 40\n'),
      );
    });
  });
}
