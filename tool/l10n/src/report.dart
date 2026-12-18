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
import 'input.dart';

export 'input.dart' show CheckInputException;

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

    out.writeln(
      'Translations of ${countOf(template.keyCount, 'English key')}:',
    );
    if (locales.isEmpty) {
      out.writeln('  none yet besides $templateLocale');
    }
    for (final MapEntry(key: locale, value: report) in locales.entries) {
      final bugCount = report.bugLines.length;
      out.writeln(
        '  $locale: ${report.missing.length} missing, '
        '${report.stale.length} stale'
        '${bugCount > 0 ? ', ${countOf(bugCount, 'bug')}' : ''}',
      );
    }

    final unmigratedFiles = {for (final hit in unmigratedHits) hit.file};
    out.writeln(
      'Hard-coded strings: '
      '${unmigratedHits.length} in ${unmigratedFiles.length} unmigrated '
      'files ($unmigratedPath), '
      '${countOf(hardcodedBugs.length, 'bug')} elsewhere',
    );

    out.write(
      bugLines.isEmpty
          ? 'OK: no bugs.'
          : 'FAILED: ${countOf(bugLines.length, 'bug')}.',
    );
    return out.toString();
  }
}

/// [n] and [noun], plural unless [n] is 1: `1 key`, `3 keys`.
String countOf(int n, String noun) => '$n $noun${n == 1 ? '' : 's'}';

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
///
/// Throws [CheckInputException] when a file it reads is broken.
CheckReport runChecks(Directory repoRoot) {
  final arbs = readArbs(repoRoot);
  final template = arbs.remove(templateLocale);
  if (template == null) {
    throw const CheckInputException(
      '$arbFolder/app_$templateLocale.arb',
      'missing',
    );
  }
  return buildReport(
    template: template,
    translations: arbs.values.toList(),
    state: readTranslationState(repoRoot),
    hardcoded: scanHardcoded(repoRoot),
    unmigrated: readCheckInput(
      File(p.join(repoRoot.path, unmigratedPath)),
      unmigratedPath,
      parsePathList,
      orElse: const <String>{},
    ),
    l10nImports: scanL10nImports(repoRoot),
  );
}

/// Every `app_<locale>.arb` under [arbFolder], by locale.
///
/// Throws [CheckInputException] when one is not an ARB file the check can
/// read.
Map<String, Arb> readArbs(Directory repoRoot) {
  final dir = Directory(p.join(repoRoot.path, arbFolder));
  final arbs = <String, Arb>{};
  if (!dir.existsSync()) return arbs;
  for (final entity in dir.listSync()) {
    if (entity is! File) continue;
    final name = p.basename(entity.path);
    final locale = localeOfArbFile(name);
    if (locale == null) continue;
    arbs[locale] = readCheckInput(
      entity,
      '$arbFolder/$name',
      (text) => Arb.parse(locale, text),
      orElse: Arb(locale, const {}, const {}),
    );
  }
  return arbs;
}

/// `translation_state.json`, or nothing when the file does not exist yet.
///
/// Throws [CheckInputException] when it is not locale → key → hash.
Map<String, Map<String, String>> readTranslationState(Directory repoRoot) =>
    readCheckInput(
      File(p.join(repoRoot.path, translationStatePath)),
      translationStatePath,
      _parseTranslationState,
      orElse: const {},
    );

Map<String, Map<String, String>> _parseTranslationState(String text) {
  final json = jsonDecode(text);
  if (json is! Map<String, Object?>) {
    throw const FormatException('not a JSON object');
  }
  final state = <String, Map<String, String>>{};
  for (final MapEntry(key: locale, value: keys) in json.entries) {
    if (keys is! Map<String, Object?> ||
        keys.values.any((hash) => hash is! String)) {
      throw FormatException('"$locale" is not an object of key → hash');
    }
    state[locale] = keys.cast<String, String>();
  }
  return state;
}

/// What `--record` did, or why it refused to.
class RecordResult {
  const RecordResult({
    this.recorded = const [],
    this.bugs = const [],
    this.changed = const [],
  });

  /// The keys recorded as translated from today's English, sorted.
  final List<String> recorded;

  /// The locale's bugs, one line each; with any, nothing is recorded.
  final List<String> bugs;

  /// Keys whose English changed since they were recorded and that were not
  /// named; with any, nothing is recorded.
  final List<String> changed;

  bool get refused => bugs.isNotEmpty || changed.isNotEmpty;
}

/// Records in `translation_state.json` that keys of `app_<locale>.arb` are
/// translated from the current English text, so the check stops reporting
/// them as stale.
///
/// With [keys], records only those. With [all], records every key. With
/// neither, records the keys never recorded (the ones translated since the
/// last record) and keeps the entries whose English is unchanged, but
/// refuses while a key whose English changed since it was recorded is left
/// unnamed: only a person who re-translated it may say so. A locale with bugs
/// is never recorded. Entries for keys the translation or the template no
/// longer has are dropped.
///
/// Throws [ArgumentError] for the template locale, a locale without an ARB
/// file, a named key the translation lacks, or [keys] together with [all];
/// [CheckInputException] when a file it reads is broken; a
/// [FileSystemException] when `translation_state.json` cannot be written.
RecordResult recordLocale(
  Directory repoRoot,
  String locale, {
  List<String> keys = const [],
  bool all = false,
}) {
  if (locale == templateLocale) {
    throw ArgumentError('$templateLocale is the template');
  }
  if (all && keys.isNotEmpty) {
    throw ArgumentError('--all records every key; name no keys with it');
  }
  final arbs = readArbs(repoRoot);
  final template = arbs[templateLocale];
  final translation = arbs[locale];
  if (template == null || translation == null) {
    throw ArgumentError(
      'there is no $arbFolder/app_${template == null ? templateLocale : locale}'
      '.arb',
    );
  }
  final current = {
    for (final key in translation.messages.keys.toList()..sort())
      if (template.messages.containsKey(key))
        key: englishHash(template.messages[key]!),
  };
  final unknown = [
    for (final key in keys)
      if (!current.containsKey(key)) key,
  ];
  if (unknown.isNotEmpty) {
    throw ArgumentError(
      'app_$locale.arb has no translation of ${unknown.join(', ')}',
    );
  }

  // A copy: the state read may be the empty constant of a repository that
  // has no translation_state.json yet, which this call then creates.
  final state = {
    for (final MapEntry(key: name, value: keys) in readTranslationState(
      repoRoot,
    ).entries)
      name: {...keys},
  };
  final previous = state[locale] ?? const <String, String>{};
  final bugs = checkLocale(
    template: template,
    translation: translation,
    recorded: previous,
  ).bugLines;
  final changed = [
    if (!all && keys.isEmpty)
      for (final key in current.keys)
        if (previous.containsKey(key) && previous[key] != current[key]) key,
  ];
  if (bugs.isNotEmpty || changed.isNotEmpty) {
    return RecordResult(bugs: bugs, changed: changed);
  }

  final named = keys.toSet();
  final recorded = [
    for (final key in current.keys)
      if (all ||
          named.contains(key) ||
          (named.isEmpty && !previous.containsKey(key)))
        key,
  ];
  // A recorded key gets today's hash; every other key keeps what it had.
  state[locale] = {
    for (final key in current.keys)
      key: ?(recorded.contains(key) ? current[key] : previous[key]),
  };
  final sorted = {
    for (final name in state.keys.toList()..sort())
      name: {
        for (final key in state[name]!.keys.toList()..sort())
          key: state[name]![key],
      },
  };
  File(p.join(repoRoot.path, translationStatePath)).writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(sorted)}\n',
  );
  return RecordResult(recorded: recorded);
}
