import 'package:flatplan/l10n/app_localizations.dart';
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

  // One row per shipped language: what intl gives for it, read once by a
  // person. U+00A0 is a no-break space, U+202F the narrow one.
  const rows = {
    'ru': (
      currency: '12\u00a0345,50\u00a0€',
      oneDecimal: '1\u00a0234,5',
      input: '1234,50',
      monthDay: '26 мая',
      monthYear: 'май 2026\u202fг.',
      monthShortYear: 'май 26',
      dayMonthYear: '26 мая 2026\u202fг.',
      dateTime: '26 декабря 15:45',
    ),
    'uk': (
      currency: '12\u00a0345,50\u00a0€',
      oneDecimal: '1\u00a0234,5',
      input: '1234,50',
      monthDay: '26 трав.',
      monthYear: 'трав. 2026\u202fр.',
      monthShortYear: 'трав. 26',
      dayMonthYear: '26 трав. 2026\u202fр.',
      dateTime: '26 грудня 15:45',
    ),
    // Czech and Slovak write a short date in figures.
    'cs': (
      currency: '12\u00a0345,50\u00a0€',
      oneDecimal: '1\u00a0234,5',
      input: '1234,50',
      monthDay: '26. 5.',
      monthYear: 'květen 2026',
      monthShortYear: 'kvě 26',
      dayMonthYear: '26. 5. 2026',
      dateTime: '26. prosince 15:45',
    ),
    'sk': (
      currency: '12\u00a0345,50\u00a0€',
      oneDecimal: '1\u00a0234,5',
      input: '1234,50',
      monthDay: '26. 5.',
      monthYear: 'máj 2026',
      monthShortYear: 'máj 26',
      dayMonthYear: '26. 5. 2026',
      dateTime: '26. decembra 15:45',
    ),
    // CLDR abbreviates the Polish month without its case: "maj", not "maja".
    'pl': (
      currency: '12\u00a0345,50\u00a0€',
      oneDecimal: '1\u00a0234,5',
      input: '1234,50',
      monthDay: '26 maj',
      monthYear: 'maj 2026',
      monthShortYear: 'maj 26',
      dayMonthYear: '26 maj 2026',
      dateTime: '26 grudnia 15:45',
    ),
    'de': (
      currency: '12.345,50\u00a0€',
      oneDecimal: '1.234,5',
      input: '1234,50',
      monthDay: '26. Mai',
      monthYear: 'Mai 2026',
      monthShortYear: 'Mai 26',
      dayMonthYear: '26. Mai 2026',
      dateTime: '26. Dezember 15:45',
    ),
    'it': (
      currency: '12.345,50\u00a0€',
      oneDecimal: '1.234,5',
      input: '1234,50',
      monthDay: '26 mag',
      monthYear: 'mag 2026',
      monthShortYear: 'mag 26',
      dayMonthYear: '26 mag 2026',
      dateTime: '26 dicembre 15:45',
    ),
    // The dot only before a year is CLDR's own.
    'ka': (
      currency: '12\u00a0345,50\u00a0€',
      oneDecimal: '1\u00a0234,5',
      input: '1234,50',
      monthDay: '26 მაი',
      monthYear: 'მაი. 2026',
      monthShortYear: 'მაი 26',
      dayMonthYear: '26 მაი. 2026',
      dateTime: '26 დეკემბერი 15:45',
    ),
    'es': (
      currency: '12.345,50\u00a0€',
      oneDecimal: '1.234,5',
      input: '1234,50',
      monthDay: '26 may',
      monthYear: 'may 2026',
      monthShortYear: 'may 26',
      dayMonthYear: '26 may 2026',
      dateTime: '26 de diciembre 15:45',
    ),
    'pt': (
      currency: '€\u00a012.345,50',
      oneDecimal: '1.234,5',
      input: '1234,50',
      monthDay: '26 de mai.',
      monthYear: 'mai. de 2026',
      monthShortYear: 'mai. 26',
      dayMonthYear: '26 de mai. de 2026',
      dateTime: '26 de dezembro 15:45',
    ),
    'tr': (
      currency: '€12.345,50',
      oneDecimal: '1.234,5',
      input: '1234,50',
      monthDay: '26 May',
      monthYear: 'May 2026',
      monthShortYear: 'May 26',
      dayMonthYear: '26 May 2026',
      dateTime: '26 Aralık 15:45',
    ),
  };

  for (final MapEntry(key: locale, value: row) in rows.entries) {
    test('$locale formats', () {
      final formats = AppFormats(locale);
      expect((
        currency: formats.currency('EUR').format(12345.5),
        oneDecimal: formats.oneDecimal().format(1234.5),
        input: formats.amountInput().format(1234.5),
        monthDay: formats.monthDay().format(may),
        monthYear: formats.monthYear().format(may),
        monthShortYear: formats.monthShortYear().format(may),
        dayMonthYear: formats.dayMonthYear().format(may),
        dateTime: formats.dateTime().format(december),
      ), row);
    });
  }

  test('every shipped language has its row', () {
    final shipped = AppLocalizations.supportedLocales.map(
      (locale) => locale.toLanguageTag(),
    );
    expect({'en', ...rows.keys}, shipped.toSet());
  });
}
