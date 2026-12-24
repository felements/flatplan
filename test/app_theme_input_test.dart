import 'package:flatplan/src/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final (name, theme) in [
    ('dark', AppTheme.darkTheme),
    ('light', AppTheme.lightTheme),
  ]) {
    // `border` has no side, and a field in error falls back to it.
    test('$name: a field in error is outlined in the error colour', () {
      final inputs = theme.inputDecorationTheme;
      for (final border in [inputs.errorBorder, inputs.focusedErrorBorder]) {
        expect(border?.borderSide.color, theme.colorScheme.error);
        expect(border?.borderSide.width, greaterThan(0));
      }
    });
  }
}
