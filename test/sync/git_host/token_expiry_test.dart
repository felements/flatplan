import 'package:flatplan/src/sync/git_host/token_expiry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parseTokenExpiry reads a date-only value', () {
    expect(parseTokenExpiry('2026-12-31'), DateTime(2026, 12, 31));
  });

  test('parseTokenExpiry gives null for a missing or non-string value', () {
    expect(parseTokenExpiry(null), isNull);
    expect(parseTokenExpiry(42), isNull);
  });

  test('formatTokenDate pads month and day', () {
    expect(formatTokenDate(DateTime(2027, 1, 5)), '2027-01-05');
  });
}
