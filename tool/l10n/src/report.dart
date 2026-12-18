// The whole check: reads the ARB files, the translation state, the
// allowlist and the unmigrated list from a repository, and reports what is
// a bug (exit 1) and what is the l10n-sync skill's work queue (exit 0).
//
// Plain Dart: no Flutter import, so the check script runs under `dart run`.
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'arb.dart';
import 'hardcoded.dart';

/// The ARB folder, relative to the repository root.
const arbFolder = 'lib/l10n';

/// Locale → key → [englishHash] of the English text the translation was
/// made from, relative to the repository root.
const translationStatePath = 'lib/l10n/translation_state.json';

/// The files the extraction still has to migrate, relative to the repository
/// root. A hard-coded hit in one of them is reported but is not a bug.
const unmigratedPath = 'tool/l10n/unmigrated.txt';

/// Everything one run of the check found.
class CheckReport {
  CheckReport({
    required this.template,
    required this.locales,
    required this.hardcoded,
    required this.unmigrated,
  });

  /// Problems in `app_en.arb` itself.
  final TemplateReport template;

  /// One report per translation, by locale name, sorted.
  final Map<String, LocaleReport> locales;

  /// Every hard-coded hit, sorted by file and line.
  final List<HardcodedHit> hardcoded;

  /// The files listed in `unmigrated.txt`.
  final Set<String> unmigrated;

  List<String> get noDescription => template.noDescription;
  List<PluralGap> get templatePluralGaps => template.pluralGaps;

  /// Hits in files `unmigrated.txt` lists: known, not bugs.
  List<HardcodedHit> get unmigratedHits => [
    for (final hit in hardcoded)
      if (unmigrated.contains(hit.file)) hit,
  ];

  /// Hits anywhere else: bugs.
  List<HardcodedHit> get hardcodedBugs => [
    for (final hit in hardcoded)
      if (!unmigrated.contains(hit.file)) hit,
  ];

  /// Files `unmigrated.txt` lists that no longer have a hit; the list should
  /// drop them.
  List<String> get unmigratedWithoutHits {
    final withHits = {for (final hit in hardcoded) hit.file};
    return unmigrated.where((file) => !withHits.contains(file)).toList()
      ..sort();
  }

  /// One line per bug.
  List<String> get bugs => [
    for (final key in template.noDescription)
      '$templateLocale: $key has no @$key description',
    for (final key in template.malformed)
      '$templateLocale: $key is not a message ICU can read',
    for (final gap in template.pluralGaps)
      '$templateLocale: a plural in ${gap.key} lacks '
          '${gap.missing.join(', ')}',
    for (final MapEntry(key: locale, value: report) in locales.entries) ...[
      if (report.noLanguageName)
        '$locale: $languageNameKey is missing or still the English name',
      for (final key in report.orphaned)
        '$locale: $key is not in app_$templateLocale.arb (orphaned)',
      for (final key in report.placeholderMismatch)
        '$locale: $key has other placeholders than the English text, '
            'or ICU cannot read it',
      for (final gap in report.pluralGaps)
        '$locale: a plural in ${gap.key} lacks ${gap.missing.join(', ')}',
    ],
    for (final hit in hardcodedBugs)
      '${hit.file}:${hit.line}: hard-coded text \'${hit.literal}\'',
  ];

  bool get hasBugs => bugs.isNotEmpty;

  /// What the CLI exits with: 1 when there is a bug, else 0.
  int get exitCode => hasBugs ? 1 : 0;

  Map<String, Object> toJson() => {
    'template': template.toJson(),
    'locales': {
      for (final MapEntry(key: locale, value: report) in locales.entries)
        locale: report.toJson(),
    },
    'hardcoded': [
      for (final hit in hardcoded)
        {...hit.toJson(), 'unmigrated': unmigrated.contains(hit.file)},
    ],
    'unmigratedWithoutHits': unmigratedWithoutHits,
    'bugs': bugs.length,
  };

  /// The report for a person: every bug, then counts.
  String describe() {
    final out = StringBuffer();
    final bugLines = bugs;
    if (bugLines.isNotEmpty) {
      out.writeln('Bugs (${bugLines.length}):');
      for (final line in bugLines) {
        out.writeln('  $line');
      }
      if (hardcodedBugs.isNotEmpty) {
        out.writeln(
          '  Move UI text into $arbFolder/app_$templateLocale.arb; '
          'list machine text in $allowlistPath.',
        );
      }
      out.writeln();
    }

    out.writeln('Translations of ${_count(template.keyCount, 'English key')}:');
    if (locales.isEmpty) {
      out.writeln('  none yet besides $templateLocale');
    }
    for (final MapEntry(key: locale, value: report) in locales.entries) {
      final bugCount =
          report.orphaned.length +
          report.placeholderMismatch.length +
          report.pluralGaps.length +
          (report.noLanguageName ? 1 : 0);
      out.writeln(
        '  $locale: ${report.missing.length} missing, '
        '${report.stale.length} stale'
        '${bugCount > 0 ? ', ${_count(bugCount, 'bug')}' : ''}',
      );
    }

    final unmigratedFiles = {for (final hit in unmigratedHits) hit.file};
    out.writeln(
      'Hard-coded strings: '
      '${unmigratedHits.length} in ${unmigratedFiles.length} unmigrated '
      'files ($unmigratedPath), '
      '${_count(hardcodedBugs.length, 'bug')} elsewhere',
    );
    final drop = unmigratedWithoutHits;
    if (drop.isNotEmpty) {
      out.writeln(
        '  No hits left; drop from $unmigratedPath: '
        '${drop.join(', ')}',
      );
    }

    out.write(
      bugLines.isEmpty
          ? 'OK: no bugs.'
          : 'FAILED: ${_count(bugLines.length, 'bug')}.',
    );
    return out.toString();
  }
}

String _count(int n, String noun) => '$n $noun${n == 1 ? '' : 's'}';

/// The check over already-read inputs. [state] is `translation_state.json`.
CheckReport buildReport({
  required Arb template,
  required List<Arb> translations,
  required Map<String, Map<String, String>> state,
  required List<HardcodedHit> hardcoded,
  required Set<String> unmigrated,
}) {
  final sorted = [...translations]
    ..sort((a, b) => a.locale.compareTo(b.locale));
  return CheckReport(
    template: checkTemplate(template),
    locales: {
      for (final translation in sorted)
        translation.locale: checkLocale(
          template: template,
          translation: translation,
          recorded: state[translation.locale] ?? const {},
        ),
    },
    hardcoded: hardcoded,
    unmigrated: unmigrated,
  );
}

/// Runs every check on the repository at [repoRoot].
CheckReport runChecks(Directory repoRoot) {
  final arbs = readArbs(repoRoot);
  final template = arbs.remove(templateLocale);
  if (template == null) {
    throw FileSystemException(
      'No English template',
      p.join(repoRoot.path, arbFolder, 'app_$templateLocale.arb'),
    );
  }
  final unmigratedFile = File(p.join(repoRoot.path, unmigratedPath));
  return buildReport(
    template: template,
    translations: arbs.values.toList(),
    state: readTranslationState(repoRoot),
    hardcoded: scanHardcoded(repoRoot),
    unmigrated: unmigratedFile.existsSync()
        ? parsePathList(unmigratedFile.readAsStringSync())
        : const {},
  );
}

/// Every `app_<locale>.arb` under [arbFolder], by locale.
Map<String, Arb> readArbs(Directory repoRoot) {
  final dir = Directory(p.join(repoRoot.path, arbFolder));
  final arbs = <String, Arb>{};
  if (!dir.existsSync()) return arbs;
  for (final entity in dir.listSync()) {
    if (entity is! File) continue;
    final locale = localeOfArbFile(p.basename(entity.path));
    if (locale == null) continue;
    arbs[locale] = Arb.parse(locale, entity.readAsStringSync());
  }
  return arbs;
}

/// `translation_state.json`, or nothing when the file does not exist yet.
Map<String, Map<String, String>> readTranslationState(Directory repoRoot) {
  final file = File(p.join(repoRoot.path, translationStatePath));
  if (!file.existsSync()) return {};
  final json = jsonDecode(file.readAsStringSync());
  if (json is! Map<String, Object?>) {
    throw const FormatException('$translationStatePath is not a JSON object');
  }
  return {
    for (final MapEntry(key: locale, value: keys) in json.entries)
      locale: {
        for (final MapEntry(:key, :value) in (keys as Map).entries)
          key as String: value as String,
      },
  };
}

/// Records, for every key `app_<locale>.arb` has, the hash of the current
/// English text in `translation_state.json`, replacing what was recorded for
/// [locale] before. Returns how many keys were recorded.
int recordLocale(Directory repoRoot, String locale) {
  if (locale == templateLocale) {
    throw ArgumentError.value(locale, 'locale', 'is the template');
  }
  final arbs = readArbs(repoRoot);
  final template = arbs[templateLocale];
  final translation = arbs[locale];
  if (template == null || translation == null) {
    throw FileSystemException(
      'No ARB file',
      p.join(
        repoRoot.path,
        arbFolder,
        'app_${template == null ? templateLocale : locale}.arb',
      ),
    );
  }

  final recorded = {
    for (final key in translation.messages.keys.toList()..sort())
      if (template.messages.containsKey(key))
        key: englishHash(template.messages[key]!),
  };
  final state = readTranslationState(repoRoot)..[locale] = recorded;
  final sorted = {
    for (final locale in state.keys.toList()..sort())
      locale: {
        for (final key in state[locale]!.keys.toList()..sort())
          key: state[locale]![key],
      },
  };
  File(p.join(repoRoot.path, translationStatePath)).writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(sorted)}\n',
  );
  return recorded.length;
}
