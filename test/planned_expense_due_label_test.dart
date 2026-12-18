import 'package:flatplan/l10n/l10n.dart';
import 'package:flatplan/src/components/planned_expense_dialog.dart';
import 'package:flatplan/src/models/models.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(initializeDateFormatting);

  final l10n = lookupAppLocalizations(const Locale('en'));
  final formats = AppFormats('en');

  String label(DueDate dueDate) => formatDueDate(dueDate, l10n, formats);

  group('a day of the month reads as an English ordinal', () {
    const expected = {
      1: '1st of month',
      2: '2nd of month',
      3: '3rd of month',
      4: '4th of month',
      10: '10th of month',
      11: '11th of month',
      12: '12th of month',
      13: '13th of month',
      14: '14th of month',
      20: '20th of month',
      21: '21st of month',
      22: '22nd of month',
      23: '23rd of month',
      24: '24th of month',
      30: '30th of month',
      31: '31st of month',
    };

    for (final entry in expected.entries) {
      test('${entry.key} reads ${entry.value}', () {
        expect(label(DueDate.dayOfMonth(day: entry.key)), entry.value);
      });
    }
  });

  group('an exact date', () {
    test('reads day, short month, year', () {
      expect(label(DueDate.exact(date: DateTime(2026, 5, 26))), '26 May 2026');
    });

    test('names every month by its short English name', () {
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      for (var month = 1; month <= 12; month++) {
        expect(
          label(DueDate.exact(date: DateTime(2026, month, 3))),
          '3 ${months[month - 1]} 2026',
        );
      }
    });

    test('takes the month from the locale, standalone', () {
      // Only English ships, so the message stays English; the month is the
      // formats' own standalone short name.
      final ru = AppFormats('ru');
      expect(
        formatDueDate(DueDate.exact(date: DateTime(2026, 5, 26)), l10n, ru),
        '26 ${ru.standaloneShortMonths()[4]} 2026',
      );
    });
  });
}
