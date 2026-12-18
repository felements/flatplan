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
    this.l10nImports = const [],
  });

  /// Problems in `app_en.arb` itself.
  final TemplateReport template;

  /// One report per translation, by locale name, sorted.
  final Map<String, LocaleReport> locales;

  /// Every hard-coded hit, sorted by file and line.
  final List<HardcodedHit> hardcoded;

  /// The files listed in `unmigrated.txt`.
  final Set<String> unmigrated;

  /// Imports of the translations in storage, sync or logic code, sorted by
  /// file and line (bugs).
  final List<L10nImport> l10nImports;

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

  /// Files `unmigrated.txt` lists that no longer have a hit (bugs): a file
  /// leaves the list once its text is extracted, or once it is gone.
  List<String> get unmigratedWithoutHits {
    final withHits = {for (final hit in hardcoded) hit.file};
    return unmigrated.where((file) => !withHits.contains(file)).toList()
      ..sort();
  }

  /// One line per bug.
  List<String> get bugs => [
    ...template.bugLines,
    for (final report in locales.values) ...report.bugLines,
    for (final hit in hardcodedBugs)
      '${hit.file}:${hit.line}: hard-coded text \'${hit.literal}\'',
    for (final file in unmigratedWithoutHits)
      '$unmigratedPath lists $file, which has no hard-coded text left: '
          'drop the line',
    for (final import in l10nImports)
      '${import.file}:${import.line}: imports ${import.uri}; storage, sync '
          'and logic report typed values and leave the text to the views',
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
    'l10nImports': [for (final import in l10nImports) import.toJson()],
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
      final bugCount = report.bugLines.length;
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
  List<L10nImport> l10nImports = const [],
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
    l10nImports: l10nImports,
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
    l10nImports: scanL10nImports(repoRoot),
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
