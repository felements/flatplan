import 'dart:io';

import 'package:flatplan/src/app_fonts.dart';
import 'package:flatplan/src/app_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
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
    const cyrillic = 'АБВГҐДЕЁЄЖЗИІЇЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯ';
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

  test('every text style of both themes draws Outfit first and Google Sans after it', () {
    for (final theme in [AppTheme.darkTheme, AppTheme.lightTheme]) {
      for (final style in styles(theme.textTheme)) {
        expect(style.fontFamily, 'Outfit');
        expect(style.fontFamilyFallback, ['Google Sans']);
      }
      for (final style in styles(theme.primaryTextTheme)) {
        expect(style.fontFamilyFallback, ['Google Sans']);
      }
    }
  });

  test("the theme's families are the ones pubspec declares", () {
    final declared = declaredFamilies().keys;
    expect(declared, contains(AppFonts.primary));
    expect(declared, containsAll(AppFonts.fallback));
  });

  test('a monospace style keeps the companion', () {
    final mono = AppTheme.darkTheme.textTheme.bodyMedium!.copyWith(fontFamily: 'monospace');
    expect(mono.fontFamilyFallback, ['Google Sans']);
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
}
