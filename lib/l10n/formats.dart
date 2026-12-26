import 'package:intl/intl.dart';

/// The number and date formats of one locale, for the views.
///
/// A view reads them through `context.formats` (see `l10n.dart`), so every
/// amount and date follows the language the app shows, and a format is never
/// held in a `static` or a field built before there is a locale. Pure `intl`,
/// no Flutter, so a test needs no widget tree.
///
/// English (`en`, or a regional `en_…`) keeps the patterns the app always
/// showed ("26 Dec", "December 26, 3:45 PM") in every variant. Other
/// languages take `intl`'s own skeleton, which orders and inflects the parts
/// the way that language does.
///
/// A date format needs `intl`'s date data of the locale loaded. In the app
/// the Material delegates (`appLocalizationsDelegates`) load it while the
/// localizations load; a test that builds an [AppFormats] without a widget
/// tree calls `initializeDateFormatting()` itself.
class AppFormats {
  /// The formats of [locale], a name `intl` knows (`en`, `ru`, `pt_BR`).
  AppFormats(this.locale);

  final String locale;

  bool get _english => locale == 'en' || locale.startsWith('en_');

  /// An amount in the currency [code] (`EUR`), with the currency's usual
  /// digits unless [decimalDigits] says otherwise.
  NumberFormat currency(String code, {int? decimalDigits}) =>
      NumberFormat.simpleCurrency(
        locale: locale,
        name: code,
        decimalDigits: decimalDigits,
      );

  /// An amount without its currency, digits grouped: `1,234.50`, `1.234,50`.
  NumberFormat amount() =>
      NumberFormat.decimalPatternDigits(locale: locale, decimalDigits: 2);

  /// An amount as a text field starts with it: the locale's decimal separator
  /// and no grouping, so it stays easy to edit (`1234.50`, `1234,50`). It
  /// shows at least [minDecimals] decimals and up to six, so an amount with
  /// more than two is not rounded by a save that left the field alone.
  NumberFormat amountInput({int minDecimals = 2}) =>
      NumberFormat('0.${'0' * minDecimals}'.padRight(8, '#'), locale);

  /// What the locale writes between a number's whole part and its decimals:
  /// `.` or `,`.
  String get decimalSeparator =>
      NumberFormat.decimalPattern(locale).symbols.DECIMAL_SEP;

  /// A whole number with the locale's digit grouping: `12,345`.
  NumberFormat wholeNumber() =>
      NumberFormat.decimalPatternDigits(locale: locale, decimalDigits: 0);

  /// A number with exactly one decimal and the locale's decimal separator:
  /// `14.3`, `3.0`; a Russian or Czech reader gets `14,3`.
  NumberFormat oneDecimal() =>
      NumberFormat.decimalPatternDigits(locale: locale, decimalDigits: 1);

  /// Month and day, month first where the language puts it first: `May 26`.
  DateFormat monthDay() => DateFormat.MMMd(locale);

  /// Day and month, as English writes a range's ends: `26 Dec`.
  DateFormat dayMonth() =>
      _english ? DateFormat('d MMM', 'en') : DateFormat.MMMd(locale);

  /// Month and year: `May 2026`. Slovak, whose skeleton is figures only
  /// (`5/2026`), names the month as its neighbours do: `máj 2026`.
  DateFormat monthYear() =>
      locale == 'sk' ? DateFormat('LLLL y', locale) : DateFormat.yMMM(locale);

  /// A short month name with a two-digit year, the month in its standalone
  /// form (Russian `май 26`, not the genitive `мая`): `May 26`.
  DateFormat monthShortYear() => DateFormat('LLL yy', locale);

  /// The full date: `Dec 26, 2026`.
  DateFormat fullDate() => DateFormat.yMMMd(locale);

  /// A date with its time of day: `December 26, 3:45 PM`.
  DateFormat dateTime() => _english
      ? DateFormat('MMMM d, h:mm a', 'en')
      : DateFormat.MMMMd(locale).add_jm();

  /// Day, short month and year, the day first as English always wrote an
  /// exact due date (`26 May 2026`); another language takes its own order
  /// and inflection (`26 мая 2026 г.`, `26. Mai 2026`).
  DateFormat dayMonthYear() =>
      _english ? DateFormat('d MMM y', 'en') : DateFormat.yMMMd(locale);
}
