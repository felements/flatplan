import 'package:flatplan/l10n/app_localizations.dart';
import 'package:flatplan/l10n/formats.dart';
import 'package:flatplan/src/logic/amount_input.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  /// Reads [text] in a language that writes decimals with a point (English)
  /// and in one that writes them with a comma (German, Russian, Czech, …).
  double? point(String text) => parseAmount(text, decimalSeparator: '.');
  double? comma(String text) => parseAmount(text, decimalSeparator: ',');

  group('parseAmount', () {
    test('reads a decimal point and a decimal comma in every language', () {
      for (final read in [point, comma]) {
        expect(read('500.50'), 500.5);
        expect(read('500,50'), 500.5);
        expect(read('0,5'), 0.5);
        expect(read('12.3'), 12.3);
        expect(read(',5'), 0.5);
      }
    });

    test('ignores the spaces around the amount', () {
      expect(point(' 12 '), 12);
    });

    test('reads a whole number', () {
      expect(point('12'), 12);
      expect(point('1234567'), 1234567);
    });

    test('with both separators the last one is the decimal', () {
      for (final read in [point, comma]) {
        expect(read('1,234.50'), 1234.5);
        expect(read('1.234,50'), 1234.5);
        expect(read('1,234,567.8'), 1234567.8);
        expect(read('1.234.567,8'), 1234567.8);
      }
    });

    test('a separator before three digits follows the language', () {
      expect(point('1,000'), 1000);
      expect(point('12,345'), 12345);
      expect(point('1.000'), 1);
      expect(comma('1.000'), 1000);
      expect(comma('12.345'), 12345);
      expect(comma('1,000'), 1);
    });

    test('a zero before the separator makes it the decimal', () {
      expect(point('0,500'), 0.5);
      expect(comma('0.500'), 0.5);
    });

    test('a repeated separator groups thousands', () {
      for (final read in [point, comma]) {
        expect(read('1,234,567'), 1234567);
        expect(read('1.234.567'), 1234567);
      }
    });

    test('spaces of every width group thousands', () {
      expect(comma('1 234,50'), 1234.5);
      expect(comma('1\u{00A0}234,50'), 1234.5);
      expect(comma('1\u{202F}234'), 1234);
      expect(point('1 234 567.89'), 1234567.89);
    });

    test('a separator still waiting for its decimals is no error', () {
      expect(point('12.'), 12);
      expect(comma('12,'), 12);
      expect(point('1,234.'), 1234);
    });

    test('is null for separators that fit no number', () {
      for (final text in [
        '1,23,4',
        '1.2.3',
        '1,2345.6',
        '1.234,567.8',
        '1234,567.8',
        ',',
        '.',
        ',123,456',
        // Spaces group in threes too.
        '12 50',
        '1 2',
        '1 234 5',
      ]) {
        expect(point(text), isNull, reason: text);
        expect(comma(text), isNull, reason: text);
      }
    });

    test('is null for text that is no number', () {
      for (final text in ['abc', '12 EUR', '-', '+', '1-2']) {
        expect(point(text), isNull, reason: text);
      }
    });

    // `double.parse` takes these; one saved as a payment makes the period
    // file unreadable.
    test('is null for what only a programmer calls a number', () {
      for (final text in [
        'NaN',
        'Infinity',
        '-Infinity',
        '1e3',
        '5e2',
        '1e999',
        '0x10',
        '9' * 400,
      ]) {
        expect(point(text), isNull, reason: text);
      }
    });

    test('reads a sign, grouped or not', () {
      expect(point('-5'), -5);
      expect(point('-1,000'), -1000);
      expect(point('+1,000'), 1000);
    });

    test('is null for an empty or blank field', () {
      expect(point(''), isNull);
      expect(point('   '), isNull);
    });
  });

  group('mayBecomeAmount', () {
    bool may(String text) => mayBecomeAmount(text, decimalSeparator: '.');

    test('holds for every step of typing an amount', () {
      for (final amount in [
        '1,234,567.89',
        '1.234.567,89',
        '1 234 567.89',
        '-5',
        '.5',
        ',5',
        '0.05',
      ]) {
        for (var end = 1; end <= amount.length; end++) {
          final typed = amount.substring(0, end);
          expect(may(typed), isTrue, reason: typed);
        }
      }
    });

    test('fails once no more digits can make it an amount', () {
      for (final text in ['abc', '1.2.3', '1,23,', '12e', '1,2345,', '1 2 3']) {
        expect(may(text), isFalse, reason: text);
      }
    });
  });

  group('in every shipped language', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final formats = AppFormats(locale.toLanguageTag());
      double? read(String text) =>
          parseAmount(text, decimalSeparator: formats.decimalSeparator);

      test('${locale.languageCode}: an amount typed as the app shows it', () {
        for (final amount in [0.5, 12.0, 999.99, 1000.0, 1234.5, 1234567.89]) {
          final shown = formats.amount().format(amount);
          expect(read(shown), amount, reason: shown);
        }
        final whole = formats.wholeNumber().format(1234);
        expect(read(whole), 1234, reason: whole);
      });

      test('${locale.languageCode}: a prefilled amount reads back', () {
        for (final amount in [0.5, 1100.0, 1234567.89, 33.333, 0.125]) {
          for (final minDecimals in [0, 2]) {
            final field = formats
                .amountInput(minDecimals: minDecimals)
                .format(amount);
            expect(read(field), amount, reason: field);
          }
        }
        expect(formats.amountInput().format(1100), matches(r'^1100[.,]00$'));
        expect(formats.amountInput(minDecimals: 0).format(1100), '1100');
      });
    }
  });
}
