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
        for (final locale in _byEndonym(supported))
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

  /// English first (it is the fallback every other language is measured
  /// against), the rest alphabetically by their own names.
  static List<Locale> _byEndonym(List<Locale> supported) {
    final rest =
        supported.where((locale) => locale.languageCode != 'en').toList()
          ..sort((a, b) => _endonym(a).compareTo(_endonym(b)));
    return [
      ...supported.where((locale) => locale.languageCode == 'en'),
      ...rest,
    ];
  }
}
