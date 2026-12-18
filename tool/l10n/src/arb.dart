// ARB files and the checks that compare one translation with the English
// template: missing, stale and orphaned keys, placeholders, plural forms and
// the language's own name.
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
    this.placeholderMismatch = const [],
    this.pluralGaps = const [],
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

  /// Keys whose placeholders differ from the English ones, or that ICU
  /// cannot read (bug).
  final List<String> placeholderMismatch;

  /// Plurals lacking categories the language needs (bug).
  final List<PluralGap> pluralGaps;

  /// The language's own name is missing or still the English one (bug).
  final bool noLanguageName;

  bool get hasBugs =>
      orphaned.isNotEmpty ||
      placeholderMismatch.isNotEmpty ||
      pluralGaps.isNotEmpty ||
      noLanguageName;

  Map<String, Object> toJson() => {
    'missing': missing,
    'stale': stale,
    'orphaned': orphaned,
    'placeholderMismatch': placeholderMismatch,
    'pluralGaps': [for (final gap in pluralGaps) gap.toJson()],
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

  final mismatch = <String>[];
  final gaps = <PluralGap>[];
  for (final key in translated.keys.toList()..sort()) {
    final englishText = english[key];
    if (englishText == null) continue;
    final Set<String> englishPlaceholders;
    final Set<String> englishPlurals;
    try {
      englishPlaceholders = placeholdersOf(englishText);
      englishPlurals = pluralCategoriesOf(englishText).keys.toSet();
    } on FormatException {
      continue; // The template's own problem, reported once for it.
    }
    try {
      final placeholders = placeholdersOf(translated[key]!);
      if (!_sameSet(placeholders, englishPlaceholders)) mismatch.add(key);
      final gap = pluralGapOf(
        key,
        translated[key]!,
        locale,
        englishPluralSelectors: englishPlurals,
      );
      if (gap != null) gaps.add(gap);
    } on FormatException {
      mismatch.add(key);
    }
  }

  final name = translated[languageNameKey];
  final noLanguageName =
      locale != templateLocale &&
      (name == null || name.trim().isEmpty || name == english[languageNameKey]);

  return LocaleReport(
    locale: locale,
    missing: missing,
    stale: stale,
    orphaned: orphaned,
    placeholderMismatch: mismatch,
    pluralGaps: gaps,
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
  });

  /// How many messages the template has.
  final int keyCount;

  /// Keys without an `@key` description (bug).
  final List<String> noDescription;

  /// Keys ICU cannot read (bug).
  final List<String> malformed;

  /// English plurals without `one` or `other` (bug).
  final List<PluralGap> pluralGaps;

  bool get hasBugs =>
      noDescription.isNotEmpty || malformed.isNotEmpty || pluralGaps.isNotEmpty;

  Map<String, Object> toJson() => {
    'noDescription': noDescription,
    'malformed': malformed,
    'pluralGaps': [for (final gap in pluralGaps) gap.toJson()],
  };
}

/// Checks the English template on its own.
TemplateReport checkTemplate(Arb template) {
  final noDescription = <String>[];
  final malformed = <String>[];
  final gaps = <PluralGap>[];
  for (final key in template.messages.keys.toList()..sort()) {
    if (template.descriptions[key]?.trim().isNotEmpty != true) {
      noDescription.add(key);
    }
    try {
      final gap = pluralGapOf(key, template.messages[key]!, template.locale);
      if (gap != null) gaps.add(gap);
    } on FormatException {
      malformed.add(key);
    }
  }
  return TemplateReport(
    keyCount: template.messages.length,
    noDescription: noDescription,
    malformed: malformed,
    pluralGaps: gaps,
  );
}

bool _sameSet(Set<String> a, Set<String> b) =>
    a.length == b.length && a.containsAll(b);
