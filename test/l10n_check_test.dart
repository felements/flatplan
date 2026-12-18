import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../tool/l10n/src/arb.dart';
import '../tool/l10n/src/hardcoded.dart';
import '../tool/l10n/src/icu.dart';
import '../tool/l10n/src/report.dart';

/// An ARB the way gen-l10n reads it: `@@locale`, messages, `@key` entries.
Arb arb(String locale, Map<String, String> messages, {bool describe = true}) {
  return Arb.fromMap(locale, {
    '@@locale': locale,
    for (final entry in messages.entries) ...{
      entry.key: entry.value,
      if (describe)
        '@${entry.key}': {'description': 'Where ${entry.key} shows.'},
    },
  });
}

/// A template with [messages] plus the `languageName` every ARB carries.
Arb english(Map<String, String> messages, {bool describe = true}) =>
    arb('en', {'languageName': 'English', ...messages}, describe: describe);

/// A translation with [messages] plus its own `languageName`.
Arb translation(
  String locale,
  Map<String, String> messages, {
  String languageName = 'Překlad',
}) => arb(locale, {'languageName': languageName, ...messages}, describe: false);

/// The check for one translation, with every key recorded as current.
LocaleReport checkFresh(Arb template, Arb translated) {
  final recorded = {
    for (final key in translated.messages.keys)
      if (template.messages.containsKey(key))
        key: englishHash(template.messages[key]!),
  };
  return checkLocale(
    template: template,
    translation: translated,
    recorded: recorded,
  );
}

const pathPlural =
    '{count, plural, one{{count} file in {path}} other{{count} files in {path}}}';

void main() {
  group('ICU reader', () {
    test('placeholders of a plain message', () {
      expect(placeholdersOf('Folder {path} on {host}'), {'path', 'host'});
    });

    test('placeholders nested in plural branches', () {
      expect(placeholdersOf(pathPlural), {'count', 'path'});
    });

    test('plain text has no placeholders, quotes are text', () {
      expect(placeholdersOf("Can't reach the server"), isEmpty);
      expect(placeholdersOf("Don't touch '{name}'"), {'name'});
    });

    test('plural categories by selector', () {
      expect(pluralCategoriesOf('{n, plural, one{a} few{b} other{c}}'), {
        'n': {'one', 'few', 'other'},
      });
    });

    test('=0 is reported as =0', () {
      expect(pluralCategoriesOf('{n, plural, =0{none} other{some}}'), {
        'n': {'=0', 'other'},
      });
    });

    test('select is not a plural', () {
      expect(
        pluralCategoriesOf('{kind, select, gitlab{GitLab} other{Git}}'),
        isEmpty,
      );
      expect(
        placeholdersOf('{kind, select, gitlab{GitLab {host}} other{Git}}'),
        {'kind', 'host'},
      );
    });

    test('plurals nested in a select are found', () {
      expect(
        pluralCategoriesOf(
          '{kind, select, a{{n, plural, one{x} other{y}}} other{z}}',
        ),
        {
          'n': {'one', 'other'},
        },
      );
    });

    test('unbalanced braces are a format error', () {
      expect(
        () => placeholdersOf('{count, plural, one{x}'),
        throwsFormatException,
      );
      expect(() => placeholdersOf('closing } alone'), throwsFormatException);
    });
  });

  group('required plural categories', () {
    test('per language', () {
      expect(requiredPluralCategoriesFor('ru'), {
        'one',
        'few',
        'many',
        'other',
      });
      expect(requiredPluralCategoriesFor('uk'), {
        'one',
        'few',
        'many',
        'other',
      });
      expect(requiredPluralCategoriesFor('pl'), {
        'one',
        'few',
        'many',
        'other',
      });
      expect(requiredPluralCategoriesFor('cs'), {'one', 'few', 'other'});
      expect(requiredPluralCategoriesFor('sk'), {'one', 'few', 'other'});
      expect(requiredPluralCategoriesFor('de'), {'one', 'other'});
      expect(requiredPluralCategoriesFor('ka'), {'one', 'other'});
    });

    test('a regional locale uses its language', () {
      expect(requiredPluralCategoriesFor('pt_BR'), {'one', 'other'});
      expect(requiredPluralCategoriesFor('ru_UA'), {
        'one',
        'few',
        'many',
        'other',
      });
    });
  });

  group('plural gaps', () {
    final template = english({'files': pathPlural});

    test('cs translation without few is a plural gap', () {
      final report = checkFresh(
        template,
        translation('cs', {
          'files':
              '{count, plural, one{{count} soubor v {path}} '
              'other{{count} souborů v {path}}}',
        }),
      );
      expect(report.pluralGaps, [
        const PluralGap('files', ['few']),
      ]);
      expect(report.hasBugs, isTrue);
    });

    test('cs translation with one/few/many/other has no gap', () {
      final report = checkFresh(
        template,
        translation('cs', {
          'files':
              '{count, plural, one{{count} soubor v {path}} '
              'few{{count} soubory v {path}} '
              'many{{count} souboru v {path}} '
              'other{{count} souborů v {path}}}',
        }),
      );
      expect(report.pluralGaps, isEmpty);
      expect(report.hasBugs, isFalse);
    });

    test('ru translation without many is a plural gap', () {
      final report = checkFresh(
        template,
        translation('ru', {
          'files':
              '{count, plural, one{{count} файл в {path}} '
              'few{{count} файла в {path}} '
              'other{{count} файлов в {path}}}',
        }),
      );
      expect(report.pluralGaps, [
        const PluralGap('files', ['many']),
      ]);
    });

    test('de translation with only other is a plural gap (one missing)', () {
      final report = checkFresh(
        template,
        translation('de', {
          'files': '{count, plural, other{{count} Dateien in {path}}}',
        }),
      );
      expect(report.pluralGaps, [
        const PluralGap('files', ['one']),
      ]);
    });

    test('=1 never stands in for one', () {
      final report = checkFresh(
        template,
        translation('de', {
          'files':
              '{count, plural, =1{Eine Datei in {path}} '
              'other{{count} Dateien in {path}}}',
        }),
      );
      expect(report.pluralGaps, [
        const PluralGap('files', ['one']),
      ]);
    });

    test('a translation that drops the plural misses every category', () {
      final report = checkFresh(
        template,
        translation('pl', {'files': 'Pliki ({count}) w {path}'}),
      );
      expect(report.pluralGaps, [
        const PluralGap('files', ['one', 'few', 'many', 'other']),
      ]);
    });

    test('the English template is held to English plurals too', () {
      final report = runReport(
        template: english({'files': '{count, plural, other{{count} files}}'}),
      );
      expect(report.templatePluralGaps, [
        const PluralGap('files', ['one']),
      ]);
      expect(report.hasBugs, isTrue);
    });
  });

  group('placeholders', () {
    final template = english({'files': pathPlural});

    test('renamed placeholder in a plural branch is a mismatch', () {
      final report = checkFresh(
        template,
        translation('cs', {
          'files':
              '{count, plural, one{{count} soubor v {path}} '
              'few{{count} soubory v {cesta}} '
              'other{{count} souborů v {path}}}',
        }),
      );
      expect(report.placeholderMismatch, ['files']);
      expect(report.hasBugs, isTrue);
    });

    test('dropped placeholder is a mismatch', () {
      final report = checkFresh(
        english({'where': 'Folder {path} on {host}'}),
        translation('de', {'where': 'Ordner {path}'}),
      );
      expect(report.placeholderMismatch, ['where']);
    });

    test('a translation ICU cannot read is a mismatch', () {
      final report = checkFresh(
        english({'where': 'Folder {path}'}),
        translation('de', {'where': 'Ordner {path'}),
      );
      expect(report.placeholderMismatch, ['where']);
    });

    test('reordered placeholders match', () {
      final report = checkFresh(
        english({'where': 'Folder {path} on {host}'}),
        translation('de', {'where': 'Auf {host}: Ordner {path}'}),
      );
      expect(report.placeholderMismatch, isEmpty);
      expect(report.hasBugs, isFalse);
    });
  });

  group('keys', () {
    test('orphaned key is a bug', () {
      final report = checkFresh(
        english({'a': 'A text'}),
        translation('de', {'a': 'Ein Text', 'gone': 'Weg'}),
      );
      expect(report.orphaned, ['gone']);
      expect(report.hasBugs, isTrue);
    });

    test('untranslated languageName is a bug', () {
      final report = checkFresh(
        english({}),
        translation('de', {}, languageName: 'English'),
      );
      expect(report.noLanguageName, isTrue);
      expect(report.hasBugs, isTrue);
    });

    test('missing languageName is a bug', () {
      final report = checkFresh(english({}), arb('de', {}, describe: false));
      expect(report.noLanguageName, isTrue);
      expect(report.hasBugs, isTrue);
    });

    test('a translated languageName is fine', () {
      final report = checkFresh(english({}), translation('de', {}));
      expect(report.noLanguageName, isFalse);
      expect(report.hasBugs, isFalse);
    });

    test('English key without description is a bug', () {
      final template = Arb.fromMap('en', {
        '@@locale': 'en',
        'languageName': 'English',
        '@languageName': {'description': 'The language.'},
        'bare': 'No description',
        'empty': 'Empty description',
        '@empty': {'description': '  '},
        'noEntry': 'An @ entry without a description',
        '@noEntry': {'placeholders': <String, Object?>{}},
      });
      final report = runReport(template: template);
      expect(report.noDescription, ['bare', 'empty', 'noEntry']);
      expect(report.hasBugs, isTrue);
      expect(report.exitCode, 1);
    });

    test('@@ metadata is not a message', () {
      final parsed = Arb.fromMap('en', {
        '@@locale': 'en',
        '@@last_modified': '2026-12-18',
        'a': 'A',
        '@a': {'description': 'A.'},
      });
      expect(parsed.messages.keys, ['a']);
      expect(parsed.descriptions, {'a': 'A.'});
    });

    test('the locale comes from the file name', () {
      expect(localeOfArbFile('app_en.arb'), 'en');
      expect(localeOfArbFile('app_pt_BR.arb'), 'pt_BR');
      expect(localeOfArbFile('app_localizations.dart'), isNull);
      expect(localeOfArbFile('notes.arb'), isNull);
    });

    test('a key translated without a record is stale', () {
      final report = checkLocale(
        template: english({'a': 'A text'}),
        translation: translation('de', {'a': 'Ein Text'}),
        recorded: {'languageName': englishHash('English')},
      );
      expect(report.stale, ['a']);
      expect(report.hasBugs, isFalse);
    });

    test('the hash is the first 12 hex chars of SHA-256', () {
      // printf 'Sync failed' | sha256sum | cut -c1-12
      expect(englishHash('Sync failed'), 'abf3e80b5b4c');
      expect(englishHash('Сбой'), matches(RegExp(r'^[0-9a-f]{12}$')));
    });
  });

  group('end to end', () {
    late Directory repo;

    setUp(() {
      repo = Directory.systemTemp.createTempSync('l10n_check_');
      Directory('${repo.path}/lib/l10n').createSync(recursive: true);
    });

    tearDown(() => repo.deleteSync(recursive: true));

    void writeJson(String path, Object json) {
      File('${repo.path}/$path')
        ..createSync(recursive: true)
        ..writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
    }

    test('missing and stale keys are reported, not bugs', () {
      writeJson('lib/l10n/app_en.arb', {
        '@@locale': 'en',
        'languageName': 'English',
        '@languageName': {'description': 'The language.'},
        'a': 'Sync failed',
        '@a': {'description': 'Sync error.'},
        'b': 'Sync done',
        '@b': {'description': 'Sync success.'},
      });
      writeJson('lib/l10n/app_ru.arb', {
        '@@locale': 'ru',
        'languageName': 'Русский',
        'a': 'Ошибка',
      });
      writeJson('lib/l10n/translation_state.json', {
        'ru': {
          'languageName': englishHash('English'),
          'a': englishHash('Sync broke'),
        },
      });

      final report = runChecks(repo);

      final ru = report.locales['ru']!;
      expect(ru.missing, ['b']);
      expect(ru.stale, ['a']);
      expect(report.hasBugs, isFalse);
      expect(report.exitCode, 0);

      final json = report.toJson();
      expect(json['locales'], {
        'ru': {
          'missing': ['b'],
          'stale': ['a'],
          'orphaned': <String>[],
          'placeholderMismatch': <String>[],
          'pluralGaps': <Object>[],
          'noLanguageName': false,
        },
      });
      expect(json['hardcoded'], isEmpty);
    });

    test('recording a locale clears its stale keys', () {
      writeJson('lib/l10n/app_en.arb', {
        '@@locale': 'en',
        'languageName': 'English',
        '@languageName': {'description': 'The language.'},
        'a': 'Sync failed',
        '@a': {'description': 'Sync error.'},
      });
      writeJson('lib/l10n/app_ru.arb', {
        '@@locale': 'ru',
        'languageName': 'Русский',
        'a': 'Ошибка',
      });
      writeJson('lib/l10n/translation_state.json', {
        'de': {'a': 'kept00000000'},
      });

      expect(runChecks(repo).locales['ru']!.stale, ['a', 'languageName']);
      expect(recordLocale(repo, 'ru'), 2);
      expect(runChecks(repo).locales['ru']!.stale, isEmpty);

      final state = jsonDecode(
        File('${repo.path}/lib/l10n/translation_state.json').readAsStringSync(),
      );
      expect(state['de'], {'a': 'kept00000000'});
      expect(state['ru'], {
        'a': englishHash('Sync failed'),
        'languageName': englishHash('English'),
      });
    });

    test('hard-coded strings are found under lib/src', () {
      writeJson('lib/l10n/app_en.arb', {
        '@@locale': 'en',
        'languageName': 'English',
        '@languageName': {'description': 'The language.'},
      });
      File('${repo.path}/lib/src/views/a_view.dart')
        ..createSync(recursive: true)
        ..writeAsStringSync("final a = Text('Sync failed');\n");
      File('${repo.path}/lib/src/views/a_view.g.dart')
        ..createSync(recursive: true)
        ..writeAsStringSync("final a = Text('Generated text');\n");
      File('${repo.path}/lib/src/logic/period_stats_markdown.dart')
        ..createSync(recursive: true)
        ..writeAsStringSync("final a = 'Total spent';\n");
      File('${repo.path}/lib/src/routing/router.dart')
        ..createSync(recursive: true)
        ..writeAsStringSync("final a = 'Not scanned';\n");

      final hits = scanHardcoded(repo);
      expect(hits.map((h) => (h.file, h.line, h.literal)), [
        ('lib/src/views/a_view.dart', 1, 'Sync failed'),
      ]);
      expect(runChecks(repo).exitCode, 1);

      File('${repo.path}/tool/l10n/unmigrated.txt')
        ..createSync(recursive: true)
        ..writeAsStringSync('# PR 2\nlib/src/views/a_view.dart\n');
      final report = runChecks(repo);
      expect(report.hardcoded, hasLength(1));
      expect(report.exitCode, 0);
    });
  });

  group('hard-coded strings', () {
    List<String> literals(String source, {Allowlist? allowlist}) => scanSource(
      'lib/src/views/x.dart',
      source,
      allowlist: allowlist,
    ).map((hit) => hit.literal).toList();

    test("Text('Sync failed') is a hit", () {
      expect(literals("Text('Sync failed')"), ['Sync failed']);
    });

    test('a single capitalised word is a hit', () {
      expect(literals('const label = "Settings";'), ['Settings']);
    });

    test("log('x happened') is not", () {
      expect(literals("log('x happened')"), isEmpty);
      expect(
        literals(
          "developer.log(\n  'Sync failed for \$path',\n"
          "  name: 'flatplan.sync',\n);",
        ),
        isEmpty,
      );
    });

    test("import 'package:a/b.dart'; is not", () {
      expect(literals("import 'package:a/b.dart';"), isEmpty);
      expect(literals("export 'Some File.dart';"), isEmpty);
      expect(literals("part 'Some File.g.dart';"), isEmpty);
      expect(literals("part of 'Some Library.dart';"), isEmpty);
    });

    test('annotations are not', () {
      expect(
        literals("@Deprecated('Use something else')\nvoid f() {}"),
        isEmpty,
      );
      expect(
        literals("@JsonKey(\n  name: 'Some Key',\n)\nfinal int x;"),
        isEmpty,
      );
    });

    test('keys, identifiers and formats are not', () {
      expect(literals("map['last_error']"), isEmpty);
      expect(literals("DateFormat('yyyy-MM-dd')"), isEmpty);
      expect(literals("'application/json'"), isEmpty);
      expect(literals("'\$a/\$b'"), isEmpty);
      expect(literals("'x'"), isEmpty);
      expect(literals("'A'"), isEmpty);
    });

    test('interpolations are kept as written, removed for the test', () {
      expect(literals(r"Text('$count days left')"), [r'$count days left']);
      expect(literals(r"Text('${stats.days} days left')"), [
        r'${stats.days} days left',
      ]);
      expect(literals(r"'${a.b}-${c}'"), isEmpty);
    });

    test('a string inside an interpolation is scanned too', () {
      expect(literals(r"""Text('${ok ? 'All good' : 'x'}')"""), ['All good']);
    });

    test('comments are not scanned', () {
      expect(literals("// Text('Sync failed')\n/* 'Sync failed' */"), isEmpty);
      expect(
        literals("/// A doc comment with 'Quoted Text'\nvoid f() {}"),
        isEmpty,
      );
    });

    test('raw and triple-quoted strings are scanned', () {
      expect(literals(r"r'Raw text $here'"), [r'Raw text $here']);
      expect(literals("'''Three\nlines'''"), ['Three\nlines']);
    });

    test('escaped quotes do not end the literal', () {
      expect(literals(r"Text('Can\'t sync')"), [r"Can\'t sync"]);
    });

    test('line numbers are the literal start line', () {
      final hits = scanSource(
        'lib/src/views/x.dart',
        "void f() {\n  // 'Ignored text'\n  return Text('Hello there');\n}\n",
      );
      expect(hits.single.line, 3);
      expect(hits.single.file, 'lib/src/views/x.dart');
    });

    test('an allowlisted literal is not reported', () {
      final allowlist = Allowlist.parse(
        '# HTTP\n'
        'lib/src/views/x.dart:Authorization\n'
        'lib/src/views/other.dart:Accept\n',
      );
      expect(
        literals(
          "headers['Authorization'] = 'Bearer'; h['Accept'] = 'x';",
          allowlist: allowlist,
        ),
        ['Bearer', 'Accept'],
      );
    });

    test('a whole file can be allowlisted', () {
      final allowlist = Allowlist.parse('lib/src/views/x.dart:*\n');
      expect(literals("Text('Sync failed')", allowlist: allowlist), isEmpty);
    });

    test('a file listed in unmigrated.txt is reported but not a bug', () {
      const hit = HardcodedHit('lib/src/views/x.dart', 1, 'Sync failed');
      final listed = runReport(
        hardcoded: [hit],
        unmigrated: {'lib/src/views/x.dart'},
      );
      expect(listed.hardcoded, [hit]);
      expect(listed.hasBugs, isFalse);
      expect(listed.exitCode, 0);

      final unlisted = runReport(hardcoded: [hit]);
      expect(unlisted.hasBugs, isTrue);
      expect(unlisted.exitCode, 1);
    });

    test('unmigrated.txt ignores comments and blank lines', () {
      expect(parsePathList('# header\n\nlib/a.dart\n  lib/b.dart  \n'), {
        'lib/a.dart',
        'lib/b.dart',
      });
    });
  });

  test('repository passes the structural checks', () {
    final report = runChecks(Directory.current);
    expect(report.bugs, isEmpty);
  });
}

/// A report over fixtures: an English-only template unless given.
CheckReport runReport({
  Arb? template,
  List<HardcodedHit> hardcoded = const [],
  Set<String> unmigrated = const {},
}) {
  return buildReport(
    template: template ?? english({}),
    translations: const [],
    state: const {},
    hardcoded: hardcoded,
    unmigrated: unmigrated,
  );
}
