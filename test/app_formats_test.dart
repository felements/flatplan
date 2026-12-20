import 'package:flatplan/l10n/formats.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(initializeDateFormatting);

  final may = DateTime(2026, 5, 26, 15, 45);
  final december = DateTime(2026, 12, 26, 15, 45);

  group('en', () {
    final formats = AppFormats('en');

    test('currency', () {
      expect(formats.currency('EUR').format(1234.5), '€1,234.50');
      expect(
        formats.currency('CZK', decimalDigits: 0).format(1234.5),
        'Kč1,235',
      );
    });

    test('wholeNumber', () {
      expect(formats.wholeNumber().format(12345), '12,345');
    });

    test('oneDecimal keeps the decimal even for a whole number', () {
      expect(formats.oneDecimal().format(14.3), '14.3');
      expect(formats.oneDecimal().format(3), '3.0');
      expect(formats.oneDecimal().format(1234.56), '1,234.6');
    });

    test('dates', () {
      expect(formats.monthDay().format(may), 'May 26');
      expect(formats.dayMonth().format(december), '26 Dec');
      expect(formats.monthYear().format(may), 'May 2026');
      expect(formats.monthShortYear().format(may), 'May 26');
      expect(formats.fullDate().format(december), 'Dec 26, 2026');
      expect(formats.dateTime().format(december), 'December 26, 3:45 PM');
    });

    test('dayMonthYear reads day first, as the app always showed it', () {
      expect(formats.dayMonthYear().format(may), '26 May 2026');
      expect(formats.dayMonthYear().format(DateTime(2026, 9, 3)), '3 Sep 2026');
    });

    test('a regional English keeps the English patterns', () {
      final british = AppFormats('en_GB');
      expect(british.dayMonth().format(december), '26 Dec');
      expect(british.dateTime().format(december), 'December 26, 3:45 PM');
      expect(british.dayMonthYear().format(may), '26 May 2026');
    });
  });

  group('ru', () {
    final formats = AppFormats('ru');

    test('currency', () {
      expect(formats.currency('EUR').format(1234.5), '1\u00a0234,50\u00a0€');
    });

    test('oneDecimal uses the decimal comma', () {
      expect(formats.oneDecimal().format(14.3), '14,3');
      expect(formats.oneDecimal().format(3), '3,0');
    });

    test('dates', () {
      expect(formats.monthDay().format(may), '26 мая');
      expect(formats.dayMonth().format(december), '26 дек.');
      // A month on its own is the standalone form, not the genitive "мая".
      expect(formats.monthShortYear().format(may), 'май 26');
      expect(formats.dateTime().format(december), '26 декабря 15:45');
    });

    test('dayMonthYear follows the language, the month in its date form', () {
      // intl writes "г." after a narrow no-break space (U+202F).
      expect(formats.dayMonthYear().format(may), '26 мая 2026\u202fг.');
    });
  });

  test('de', () {
    final formats = AppFormats('de');
    expect(formats.currency('EUR').format(1234.5), '1.234,50\u00a0€');
    expect(formats.monthDay().format(may), '26. Mai');
    expect(formats.dayMonthYear().format(may), '26. Mai 2026');
    expect(formats.oneDecimal().format(1234.5), '1.234,5');
  });

  test('cs', () {
    expect(AppFormats('cs').monthYear().format(may), 'květen 2026');
  });
}
