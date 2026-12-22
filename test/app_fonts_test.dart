import 'dart:io';

import 'package:flatplan/main.dart';
import 'package:flatplan/src/app_fonts.dart';
import 'package:flatplan/src/storage/locale_settings_service.dart';
import 'package:flatplan/src/app_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yaml/yaml.dart';

import 'helpers/font_tables.dart';

/// The fonts FlatPlan bundles: Outfit draws Latin letters and every digit,
/// and Google Sans, after it in the theme's fallback, draws what Outfit
/// lacks. A family Flutter cannot find, or a letter the companion lost in a
/// rebuild, shows in whatever font the system has, with no error anywhere,
/// so these tests read the bundled files themselves.
void main() {
  const outfitAsset = 'assets/fonts/Outfit-VariableFont_wght.ttf';
  const companionAsset = 'assets/fonts/GoogleSans-Companion-VariableFont_wght.ttf';
  const outfitLicense = 'assets/fonts/OFL-Outfit.txt';
  const companionLicense = 'assets/fonts/OFL-GoogleSans.txt';

  Set<int> codePoints(String path) =>
      fontCodePoints(File(path).readAsBytesSync());

  /// Each family `pubspec.yaml` declares, with its font assets.
  Map<String, List<String>> declaredFamilies() {
    final pubspec = loadYaml(File('pubspec.yaml').readAsStringSync()) as YamlMap;
    final fonts = (pubspec['flutter'] as YamlMap)['fonts'] as YamlList;
    return {
      for (final family in fonts.cast<YamlMap>())
        family['family'] as String: [
          for (final font in (family['fonts'] as YamlList).cast<YamlMap>())
            font['asset'] as String,
        ],
    };
  }

  test("font table reader sees Outfit's Latin and not its missing Cyrillic", () {
    final outfit = codePoints(outfitAsset);
    expect(outfit, containsAll('Ařł'.runes));
    expect(outfit.contains('Ж'.runes.single), isFalse);
    expect(outfit.contains('₽'.runes.single), isFalse);

    final weight = fontWeightAxis(File(outfitAsset).readAsBytesSync());
    expect(weight, isNotNull);
    expect(weight!.min, lessThanOrEqualTo(100));
    expect(weight.max, greaterThanOrEqualTo(900));
  });

  test('companion covers Russian, Ukrainian and Georgian letters and the signs Outfit lacks', () {
    // Russian and Ukrainian, then a few letters of Kazakh, Serbian and
    // Belarusian: user data (a category name) in any Cyrillic language
    // stays in one font.
    const cyrillic = 'АБВГҐДЕЁЄЖЗИІЇЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯ'
        'ӘҒҚҢӨҰҮҺЂЉЊЋЏЎ';
    final georgian = String.fromCharCodes([for (var c = 0x10D0; c <= 0x10F0; c++) c]);
    final required = '$cyrillic${cyrillic.toLowerCase()}$georgian₽₴₾₺№';

    final companion = codePoints(companionAsset);
    final missing = required.runes.where((c) => !companion.contains(c));
    expect(String.fromCharCodes(missing), isEmpty);
  });

  test('companion keeps the weights the app uses', () {
    final weight = fontWeightAxis(File(companionAsset).readAsBytesSync());
    expect(weight, isNotNull, reason: 'a static file would make Flutter fake the bold');
    expect(weight!.min, lessThanOrEqualTo(400));
    expect(weight.max, greaterThanOrEqualTo(700));
  });

  test('pubspec declares both families and ships their licences', () {
    expect(declaredFamilies(), {
      'Outfit': [outfitAsset],
      'Google Sans': [companionAsset],
    });

    final pubspec = loadYaml(File('pubspec.yaml').readAsStringSync()) as YamlMap;
    final assets = (pubspec['flutter'] as YamlMap)['assets'] as YamlList;
    expect(assets, containsAll([outfitLicense, companionLicense]));
    for (final path in [outfitAsset, companionAsset, outfitLicense, companionLicense]) {
      expect(File(path).existsSync(), isTrue, reason: path);
    }
  });

  List<TextStyle> styles(TextTheme theme) => [
    for (final style in [
      theme.displayLarge, theme.displayMedium, theme.displaySmall,
      theme.headlineLarge, theme.headlineMedium, theme.headlineSmall,
      theme.titleLarge, theme.titleMedium, theme.titleSmall,
      theme.bodyLarge, theme.bodyMedium, theme.bodySmall,
      theme.labelLarge, theme.labelMedium, theme.labelSmall,
    ])
      style!,
  ];

  /// The text styles the theme builds for components, which Material uses
  /// as they are rather than merging the text theme into them.
  Map<String, TextStyle?> componentStyles(ThemeData theme) => {
    'app bar title': theme.appBarTheme.titleTextStyle,
    'elevated button': theme.elevatedButtonTheme.style?.textStyle?.resolve({}),
    'rail selected label': theme.navigationRailTheme.selectedLabelTextStyle,
    'rail unselected label': theme.navigationRailTheme.unselectedLabelTextStyle,
    'dialog title': theme.dialogTheme.titleTextStyle,
    'snack bar': theme.snackBarTheme.contentTextStyle,
  };

  // Material's typography differs per platform: on Linux its styles carry a
  // fallback list of their own (Ubuntu, Cantarell, DejaVu Sans, …), which
  // must not win over the companion. `flutter test` runs as Android unless
  // told otherwise.
  group('under each platform typography', () {
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    for (final platform in TargetPlatform.values) {
      test('${platform.name}: every style draws Outfit first and Google Sans after it', () {
        debugDefaultTargetPlatformOverride = platform;
        for (final theme in [AppTheme.darkTheme, AppTheme.lightTheme]) {
          for (final style in styles(theme.textTheme)) {
            expect(style.fontFamily, 'Outfit', reason: style.debugLabel);
            expect(style.fontFamilyFallback, ['Google Sans'], reason: style.debugLabel);
          }
          for (final style in styles(theme.primaryTextTheme)) {
            expect(style.fontFamilyFallback, ['Google Sans'], reason: style.debugLabel);
          }
          for (final MapEntry(key: name, value: style) in componentStyles(theme).entries) {
            if (style == null) continue;
            expect(style.fontFamily, 'Outfit', reason: name);
            expect(style.fontFamilyFallback, ['Google Sans'], reason: name);
          }
        }
        final mono = AppTheme.darkTheme.textTheme.bodyMedium!.copyWith(fontFamily: 'monospace');
        expect(mono.fontFamilyFallback, ['Google Sans']);
      });
    }

    test('the dark theme builds every component style the checks above read', () {
      expect(componentStyles(AppTheme.darkTheme).values, everyElement(isNotNull));
    });
  });

  test("the theme's families are the ones pubspec declares", () {
    final declared = declaredFamilies().keys;
    expect(declared, contains(AppFonts.primary));
    expect(declared, containsAll(AppFonts.fallback));
  });

  // Drawn with the bundled fonts loaded under their family names, as the
  // app has them: a string is only as wide as in Google Sans alone if
  // Google Sans drew it.
  group('drawn through the theme', () {
    setUpAll(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      for (final (family, path) in [('Outfit', outfitAsset), ('Google Sans', companionAsset)]) {
        final bytes = ByteData.sublistView(File(path).readAsBytesSync());
        await (FontLoader(family)..addFont(Future.value(bytes))).load();
      }
    });
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    /// The theme as `Theme.of` hands it to widgets: the raw text theme has
    /// no sizes, Material merges them in from the typography's geometry.
    ThemeData sized(ThemeData theme) => ThemeData.localize(theme, theme.typography.englishLike);

    Size measure(String text, TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: TextDirection.ltr,
      )..layout();
      final size = painter.size;
      painter.dispose();
      return size;
    }

    for (final platform in TargetPlatform.values) {
      test('${platform.name}: Cyrillic and Georgian take Google Sans glyphs', () {
        debugDefaultTargetPlatformOverride = platform;
        final theme = sized(AppTheme.darkTheme);
        for (final style in [theme.textTheme.bodyMedium!, theme.dialogTheme.titleTextStyle!]) {
          final alone = style.copyWith(fontFamily: AppFonts.companion, fontFamilyFallback: const []);
          for (final text in ['Жилищныерасходы₽', 'ქართულიბიუჯეტი']) {
            expect(
              measure(text, style).width,
              closeTo(measure(text, alone).width, 0.01),
              reason: '$text in ${style.debugLabel}',
            );
          }
        }
      });
    }

    test('a Cyrillic or Georgian line is as tall as a Latin one', () {
      for (final style in styles(sized(AppTheme.darkTheme).textTheme)) {
        expect(style.fontSize, isNotNull, reason: style.debugLabel);
        final latin = measure('Rent and food', style).height;
        expect(measure('Аренда и еда', style).height, latin, reason: style.debugLabel);
        expect(measure('ქირა და საკვები', style).height, latin, reason: style.debugLabel);
      }
    });

    test('a stressed Cyrillic vowel keeps its accent on the letter', () {
      // An accent drawn by another font than its letter takes a letter's
      // room of its own (8 px at this size); attached, it adds under 1 px.
      final style = sized(AppTheme.darkTheme).textTheme.bodyLarge!;
      final added = measure('за\u0301мок', style).width - measure('замок', style).width;
      expect(added, lessThan(1));
    });
  });

  group('registerFontLicenses', () {
    setUp(TestWidgetsFlutterBinding.ensureInitialized);
    tearDown(LicenseRegistry.reset);

    test("adds both fonts' OFL texts from the bundled assets", () async {
      registerFontLicenses();

      final entries = await LicenseRegistry.licenses.toList();
      for (final family in ['Outfit', 'Google Sans']) {
        final entry = entries.singleWhere(
          (e) => e.packages.length == 1 && e.packages.single == family,
          orElse: () => fail('no licence registered for $family'),
        );
        final text = entry.paragraphs.map((p) => p.text).join('\n');
        expect(text, contains('SIL Open Font License'), reason: family);
      }
    });
  });

  test('startUp registers the font licences', () async {
    SharedPreferences.setMockInitialValues({});
    addTearDown(LicenseRegistry.reset);

    await startUp(localeSettings: LocaleSettingsService(supportedTags: ['en']));

    final entries = await LicenseRegistry.licenses.toList();
    expect(entries.expand((e) => e.packages), containsAll(['Outfit', 'Google Sans']));
  });
}
