import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../l10n/delegates.dart';
import '../providers/locale_setting_provider.dart';

/// The Settings control that picks the app language.
///
/// The first entry is "System" (the stored value `null`), labelled with the
/// language the system setting resolves to today, so the user sees what
/// following the system means. Every supported language follows, each under its
/// own name: English first, the rest sorted by that name. A name is never
/// translated into the current language, so a user who landed in a language
/// they cannot read can still find their own.
class LanguagePicker extends ConsumerWidget {
  const LanguagePicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selected = ref.watch(localeSettingProvider).value;

    final supported = AppLocalizations.supportedLocales;
    final systemLocale = resolveAppLocale(
      WidgetsBinding.instance.platformDispatcher.locales,
      supported,
    );

    return DropdownButtonFormField<Locale?>(
      key: const Key('language-picker'),
      initialValue: selected,
      borderRadius: BorderRadius.circular(12),
      isExpanded: true,
      items: [
        DropdownMenuItem<Locale?>(
          value: null,
          child: Text(
            l10n.settingsLanguageSystem(language: _endonym(systemLocale)),
          ),
        ),
        for (final locale in sortByEndonym(supported, _endonym))
          DropdownMenuItem<Locale?>(
            value: locale,
            child: Text(_endonym(locale)),
          ),
      ],
      onChanged: (locale) =>
          ref.read(localeSettingProvider.notifier).select(locale),
    );
  }

  /// The language's own name, from its own translation file.
  static String _endonym(Locale locale) =>
      lookupAppLocalizations(locale).languageName;
}

/// [locales] in the picker's order: English first (the fallback every other
/// language is measured against), then the rest by their own names
/// ([endonymOf]), ignoring case and folding Latin diacritics, so Čeština sits
/// with the Cs, not after Slovenčina. Names in other scripts (Русский,
/// ქართული) follow the Latin ones, as their code points do.
List<Locale> sortByEndonym(
  Iterable<Locale> locales,
  String Function(Locale locale) endonymOf,
) {
  final rest = [
    for (final locale in locales)
      if (locale.languageCode != 'en') (locale, _sortKey(endonymOf(locale))),
  ]..sort((a, b) => a.$2.compareTo(b.$2));
  return [
    ...locales.where((locale) => locale.languageCode == 'en'),
    for (final (locale, _) in rest) locale,
  ];
}

/// [name] lower-cased with Latin diacritics folded (`Čeština` → `cestina`);
/// the original follows a tab, so names that fold alike keep a fixed order.
String _sortKey(String name) {
  final folded = StringBuffer();
  for (final rune in name.toLowerCase().runes) {
    final char = String.fromCharCode(rune);
    folded.write(_latinFolds[char] ?? char);
  }
  return '$folded\t$name';
}

/// Lower-case Latin letters with diacritics → their base letters.
final Map<String, String> _latinFolds = {
  for (final MapEntry(key: base, value: accented) in const {
    'a': 'àáâãäåāăą',
    'c': 'çćĉċč',
    'd': 'ďđ',
    'e': 'èéêëēĕėęě',
    'g': 'ĝğġģ',
    'h': 'ĥħ',
    'i': 'ìíîïĩīĭįı',
    'j': 'ĵ',
    'k': 'ķ',
    'l': 'ĺļľŀł',
    'n': 'ñńņňŉ',
    'o': 'òóôõöøōŏő',
    'r': 'ŕŗř',
    's': 'śŝşšș',
    't': 'ţťŧț',
    'u': 'ùúûüũūŭůűų',
    'w': 'ŵ',
    'y': 'ýÿŷ',
    'z': 'źżž',
  }.entries)
    for (final char in accented.split('')) char: base,
  'ß': 'ss',
  'æ': 'ae',
  'œ': 'oe',
};
