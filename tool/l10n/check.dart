// Checks the translations and the app code for untranslatable text.
//
// Run from the repository root:
//   dart run tool/l10n/check.dart                    report; exit 1 on a bug
//   dart run tool/l10n/check.dart --json             the same report as JSON
//   dart run tool/l10n/check.dart --record <loc> [<key>… | --all]
//                                                    mark keys of <loc> as
//                                                    translated from today's
//                                                    English (see the usage)
//
// Bugs (exit 1): a placeholder or select-case mismatch, a plural gap, a
// misused plural (=1 next to one; a one without the count where one also
// covers 21 or 0), an empty translation, an orphaned key, a missing or
// untranslated languageName, an English key without a description, a
// hard-coded UI text in a file tool/l10n/unmigrated.txt does not list, a file
// that list still names without a hit, an import of lib/l10n in storage, sync
// or logic code.
// Missing and stale translations are the l10n-sync skill's work queue (exit 0).
// See docs/superpowers/specs/2026-12-18-internationalization-design.md.
import 'dart:convert';
import 'dart:io';
import 'dart:io' as io;

import 'package:path/path.dart' as p;

import 'src/report.dart';

const _usage = '''
Usage: dart run tool/l10n/check.dart [--json | --record <locale> [<key>… | --all]]

  (no option)        print the report; exit 1 when it finds a bug
  --json             print the report as JSON; same exit code
  --record <locale> <key>…
                     record in lib/l10n/translation_state.json that these keys
                     of app_<locale>.arb are translated from today's English
  --record <locale>  record the keys never recorded yet (the ones translated
                     since the last record); refuses (exit 1) while a key whose
                     English changed since it was recorded is not named
  --record <locale> --all
                     record every key of app_<locale>.arb
  --record never records a locale with bugs (exit 1).
  Exit 2: a usage error, an input file the check cannot read, or not the
  repository root.''';

void main(List<String> args) {
  exitCode = run(args, Directory.current);
}

/// The CLI over [repoRoot]; returns the exit code. Writes to [out] and [err]
/// (stdout and stderr by default).
int run(
  List<String> args,
  Directory repoRoot, {
  StringSink? out,
  StringSink? err,
}) {
  final stdout = out ?? io.stdout;
  final stderr = err ?? io.stderr;
  if (args.contains('--help') || args.contains('-h')) {
    stdout.writeln(_usage);
    return 0;
  }
  if (!File('${repoRoot.path}/$arbFolder/app_en.arb').existsSync()) {
    stderr.writeln(
      'No $arbFolder/app_en.arb here; run from the repository '
      'root.',
    );
    return 2;
  }

  try {
    if (args.isNotEmpty && args.first == '--record') {
      return _record(args.skip(1).toList(), repoRoot, stdout, stderr);
    }

    final json = args.length == 1 && args.first == '--json';
    if (args.isNotEmpty && !json) {
      stderr.writeln(_usage);
      return 2;
    }

    final report = runChecks(repoRoot);
    if (json) {
      stdout.writeln(
        const JsonEncoder.withIndent('  ').convert(report.toJson()),
      );
    } else {
      stdout.writeln(report.describe());
    }
    return report.exitCode;
  } on CheckInputException catch (error) {
    stderr.writeln('Cannot read ${error.path}: ${error.problem}');
    return 2;
  }
}

/// `--record <locale> [<key>… | --all]`, [args] after `--record`.
int _record(
  List<String> args,
  Directory repoRoot,
  StringSink stdout,
  StringSink stderr,
) {
  final all = args.contains('--all');
  final rest = [
    for (final arg in args)
      if (arg != '--all') arg,
  ];
  if (rest.isEmpty || rest.any((arg) => arg.startsWith('-'))) {
    stderr.writeln(_usage);
    return 2;
  }
  final [locale, ...keys] = rest;

  final RecordResult result;
  try {
    result = recordLocale(repoRoot, locale, keys: keys, all: all);
  } on ArgumentError catch (error) {
    stderr.writeln('Cannot record $locale: ${error.message}.');
    return 2;
  } on FileSystemException catch (error) {
    final path = error.path;
    stderr.writeln(
      'Cannot record $locale: '
      '${path == null ? translationStatePath : p.relative(path, from: repoRoot.path)}'
      ': ${error.osError?.message ?? error.message}.',
    );
    return 2;
  }

  if (!result.refused) {
    stdout.writeln(
      'Recorded ${countOf(result.recorded.length, 'key')} of $locale in '
      '$translationStatePath.',
    );
    return 0;
  }
  if (result.bugs.isNotEmpty) {
    stderr.writeln('Not recorded: $locale has bugs; fix them first.');
    for (final line in result.bugs) {
      stderr.writeln('  $line');
    }
  }
  if (result.changed.isNotEmpty) {
    final changed = result.changed.join(' ');
    stderr.writeln(
      'Not recorded: the English of ${result.changed.join(', ')} changed '
      'since ${result.changed.length == 1 ? 'it was' : 'they were'} '
      'recorded. Re-translate ${result.changed.length == 1 ? 'it' : 'them'}, '
      'then name ${result.changed.length == 1 ? 'it' : 'them'}:\n'
      '  dart run tool/l10n/check.dart --record $locale $changed',
    );
  }
  return 1;
}
