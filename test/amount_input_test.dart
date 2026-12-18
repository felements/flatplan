import 'package:flatplan/src/logic/amount_input.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parseAmount', () {
    test('reads a decimal point', () {
      expect(parseAmount('500.50'), 500.5);
    });

    test('reads a decimal comma', () {
      expect(parseAmount('500,50'), 500.5);
    });

    test('ignores the spaces around the amount', () {
      expect(parseAmount(' 12 '), 12);
    });

    test('reads a whole number', () {
      expect(parseAmount('12'), 12);
    });

    test('is null for text that is no number', () {
      expect(parseAmount('abc'), isNull);
    });

    test('is null for an empty or blank field', () {
      expect(parseAmount(''), isNull);
      expect(parseAmount('   '), isNull);
    });
  });
}
