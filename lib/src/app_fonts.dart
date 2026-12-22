import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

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

  /// Each bundled family's licence text, an asset (`assets:` in
  /// `pubspec.yaml`). The SIL Open Font License asks for it to travel with
  /// the font.
  static const licenses = {
    primary: 'assets/fonts/OFL-Outfit.txt',
    companion: 'assets/fonts/OFL-GoogleSans.txt',
  };
}

/// Adds the bundled fonts' licences to [LicenseRegistry], which the licence
/// page (Settings → About) lists beside the packages'. The texts are read
/// from [bundle] (the app's assets by default) only when the page asks.
void registerFontLicenses({AssetBundle? bundle}) {
  LicenseRegistry.addLicense(() async* {
    final assets = bundle ?? rootBundle;
    for (final MapEntry(key: family, value: asset) in AppFonts.licenses.entries) {
      yield LicenseEntryWithLineBreaks([family], await assets.loadString(asset));
    }
  });
}
