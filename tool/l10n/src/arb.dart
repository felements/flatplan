// ARB files and the checks that compare one translation with the English
// template: missing, stale, orphaned and empty keys, placeholders and select
// cases, plural forms and their misuse, and the language's own name.
//
// Plain Dart: no Flutter import, so the check script runs under `dart run`.
import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'icu.dart';

/// The key every ARB carries its language's own name under; the Language
/// picker shows it.
const languageNameKey = 'languageName';

/// The template locale.
const templateLocale = 'en';

/// The plural categories a translation must give every plural, by language:
/// the ones whole numbers reach. Czech and Slovak `many` is for fractions
/// only, so it is allowed there but not required.
const Map<String, Set<String>> requiredPluralCategories = {
  'ru': {'one', 'few', 'many', 'other'},
  'uk': {'one', 'few', 'many', 'other'},
  'pl': {'one', 'few', 'many', 'other'},
  'cs': {'one', 'few', 'other'},
  'sk': {'one', 'few', 'other'},
};

/// What every language not in [requiredPluralCategories] needs.
const Set<String> defaultPluralCategories = {'one', 'other'};

/// Languages whose `one` category covers more than the number 1, with the
/// other numbers it covers (intl's plural rules): there a `one` branch must
/// show the count, or "1 файл" reads for 21 files and "1 arquivo" for none.
const Map<String, String> oneCoversMoreThanOne = {
  'ru': '21, 31, 101',
  'uk': '21, 31, 101',
  'be': '21, 31, 101',
  'bs': '21, 31, 101',
  'hr': '21, 31, 101',
  'sr': '21, 31, 101',
  'lt': '21, 31, 101',
  'lv': '21, 31, 101',
  'pt': '0',
  'fr': '0',
};

/// The plural categories [locale] (`cs`, `pt_BR`) must give every plural.
Set<String> requiredPluralCategoriesFor(String locale) =>
    requiredPluralCategories[languageOf(locale)] ?? defaultPluralCategories;

/// The language part of a locale name: `pt_BR` → `pt`.
String languageOf(String locale) => locale.split(RegExp('[_-]')).first;

/// The locale an ARB file name stands for (`app_pt_BR.arb` → `pt_BR`), or
/// null when the name is not an app ARB.
String? localeOfArbFile(String fileName) => RegExp(
  r'^app_([A-Za-z]{2,3}(?:_[A-Za-z0-9]+)*)\.arb$',
).firstMatch(fileName)?.group(1);

/// The fingerprint `translation_state.json` keeps of the English text a
/// translation was made from: the first 12 hex characters of its SHA-256.
String englishHash(String englishText) =>
    sha256.convert(utf8.encode(englishText)).toString().substring(0, 12);

/// One ARB file: its messages and the descriptions of its `@key` entries.
/// `@@` keys (`@@locale`, `@@last_modified`) are metadata, not messages.
class Arb {
  Arb(this.locale, this.messages, this.descriptions);

  /// Reads the decoded JSON of an ARB file.
  factory Arb.fromMap(String locale, Map<String, Object?> json) {
    final messages = <String, String>{};
    final descriptions = <String, String>{};
    for (final MapEntry(:key, :value) in json.entries) {
      if (key.startsWith('@@')) continue;
      if (key.startsWith('@')) {
        if (value is Map && value['description'] is String) {
          descriptions[key.substring(1)] = value['description'] as String;
        }
        continue;
      }
      if (value is! String) {
        throw FormatException('"$key" in app_$locale.arb is not a string');
      }
      messages[key] = value;
    }
    return Arb(locale, messages, descriptions);
  }

  /// Reads the text of an ARB file.
  factory Arb.parse(String locale, String source) {
    final json = jsonDecode(source);
    if (json is! Map<String, Object?>) {
      throw FormatException('app_$locale.arb is not a JSON object');
    }
    return Arb.fromMap(locale, json);
  }

  final String locale;

  /// Message key → ICU message.
  final Map<String, String> messages;

  /// Message key → the description its `@key` entry gives.
  final Map<String, String> descriptions;
}

/// A plural that lacks categories its language needs.
class PluralGap {
  const PluralGap(this.key, this.missing);

  final String key;

  /// The missing categories, in CLDR order (`one`, `few`, `many`, `other`).
  final List<String> missing;

  Map<String, Object> toJson() => {'key': key, 'missing': missing};

  @override
  bool operator ==(Object other) =>
      other is PluralGap &&
      other.key == key &&
      other.missing.length == missing.length &&
      Iterable.generate(
        missing.length,
      ).every((i) => other.missing[i] == missing[i]);

  @override
  int get hashCode => Object.hash(key, Object.hashAll(missing));

  @override
  String toString() => 'PluralGap($key, $missing)';
}

const _categoryOrder = ['zero', 'one', 'two', 'few', 'many', 'other'];

List<String> _inCldrOrder(Iterable<String> categories) {
  int rank(String category) {
    final index = _categoryOrder.indexOf(category);
    return index < 0 ? _categoryOrder.length : index;
  }

  return categories.toList()..sort((a, b) {
    final byRank = rank(a).compareTo(rank(b));
    return byRank != 0 ? byRank : a.compareTo(b);
  });
}

/// A plural written in a way gen-l10n or the language's rules get wrong.
class PluralError {
  const PluralError(this.key, this.problem);

  final String key;

  /// What is wrong, for a person.
  final String problem;

  Map<String, Object> toJson() => {'key': key, 'problem': problem};

  @override
  bool operator ==(Object other) =>
      other is PluralError && other.key == key && other.problem == problem;

  @override
  int get hashCode => Object.hash(key, problem);

  @override
  String toString() => 'PluralError($key, $problem)';
}

/// The misused plurals in [message] for [locale]: `=1` next to `one` (gen-l10n
/// keeps only one of them), and, where `one` covers more than 1
/// ([oneCoversMoreThanOne]), a `one` branch that does not show the count.
/// Throws [FormatException] when ICU cannot read [message].
List<PluralError> pluralErrorsOf(String key, String message, String locale) {
  final errors = <PluralError>[];
  final alsoCovers = oneCoversMoreThanOne[languageOf(locale)];
  for (final plural in pluralsOf(message)) {
    final keys = plural.cases.map((c) => c.$1).toSet();
    if (keys.contains('=1') && keys.contains('one')) {
      errors.add(
        PluralError(
          key,
          '{${plural.name}} has both =1 and one; gen-l10n keeps only one '
          'of them: use one',
        ),
      );
    }
    if (alsoCovers == null) continue;
    // pt and fr send only 0 to one besides 1; an =0 case takes it first. The
    // rule still holds there (GLOSSARY.md style rule 2), so the one case
    // stays right if =0 is dropped, but the reason given is that, not 0.
    final zeroTakenByCase = alsoCovers == '0' && keys.contains('=0');
    for (final (caseKey, body) in plural.cases) {
      if (caseKey == 'one' && !placeholdersIn(body).contains(plural.name)) {
        final name = '{${plural.name}}';
        final language = languageOf(locale);
        errors.add(
          PluralError(
            key,
            zeroTakenByCase
                ? 'the one case of $name does not show $name; =0 takes 0 '
                      'here, but $language sends 0 to one without it, so '
                      'one must show $name (GLOSSARY.md style rule 2)'
                : 'the one case of $name does not show $name, but in '
                      '$language one also covers $alsoCovers',
          ),
        );
      }
    }
  }
  return errors;
}

/// The gap, if any, in the plurals of [message] for [locale]. A selector
/// that is a plural in [englishPluralSelectors] but not in [message] misses
/// every required category: the translation dropped the plural.
PluralGap? pluralGapOf(
  String key,
  String message,
  String locale, {
  Set<String> englishPluralSelectors = const {},
}) {
  final required = requiredPluralCategoriesFor(locale);
  final plurals = pluralsOf(message);
  final missing = <String>{
    for (final plural in plurals)
      ...required.difference(plural.cases.map((c) => c.$1).toSet()),
  };
  final translated = plurals.map((p) => p.name).toSet();
  if (englishPluralSelectors.difference(translated).isNotEmpty) {
    missing.addAll(required);
  }
  return missing.isEmpty ? null : PluralGap(key, _inCldrOrder(missing));
}

/// What the check found in one translation.
class LocaleReport {
  const LocaleReport({
    required this.locale,
    this.missing = const [],
    this.stale = const [],
    this.orphaned = const [],
    this.empty = const [],
    this.placeholderMismatch = const [],
    this.pluralGaps = const [],
    this.pluralErrors = const [],
    this.noLanguageName = false,
  });

  final String locale;

  /// Template keys the translation does not have (work queue).
  final List<String> missing;

  /// Translated keys whose English text changed since, or that were never
  /// recorded (work queue).
  final List<String> stale;

  /// Keys the template no longer has (bug).
  final List<String> orphaned;

  /// Keys whose translation is empty or only blanks (bug): gen-l10n would
  /// show nothing instead of falling back to English.
  final List<String> empty;

  /// Keys whose placeholders or select cases differ from the English ones,
  /// or that ICU cannot read (bug).
  final List<String> placeholderMismatch;

  /// Plurals lacking categories the language needs (bug).
  final List<PluralGap> pluralGaps;

  /// Plurals written in a way gen-l10n or the language's rules get wrong
  /// (bug); see [pluralErrorsOf].
  final List<PluralError> pluralErrors;

  /// The language's own name is missing or still the English one (bug).
  final bool noLanguageName;

  /// One line per bug, each starting with the locale.
  List<String> get bugLines => [
    if (noLanguageName)
      '$locale: $languageNameKey is missing or still the English name',
    for (final key in orphaned)
      '$locale: $key is not in app_$templateLocale.arb (orphaned)',
    for (final key in empty) '$locale: $key is empty',
    for (final key in placeholderMismatch)
      '$locale: $key has other placeholders or select cases than the English '
          'text, or ICU cannot read it',
    for (final gap in pluralGaps)
      '$locale: a plural in ${gap.key} lacks ${gap.missing.join(', ')}',
    for (final error in pluralErrors) '$locale: ${error.key}: ${error.problem}',
  ];

  bool get hasBugs => bugLines.isNotEmpty;

  Map<String, Object> toJson() => {
    'missing': missing,
    'stale': stale,
    'orphaned': orphaned,
    'empty': empty,
    'placeholderMismatch': placeholderMismatch,
    'pluralGaps': [for (final gap in pluralGaps) gap.toJson()],
    'pluralErrors': [for (final error in pluralErrors) error.toJson()],
    'noLanguageName': noLanguageName,
  };
}

/// Compares [translation] with [template]. [recorded] is the translation's
/// entry in `translation_state.json`: key → [englishHash] of the English text
/// it was translated from.
LocaleReport checkLocale({
  required Arb template,
  required Arb translation,
  required Map<String, String> recorded,
}) {
  final english = template.messages;
  final translated = translation.messages;
  final locale = translation.locale;

  final missing = [
    for (final key in english.keys)
      if (!translated.containsKey(key)) key,
  ]..sort();
  final orphaned = [
    for (final key in translated.keys)
      if (!english.containsKey(key)) key,
  ]..sort();
  final stale = [
    for (final key in translated.keys)
      if (english.containsKey(key) &&
          recorded[key] != englishHash(english[key]!))
        key,
  ]..sort();

  final empty = <String>[];
  final mismatch = <String>[];
  final gaps = <PluralGap>[];
  final pluralErrors = <PluralError>[];
  for (final key in translated.keys.toList()..sort()) {
    final englishText = english[key];
    if (englishText == null) continue;
    final text = translated[key]!;
    if (text.trim().isEmpty) {
      // languageName has its own bug, noLanguageName.
      if (key != languageNameKey) empty.add(key);
      continue;
    }
    final Set<String> englishPlaceholders;
    final Map<String, Set<String>> englishSelects;
    final Set<String> englishPlurals;
    try {
      englishPlaceholders = placeholdersOf(englishText);
      englishSelects = selectCasesOf(englishText);
      englishPlurals = pluralCategoriesOf(englishText).keys.toSet();
    } on FormatException {
      continue; // The template's own problem, reported once for it.
    }
    try {
      if (!_sameSet(placeholdersOf(text), englishPlaceholders) ||
          !_sameCases(selectCasesOf(text), englishSelects)) {
        mismatch.add(key);
      }
      final gap = pluralGapOf(
        key,
        text,
        locale,
        englishPluralSelectors: englishPlurals,
      );
      if (gap != null) gaps.add(gap);
      pluralErrors.addAll(pluralErrorsOf(key, text, locale));
    } on FormatException {
      mismatch.add(key);
    }
  }

  final name = translated[languageNameKey]?.trim();
  final noLanguageName =
      locale != templateLocale &&
      (name == null ||
          name.isEmpty ||
          name == english[languageNameKey]?.trim());

  return LocaleReport(
    locale: locale,
    missing: missing,
    stale: stale,
    orphaned: orphaned,
    empty: empty,
    placeholderMismatch: mismatch,
    pluralGaps: gaps,
    pluralErrors: pluralErrors,
    noLanguageName: noLanguageName,
  );
}

/// What the check found in the English template itself.
class TemplateReport {
  const TemplateReport({
    this.keyCount = 0,
    this.noDescription = const [],
    this.malformed = const [],
    this.pluralGaps = const [],
    this.pluralErrors = const [],
  });

  /// How many messages the template has.
  final int keyCount;

  /// Keys without an `@key` description (bug).
  final List<String> noDescription;

  /// Keys ICU cannot read (bug).
  final List<String> malformed;

  /// English plurals without `one` or `other` (bug).
  final List<PluralGap> pluralGaps;

  /// English plurals with `=1` next to `one` (bug).
  final List<PluralError> pluralErrors;

  /// One line per bug, each starting with the template locale.
  List<String> get bugLines => [
    for (final key in noDescription)
      '$templateLocale: $key has no @$key description',
    for (final key in malformed)
      '$templateLocale: $key is not a message ICU can read',
    for (final gap in pluralGaps)
      '$templateLocale: a plural in ${gap.key} lacks '
          '${gap.missing.join(', ')}',
    for (final error in pluralErrors)
      '$templateLocale: ${error.key}: ${error.problem}',
  ];

  bool get hasBugs => bugLines.isNotEmpty;

  Map<String, Object> toJson() => {
    'noDescription': noDescription,
    'malformed': malformed,
    'pluralGaps': [for (final gap in pluralGaps) gap.toJson()],
    'pluralErrors': [for (final error in pluralErrors) error.toJson()],
  };
}

/// Checks the English template on its own.
TemplateReport checkTemplate(Arb template) {
  final noDescription = <String>[];
  final malformed = <String>[];
  final gaps = <PluralGap>[];
  final pluralErrors = <PluralError>[];
  for (final key in template.messages.keys.toList()..sort()) {
    if (template.descriptions[key]?.trim().isNotEmpty != true) {
      noDescription.add(key);
    }
    final message = template.messages[key]!;
    try {
      final gap = pluralGapOf(key, message, template.locale);
      if (gap != null) gaps.add(gap);
      pluralErrors.addAll(pluralErrorsOf(key, message, template.locale));
    } on FormatException {
      malformed.add(key);
    }
  }
  return TemplateReport(
    keyCount: template.messages.length,
    noDescription: noDescription,
    malformed: malformed,
    pluralGaps: gaps,
    pluralErrors: pluralErrors,
  );
}

bool _sameSet(Set<String> a, Set<String> b) =>
    a.length == b.length && a.containsAll(b);

bool _sameCases(Map<String, Set<String>> a, Map<String, Set<String>> b) =>
    _sameSet(a.keys.toSet(), b.keys.toSet()) &&
    a.keys.every((selector) => _sameSet(a[selector]!, b[selector]!));
