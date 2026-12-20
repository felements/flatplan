/// The font families FlatPlan bundles (`fonts:` in `pubspec.yaml`).
///
/// Outfit draws Latin letters and every digit. Google Sans, cut down to
/// Cyrillic, Georgian and the signs Outfit lacks (₽ ₴ ₾ ₺ №) by
/// `tool/fonts/build_companion.sh`, follows it in the theme's
/// `fontFamilyFallback`, so it draws only those characters. Flutter falls
/// back to a system font for a family it cannot find, without an error, so
/// these names must match `pubspec.yaml` (`test/app_fonts_test.dart` checks).
abstract final class AppFonts {
  /// The app-wide typeface.
  static const primary = 'Outfit';

  /// Draws the Cyrillic and Georgian text Outfit has no letters for.
  static const companion = 'Google Sans';

  /// The families after [primary], in order.
  static const fallback = [companion];
}
