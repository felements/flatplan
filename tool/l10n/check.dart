// Checks the translations and the app code for untranslatable text.
//
// Run from the repository root:
//   dart run tool/l10n/check.dart                 report; exit 1 on a bug
//   dart run tool/l10n/check.dart --json          the same report as JSON
//   dart run tool/l10n/check.dart --record <loc>  mark <loc>'s keys as
//                                                 translated from today's English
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

import 'src/report.dart';

const _usage = '''
Usage: dart run tool/l10n/check.dart [--json | --record <locale>]

  (no option)        print the report; exit 1 when it finds a bug
  --json             print the report as JSON; same exit code
  --record <locale>  record that every key of app_<locale>.arb is translated
                     from the current English text (translation_state.json)''';

void main(List<String> args) {
  exitCode = run(args, Directory.current);
}

/// The CLI over [repoRoot]; returns the exit code (2 for a usage error).
int run(List<String> args, Directory repoRoot) {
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

  if (args.isNotEmpty && args.first == '--record') {
    if (args.length != 2) {
      stderr.writeln(_usage);
      return 2;
    }
    final locale = args[1];
    try {
      final count = recordLocale(repoRoot, locale);
      stdout.writeln(
        'Recorded $count keys of $locale in '
        '$translationStatePath.',
      );
      return 0;
    } on ArgumentError catch (error) {
      stderr.writeln('Cannot record $locale: ${error.message}.');
      return 2;
    } on FileSystemException catch (error) {
      stderr.writeln(
        'Cannot record $locale: ${error.message} '
        '(${error.path}).',
      );
      return 2;
    }
  }

  final json = args.length == 1 && args.first == '--json';
  if (args.isNotEmpty && !json) {
    stderr.writeln(_usage);
    return 2;
  }

  final report = runChecks(repoRoot);
  if (json) {
    stdout.writeln(const JsonEncoder.withIndent('  ').convert(report.toJson()));
  } else {
    stdout.writeln(report.describe());
  }
  return report.exitCode;
}
