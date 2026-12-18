import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../tool/l10n/check.dart' as cli;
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

    test('=1 together with one is a bug, in a translation and in English', () {
      final report = checkFresh(
        template,
        translation('de', {
          'files':
              '{count, plural, =1{Eine Datei in {path}} '
              'one{{count} Datei in {path}} '
              'other{{count} Dateien in {path}}}',
        }),
      );
      expect(report.pluralGaps, isEmpty);
      expect(report.pluralErrors.map((e) => e.key), ['files']);
      expect(report.hasBugs, isTrue);

      final english = runReport(
        template: arb('en', {
          'languageName': 'English',
          'files':
              '{count, plural, =1{One file} one{{count} file} '
              'other{{count} files}}',
        }),
      );
      expect(english.template.pluralErrors.map((e) => e.key), ['files']);
      expect(english.hasBugs, isTrue);
    });

    test('=0 next to one is fine', () {
      final report = checkFresh(
        template,
        translation('de', {
          'files':
              '{count, plural, =0{Keine Datei in {path}} '
              'one{{count} Datei in {path}} '
              'other{{count} Dateien in {path}}}',
        }),
      );
      expect(report.pluralErrors, isEmpty);
      expect(report.hasBugs, isFalse);
    });

    test('ru, uk and pt one without the count is a bug (21, 0)', () {
      for (final (locale, message) in [
        (
          'ru',
          '{count, plural, one{1 файл в {path}} few{{count} файла в {path}} '
              'many{{count} файлов в {path}} other{{count} файла в {path}}}',
        ),
        (
          'uk',
          '{count, plural, one{один файл у {path}} '
              'few{{count} файли у {path}} many{{count} файлів у {path}} '
              'other{{count} файлу у {path}}}',
        ),
        (
          'pt',
          '{count, plural, one{1 arquivo em {path}} '
              'other{{count} arquivos em {path}}}',
        ),
      ]) {
        final report = checkFresh(
          template,
          translation(locale, {'files': message}),
        );
        expect(report.pluralErrors.map((e) => e.key), [
          'files',
        ], reason: locale);
        expect(report.hasBugs, isTrue, reason: locale);
      }
    });

    test('pt one without the count, with =0 taking 0, says so', () {
      final report = checkFresh(
        template,
        translation('pt', {
          'files':
              '{count, plural, =0{Nenhum arquivo em {path}} '
              'one{1 arquivo em {path}} other{{count} arquivos em {path}}}',
        }),
      );
      final problem = report.pluralErrors.single.problem;
      expect(problem, contains('=0'));
      expect(problem, isNot(contains('one also covers 0')));

      final withoutZero = checkFresh(
        template,
        translation('pt', {
          'files':
              '{count, plural, one{1 arquivo em {path}} '
              'other{{count} arquivos em {path}}}',
        }),
      );
      expect(
        withoutZero.pluralErrors.single.problem,
        contains('one also covers 0'),
      );
    });

    test('one without the count is fine where one is only 1', () {
      for (final (locale, message) in [
        (
          'cs',
          '{count, plural, one{Jeden soubor v {path}} '
              'few{{count} soubory v {path}} other{{count} souborů v {path}}}',
        ),
        (
          'de',
          '{count, plural, one{Eine Datei in {path}} '
              'other{{count} Dateien in {path}}}',
        ),
      ]) {
        final report = checkFresh(
          template,
          translation(locale, {'files': message}),
        );
        expect(report.pluralErrors, isEmpty, reason: locale);
      }
    });

    test('ru one with the count, nested in a select, is fine', () {
      final report = checkFresh(
        english({
          'left':
              '{kind, select, day{{count, plural, one{{count} day} '
              'other{{count} days}}} other{{count} left}}',
        }),
        translation('ru', {
          'left':
              '{kind, select, day{{count, plural, one{{count} день} '
              'few{{count} дня} many{{count} дней} other{{count} дня}}} '
              'other{{count} осталось}}',
        }),
      );
      expect(report.pluralErrors, isEmpty);
      expect(report.hasBugs, isFalse);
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

    test('select case keys must be the English ones', () {
      final template = english({
        'vault':
            '{kind, select, gitlab{GitLab vault} github{GitHub vault} '
            'other{Git vault}}',
      });
      final renamed = checkFresh(
        template,
        translation('ru', {
          'vault':
              '{kind, select, gitlabu{Хранилище GitLab} '
              'github{Хранилище GitHub} other{Хранилище Git}}',
        }),
      );
      expect(renamed.placeholderMismatch, ['vault']);
      expect(renamed.hasBugs, isTrue);

      final dropped = checkFresh(
        template,
        translation('ru', {
          'vault':
              '{kind, select, gitlab{Хранилище GitLab} other{Хранилище Git}}',
        }),
      );
      expect(dropped.placeholderMismatch, ['vault']);

      final same = checkFresh(
        template,
        translation('ru', {
          'vault':
              '{kind, select, github{Хранилище GitHub} '
              'gitlab{Хранилище GitLab} other{Хранилище Git}}',
        }),
      );
      expect(same.placeholderMismatch, isEmpty);
      expect(same.hasBugs, isFalse);
    });

    test('an empty or blank translation is a bug', () {
      final report = checkFresh(
        english({'a': 'A text', 'b': 'B text', 'c': 'C text'}),
        translation('de', {'a': '', 'b': '  ', 'c': 'C-Text'}),
      );
      expect(report.empty, ['a', 'b']);
      expect(report.hasBugs, isTrue);
      expect(
        runReport(
          template: english({'a': 'A text'}),
          translations: [
            translation('de', {'a': ' '}),
          ],
        ).bugs,
        ['de: a is empty'],
      );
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

    test('the English name padded with spaces is still untranslated', () {
      final report = checkFresh(
        english({}),
        translation('de', {}, languageName: ' English '),
      );
      expect(report.noLanguageName, isTrue);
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
          'empty': <String>[],
          'placeholderMismatch': <String>[],
          'pluralGaps': <Object>[],
          'pluralErrors': <Object>[],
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
      expect(recordLocale(repo, 'ru').recorded, ['a', 'languageName']);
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

    void writeDart(String path, String source) {
      File('${repo.path}/$path')
        ..createSync(recursive: true)
        ..writeAsStringSync(source);
    }

    void writeTemplate() => writeJson('lib/l10n/app_en.arb', {
      '@@locale': 'en',
      'languageName': 'English',
      '@languageName': {'description': 'The language.'},
    });

    test('hard-coded strings are found anywhere under lib', () {
      writeTemplate();
      writeDart(
        'lib/src/views/a_view.dart',
        "final a = Text('Sync failed');\n",
      );
      writeDart('lib/main.dart', "final title = Text('Main text');\n");
      writeDart('lib/src/routing/router.dart', "final a = 'Router text';\n");
      writeDart(
        'lib/src/views/a_view.g.dart',
        "final a = Text('Generated');\n",
      );
      writeDart('lib/src/models/m.freezed.dart', "final a = 'Frozen text';\n");
      writeDart(
        'lib/src/logic/period_stats_markdown.dart',
        "final a = 'Total spent';\n",
      );
      writeDart(
        'lib/l10n/app_localizations_en.dart',
        "String get a => 'Generated English';\n",
      );
      writeDart(
        'lib/l10n/app_localizations.dart',
        "String get a => 'Generated base';\n",
      );
      writeDart('test/a_test.dart', "final a = Text('Test text');\n");

      final hits = scanHardcoded(repo);
      expect(hits.map((h) => (h.file, h.line, h.literal)), [
        ('lib/main.dart', 1, 'Main text'),
        ('lib/src/routing/router.dart', 1, 'Router text'),
        ('lib/src/views/a_view.dart', 1, 'Sync failed'),
      ]);
      expect(runChecks(repo).exitCode, 1);

      writeDart(
        'tool/l10n/unmigrated.txt',
        '# PR 2\nlib/main.dart\nlib/src/routing/router.dart\n'
            'lib/src/views/a_view.dart\n',
      );
      final report = runChecks(repo);
      expect(report.hardcoded, hasLength(3));
      expect(report.exitCode, 0);
    });

    test('storage, sync and logic must not import the translations', () {
      writeTemplate();
      writeDart(
        'lib/src/storage/s.dart',
        "import 'dart:io';\n"
            "import '../../l10n/app_localizations.dart';\n",
      );
      writeDart(
        'lib/src/sync/gitlab/g.dart',
        "import 'package:flatplan/l10n/delegates.dart';\n",
      );
      writeDart(
        'lib/src/logic/l.dart',
        "export 'package:flatplan/l10n/app_localizations_en.dart';\n",
      );
      // A view may, and a comment or a string mentioning l10n is no import.
      writeDart(
        'lib/src/views/v.dart',
        "import '../../l10n/app_localizations.dart';\n",
      );
      writeDart(
        'lib/src/storage/fine.dart',
        "// import '../../l10n/app_localizations.dart';\n"
            "final a = 'lib/l10n/app_en.arb';\n",
      );

      final report = runChecks(repo);
      expect(report.l10nImports.map((i) => (i.file, i.line, i.uri)), [
        (
          'lib/src/logic/l.dart',
          1,
          'package:flatplan/l10n/app_localizations_en.dart',
        ),
        ('lib/src/storage/s.dart', 2, '../../l10n/app_localizations.dart'),
        (
          'lib/src/sync/gitlab/g.dart',
          1,
          'package:flatplan/l10n/delegates.dart',
        ),
      ]);
      expect(report.bugs, hasLength(3));
      expect(report.bugs.first, startsWith('lib/src/logic/l.dart:1: '));
      expect(report.exitCode, 1);
      expect(report.toJson()['l10nImports'], [
        {
          'file': 'lib/src/logic/l.dart',
          'line': 1,
          'import': 'package:flatplan/l10n/app_localizations_en.dart',
        },
        {
          'file': 'lib/src/storage/s.dart',
          'line': 2,
          'import': '../../l10n/app_localizations.dart',
        },
        {
          'file': 'lib/src/sync/gitlab/g.dart',
          'line': 1,
          'import': 'package:flatplan/l10n/delegates.dart',
        },
      ]);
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
      expect(literals(r"""Text('${ok ? 'All good' : '-'}')"""), ['All good']);
    });

    test('a lowercase word given to Text or a tooltip is a hit', () {
      expect(literals("Text('paid')"), ['paid']);
      expect(literals("const SelectableText('copied')"), ['copied']);
      expect(literals("Tooltip(message: 'remove', child: x)"), ['remove']);
      expect(literals("IconButton(tooltip: 'delete', onPressed: f)"), [
        'delete',
      ]);
      expect(
        literals("InputDecoration(labelText: 'name', hintText: 'amount')"),
        ['name', 'amount'],
      );
      expect(literals("Icon(Icons.close, semanticLabel: 'close')"), ['close']);
      expect(literals("Text('could' 'not')"), ['could', 'not']);
    });

    test(
      'a lowercase word given to a prefix, suffix or picker text is a hit',
      () {
        expect(
          literals("InputDecoration(prefixText: 'eur', suffixText: 'days')"),
          ['eur', 'days'],
        );
        expect(
          literals(
            "showDatePicker(helpText: 'pick', cancelText: 'close', "
            "confirmText: 'done')",
          ),
          ['pick', 'close', 'done'],
        );
        expect(literals("InputDecoration(suffixText: '%')"), isEmpty);
      },
    );

    test('Text and tooltips without a word are not', () {
      expect(literals("Text('x')"), isEmpty);
      expect(literals("Text('-')"), isEmpty);
      expect(literals(r"Text('$a / $b')"), isEmpty);
      expect(literals("Tooltip(message: '…')"), isEmpty);
      // A named argument that is not a text slot.
      expect(literals("Key(value: 'paid')"), isEmpty);
      expect(literals("Text(map['paid'])"), isEmpty);
    });

    test('a word picked by ?: is a hit', () {
      expect(literals("n == 1 ? 'day' : 'days'"), ['day', 'days']);
      expect(literals(r"Text('${isIncome ? 'received' : 'paid'} $amount')"), [
        'received',
        'paid',
      ]);
      expect(
        literals(
          "x\n    ? 'one'\n    : other\n        ? 'two'\n"
          "        : 'three'",
        ),
        ['one', 'two', 'three'],
      );
    });

    test('a word picked by a switch expression arm is a hit', () {
      expect(
        literals(
          "final label = switch (scope) {\n"
          "  Scope.a => 'mandatory',\n"
          "  Scope.b when ok => 'optional',\n"
          "};",
        ),
        ['mandatory', 'optional'],
      );
    });

    test('machine text around ?:, => and : is not', () {
      expect(literals("map[x ? 'a_b' : 'c-d']"), isEmpty);
      expect(literals("String get kind => 'gitlab';"), isEmpty);
      expect(literals("String kind() => 'gitlab';"), isEmpty);
      expect(literals("final a = x ?? 'a_b';"), isEmpty);
      expect(literals("final a = x?.y ?? 'c-d';"), isEmpty);
      expect(literals("String? a = 'value';"), isEmpty);
      expect(literals("Map<String, int?> m = {'key': 1};"), isEmpty);
      expect(literals("switch (x) { case 'key': return; }"), isEmpty);
      expect(
        literals("switch (x) { case 'key': list.map((e) => e); }"),
        isEmpty,
      );
      expect(literals("f(name: 'value', other: x ? a : b)"), isEmpty);
      expect(literals("{'key': x ? a : b, 'other': 'value'}"), isEmpty);
      expect(literals("final m = {'k': x ? 'a1' : 'b2'};"), isEmpty);
    });

    test('a word given to text:, label:, title: or subtitle: is a hit', () {
      expect(literals("TextSpan(text: 'paid')"), ['paid']);
      expect(literals("Tab(text: 'spent')"), ['spent']);
      expect(literals("Semantics(label: 'chart')"), ['chart']);
      expect(literals("_Header(title: 'vault')"), ['vault']);
      expect(literals("ListTile(subtitle: 'synced')"), ['synced']);
      expect(literals("TextSpan(text: 'paid' 'out')"), ['paid', 'out']);
    });

    test('a value that is not a text slot is not', () {
      expect(literals("ValueKey('chart')"), isEmpty);
      expect(literals("Tab(text: '-')"), isEmpty);
      expect(literals("Semantics(label: x ? a : b)"), isEmpty);
      expect(literals("f(context: 'chart')"), isEmpty);
    });

    test('a word right after ?? is a hit', () {
      expect(literals("final a = x ?? 'none';"), ['none']);
      expect(literals("final a = x?.y ?? 'none';"), ['none']);
      expect(literals("final a = x ?? y ?? 'none';"), ['none']);
      expect(literals("final a = x?.y ?? 0;"), isEmpty);
      expect(literals("final a = x ?? y;"), isEmpty);
      expect(literals("final a = x ?? 'a_b';"), isEmpty);
    });

    test('a word assigned with ??= is not a hit', () {
      // Known gap: only `??` itself marks a fallback. Pinned so a change to
      // it is deliberate.
      expect(literals("x ??= 'none';"), isEmpty);
    });

    test('?? does not disturb a conditional around it', () {
      expect(literals("final a = x ? (y ?? 'none') : 'other';"), [
        'none',
        'other',
      ]);
      expect(literals("final a = x ? 'one' : y ?? 'two';"), ['one', 'two']);
    });

    test('a word returned inside a switch statement is a hit', () {
      expect(
        literals("String f(Kind k) { switch (k) { case A: return 'spent'; } }"),
        ['spent'],
      );
      expect(
        literals(
          "switch (k) {\n"
          "  case A:\n    return 'spent';\n"
          "  default:\n    return 'earned';\n"
          "}",
        ),
        ['spent', 'earned'],
      );
    });

    test('a return outside a switch statement body is not', () {
      expect(literals("String f() { return 'id'; }"), isEmpty);
      expect(literals("String f() { return 'spent'; }"), isEmpty);
      expect(
        literals("String f() { switch (k) { case A: break; } return 'x'; }"),
        isEmpty,
      );
      // A braced case body is not a switch body of its own: a known gap,
      // pinned so a change to it is deliberate.
      expect(literals("switch (k) { case A: { return 'spent'; } }"), isEmpty);
      expect(literals("switch (k) { case A: return 'id_1'; }"), isEmpty);
      expect(literals("switch (k) { case A: return x; }"), isEmpty);
    });

    group('DateFormat and NumberFormat', () {
      List<String> formats(String path, String source) =>
          scanSource(path, source).map((hit) => hit.literal).toList();

      const views = 'lib/src/views/a.dart';

      test('a construction in a view is a hit, written as called', () {
        expect(formats(views, "DateFormat('MMM d').format(d)"), [
          'DateFormat(',
        ]);
        expect(formats(views, 'DateFormat.yMMMd().format(d)'), [
          'DateFormat.yMMMd(',
        ]);
        expect(formats(views, 'NumberFormat.simpleCurrency(name: c)'), [
          'NumberFormat.simpleCurrency(',
        ]);
        expect(formats(views, 'NumberFormat(pattern)'), ['NumberFormat(']);
        expect(formats(views, 'NumberFormat.decimalPattern()'), [
          'NumberFormat.decimalPattern(',
        ]);
      });

      test('a component is checked too', () {
        expect(formats('lib/src/components/a.dart', "DateFormat('MMM d')"), [
          'DateFormat(',
        ]);
      });

      test('a static field is a hit once, a type annotation is not', () {
        expect(
          formats(
            views,
            "static final DateFormat _day = DateFormat('d');\n"
            'final NumberFormat format;\n'
            'void f(NumberFormat format, DateFormat other) {}',
          ),
          ['DateFormat('],
        );
      });

      test('a format inside an interpolation is a hit', () {
        expect(formats(views, r"Text('${DateFormat.MMMd().format(d)}')"), [
          'DateFormat.MMMd(',
        ]);
      });

      test('comments, strings and log calls are not scanned', () {
        expect(
          formats(views, "/// a DateFormat('x') call\nvoid f() {}"),
          isEmpty,
        );
        expect(formats(views, "// NumberFormat.simpleCurrency()\n"), isEmpty);
        expect(formats(views, "/* DateFormat('x') */"), isEmpty);
        expect(formats(views, r"final s = 'x_DateFormat(x)';"), isEmpty);
        expect(formats(views, "log(DateFormat('x').format(d))"), isEmpty);
      });

      test('the import of a format is not a hit', () {
        expect(
          formats(views, "import 'package:intl/intl.dart' show DateFormat;"),
          isEmpty,
        );
      });

      test('other folders do not report the construction', () {
        const source = "DateFormat('yMd').format(d)";
        expect(formats('lib/src/logic/a.dart', source), isEmpty);
        expect(formats('lib/src/storage/a.dart', source), isEmpty);
        expect(formats('lib/src/providers/a.dart', source), isEmpty);
        expect(formats('lib/l10n/formats.dart', source), isEmpty);
        expect(formats('lib/src/viewsx/a.dart', source), isEmpty);
      });

      test('a format hit is reported with its line and can be allowlisted', () {
        final hits = scanSource(views, "void f() {\n  DateFormat('x');\n}\n");
        expect(hits.single, const HardcodedHit(views, 2, 'DateFormat('));
        final allowlist = Allowlist.parse('$views:DateFormat(\n');
        expect(
          scanSource(views, "DateFormat('x')", allowlist: allowlist),
          isEmpty,
        );
      });

      test('where the construction is the hit, its pattern is not UI text', () {
        // One hit for the construction, none for "MMM d" inside it.
        expect(formats(views, "DateFormat('MMM d').format(d)"), [
          'DateFormat(',
        ]);
        expect(formats('lib/src/components/a.dart', "DateFormat('MMM d')"), [
          'DateFormat(',
        ]);
        expect(formats(views, "NumberFormat('#,##0 EUR')"), ['NumberFormat(']);
      });

      test('elsewhere the pattern is a literal like any other', () {
        const source = "DateFormat('MMM d').format(d)";
        expect(formats('lib/src/providers/a.dart', source), ['MMM d']);
        expect(formats('lib/src/logic/a.dart', source), ['MMM d']);
        expect(formats('lib/l10n/formats.dart', source), ['MMM d']);
        expect(formats('lib/src/viewsx/a.dart', source), ['MMM d']);
        // A pattern that is no text is still no hit.
        expect(
          formats('lib/src/logic/a.dart', "DateFormat('yyyy-MM-dd')"),
          isEmpty,
        );
      });

      test('a pattern literal elsewhere can be allowlisted', () {
        final allowlist = Allowlist.parse('lib/l10n/formats.dart:d MMM\n');
        expect(
          scanSource(
            'lib/l10n/formats.dart',
            "DateFormat('d MMM', 'en')",
            allowlist: allowlist,
          ),
          isEmpty,
        );
      });
    });

    test('an interpolation glued to letters is a hit', () {
      expect(literals(r"'${day}th'"), [r'${day}th']);
      expect(literals(r"""'categor${n == 1 ? 'y' : 'ies'} configured'"""), [
        r"categor${n == 1 ? 'y' : 'ies'} configured",
        'y',
        'ies',
      ]);
      expect(literals(r"'categor${suffix}'"), [r'categor${suffix}']);
      expect(literals(r"'#$tag'"), isEmpty);
      expect(literals(r"'$a-$b'"), isEmpty);
      expect(literals(r"'${a}/${b}'"), isEmpty);
      expect(literals(r"'\n$a'"), isEmpty);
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

    test('a file unmigrated.txt lists without a hit is a bug', () {
      const hit = HardcodedHit('lib/src/views/x.dart', 1, 'Sync failed');
      final report = runReport(
        hardcoded: [hit],
        unmigrated: {'lib/src/views/x.dart', 'lib/src/views/clean.dart'},
      );
      expect(report.unmigratedWithoutHits, ['lib/src/views/clean.dart']);
      expect(report.bugs, [
        'tool/l10n/unmigrated.txt lists lib/src/views/clean.dart, which has '
            'no hard-coded text left: drop the line',
      ]);
      expect(report.exitCode, 1);
    });

    test('unmigrated.txt ignores comments and blank lines', () {
      expect(parsePathList('# header\n\nlib/a.dart\n  lib/b.dart  \n'), {
        'lib/a.dart',
        'lib/b.dart',
      });
    });
  });

  group('the CLI', () {
    late Directory repo;

    setUp(() {
      repo = Directory.systemTemp.createTempSync('l10n_cli_');
    });

    tearDown(() => repo.deleteSync(recursive: true));

    void write(String path, String text) {
      File('${repo.path}/$path')
        ..createSync(recursive: true)
        ..writeAsStringSync(text);
    }

    void writeJson(String path, Object json) =>
        write(path, const JsonEncoder.withIndent('  ').convert(json));

    /// English with [english] keys and a Russian file with [russian] ones.
    void writeArbs(Map<String, String> english, Map<String, String> russian) {
      writeJson('lib/l10n/app_en.arb', {
        '@@locale': 'en',
        'languageName': 'English',
        '@languageName': {'description': 'The language.'},
        for (final MapEntry(:key, :value) in english.entries) ...{
          key: value,
          '@$key': {'description': 'Where $key shows.'},
        },
      });
      writeJson('lib/l10n/app_ru.arb', {
        '@@locale': 'ru',
        'languageName': 'Русский',
        ...russian,
      });
    }

    Map<String, Object?> readState() {
      final file = File('${repo.path}/lib/l10n/translation_state.json');
      return file.existsSync()
          ? jsonDecode(file.readAsStringSync()) as Map<String, Object?>
          : {};
    }

    /// Runs the CLI in [repo]: (exit code, stdout, stderr).
    (int, String, String) run(List<String> args) {
      final out = StringBuffer();
      final err = StringBuffer();
      final code = cli.run(args, repo, out: out, err: err);
      return (code, out.toString(), err.toString());
    }

    test('exit 0 with the JSON fields the skill reads', () {
      writeArbs({'a': 'Sync failed', 'b': 'Sync done'}, {'a': 'Ошибка'});
      writeJson('lib/l10n/translation_state.json', {
        'ru': {
          'languageName': englishHash('English'),
          'a': englishHash('Sync broke'),
        },
      });
      write('lib/src/views/v.dart', "final a = Text('Sync failed');\n");
      write('tool/l10n/unmigrated.txt', 'lib/src/views/v.dart\n');

      final (code, out, err) = run(['--json']);

      expect((code, err), (0, ''));
      final json = jsonDecode(out) as Map<String, Object?>;
      expect(json['bugs'], 0);
      expect(json['unmigratedWithoutHits'], isEmpty);
      expect(json['hardcoded'], [
        {
          'file': 'lib/src/views/v.dart',
          'line': 1,
          'literal': 'Sync failed',
          'unmigrated': true,
        },
      ]);
      final ru = (json['locales'] as Map)['ru'] as Map;
      expect(ru['missing'], ['b']);
      expect(ru['stale'], ['a']);

      expect(run([]).$1, 0);
      expect(run([]).$2, contains('OK: no bugs.'));
    });

    test('exit 1 on a bug, with the bug counted in the JSON', () {
      writeArbs({'a': 'Sync failed'}, {'a': 'Ошибка', 'gone': 'Нет'});
      write('tool/l10n/unmigrated.txt', 'lib/src/views/clean.dart\n');

      final (code, out, _) = run(['--json']);

      expect(code, 1);
      final json = jsonDecode(out) as Map<String, Object?>;
      expect(json['bugs'], 2);
      expect(json['unmigratedWithoutHits'], ['lib/src/views/clean.dart']);
      expect(((json['locales'] as Map)['ru'] as Map)['orphaned'], ['gone']);
      expect(run([]).$2, contains('FAILED: 2 bugs.'));
    });

    test('exit 2 on a usage error or outside the repository root', () {
      writeArbs({}, {});
      expect(run(['--nope']).$1, 2);
      expect(run(['--json', '--json']).$1, 2);
      expect(run(['--record']).$1, 2);
      expect(run(['--record', 'ru', 'languageName', '--all']).$1, 2);
      expect(run(['--record', 'en']).$1, 2);
      expect(run(['--record', 'de']).$1, 2);
      expect(run(['--record', 'ru', 'noSuchKey']).$1, 2);

      final empty = Directory.systemTemp.createTempSync('l10n_cli_empty_');
      addTearDown(() => empty.deleteSync(recursive: true));
      expect(cli.run([], empty, out: StringBuffer(), err: StringBuffer()), 2);
    });

    group('a malformed input file', () {
      void expectInputError(String path) {
        for (final args in [
          <String>[],
          ['--json'],
          ['--record', 'ru'],
        ]) {
          final (code, out, err) = run(args);
          expect(code, 2, reason: '$args');
          expect(out, isEmpty, reason: '$args: no partial report');
          expect(err.trim().split('\n'), hasLength(1), reason: '$args');
          expect(err, contains(path), reason: '$args');
        }
      }

      test('an ARB that is not JSON', () {
        writeArbs({'a': 'A text'}, {});
        write('lib/l10n/app_ru.arb', '{"languageName": "Русский",');
        expectInputError('lib/l10n/app_ru.arb');
      });

      test('an ARB message that is not a string', () {
        writeArbs({'a': 'A text'}, {});
        writeJson('lib/l10n/app_ru.arb', {'languageName': 'Русский', 'a': 1});
        expectInputError('lib/l10n/app_ru.arb');
      });

      test('translation_state.json of the wrong shape', () {
        writeArbs({'a': 'A text'}, {});
        writeJson('lib/l10n/translation_state.json', {'ru': 3});
        expectInputError('lib/l10n/translation_state.json');

        writeJson('lib/l10n/translation_state.json', {
          'ru': {'a': 1},
        });
        expectInputError('lib/l10n/translation_state.json');
      });

      test('an allowlist line that is not path:literal', () {
        writeArbs({'a': 'A text'}, {});
        write('tool/l10n/allowlist.txt', 'no colon here\n');
        final (code, out, err) = run(['--json']);
        expect((code, out), (2, ''));
        expect(err, contains('tool/l10n/allowlist.txt'));
      });
    });

    group('--record', () {
      test('records the keys never recorded, and says how many', () {
        writeArbs({'a': 'A text', 'b': 'B text'}, {'a': 'А', 'b': 'Б'});
        writeJson('lib/l10n/translation_state.json', {
          'de': {'a': 'kept00000000'},
          'ru': {'languageName': englishHash('English')},
        });

        final (code, out, err) = run(['--record', 'ru']);

        expect((code, err), (0, ''));
        expect(
          out.trim(),
          'Recorded 2 keys of ru in lib/l10n/translation_state.json.',
        );
        expect(readState(), {
          'de': {'a': 'kept00000000'},
          'ru': {
            'a': englishHash('A text'),
            'b': englishHash('B text'),
            'languageName': englishHash('English'),
          },
        });
      });

      test('creates translation_state.json when there is none', () {
        writeArbs({'a': 'A text'}, {'a': 'А'});
        final file = File('${repo.path}/lib/l10n/translation_state.json');
        expect(file.existsSync(), isFalse);

        final (code, out, err) = run(['--record', 'ru']);

        expect((code, err), (0, ''));
        expect(out, contains('Recorded 2 keys of ru'));
        expect(file.readAsStringSync(), endsWith('}\n'));
        expect(readState(), {
          'ru': {
            'a': englishHash('A text'),
            'languageName': englishHash('English'),
          },
        });
      });

      test('a state file it cannot write is one line and exit 2', () {
        writeArbs({'a': 'A text'}, {'a': 'А'});
        writeJson('lib/l10n/translation_state.json', <String, Object>{});
        final path = '${repo.path}/lib/l10n/translation_state.json';
        final chmod = Process.runSync('chmod', ['444', path]);
        if (chmod.exitCode != 0) {
          markTestSkipped('chmod is not available here');
          return;
        }
        addTearDown(() => Process.runSync('chmod', ['644', path]));
        try {
          File(path).openSync(mode: FileMode.append).closeSync();
          markTestSkipped('running as a user who can write read-only files');
          return;
        } on FileSystemException {
          // Read-only, as intended.
        }

        final (code, out, err) = run(['--record', 'ru']);

        expect((code, out), (2, ''));
        expect(err.trim().split('\n'), hasLength(1));
        expect(err, contains('lib/l10n/translation_state.json'));
        expect(readState(), isEmpty);
      });

      test('one key is one key', () {
        writeArbs({'a': 'A text'}, {'a': 'А'});
        writeJson('lib/l10n/translation_state.json', {
          'ru': {'languageName': englishHash('English')},
        });
        expect(
          run(['--record', 'ru']).$2.trim(),
          startsWith('Recorded 1 key '),
        );
      });

      test('refuses while a key whose English changed is not named', () {
        writeArbs({'a': 'A text', 'b': 'B text'}, {'a': 'А', 'b': 'Б'});
        final before = {
          'ru': {
            'a': englishHash('Old A text'),
            'languageName': englishHash('English'),
          },
        };
        writeJson('lib/l10n/translation_state.json', before);

        final (code, out, err) = run(['--record', 'ru']);

        expect((code, out), (1, ''));
        expect(err, contains('a'));
        expect(err, contains('--record ru a'));
        expect(readState(), before);
      });

      test('with keys, records only those', () {
        writeArbs({'a': 'A text', 'b': 'B text'}, {'a': 'А', 'b': 'Б'});
        writeJson('lib/l10n/translation_state.json', {
          'ru': {
            'a': englishHash('Old A text'),
            'languageName': englishHash('English'),
            'gone': 'dropped00000',
          },
        });

        final (code, out, _) = run(['--record', 'ru', 'a']);

        expect(code, 0);
        expect(out, contains('Recorded 1 key of ru'));
        expect(readState()['ru'], {
          'a': englishHash('A text'),
          'languageName': englishHash('English'),
        });
        // b was never recorded, so it is still stale; recording without
        // keys now takes it.
        expect(runChecks(repo).locales['ru']!.stale, ['b']);
        expect(run(['--record', 'ru']).$1, 0);
        expect(runChecks(repo).locales['ru']!.stale, isEmpty);
      });

      test('--all records every key', () {
        writeArbs({'a': 'A text', 'b': 'B text'}, {'a': 'А', 'b': 'Б'});
        writeJson('lib/l10n/translation_state.json', {
          'ru': {'a': englishHash('Old A text')},
        });

        final (code, out, _) = run(['--record', 'ru', '--all']);

        expect(code, 0);
        expect(out, contains('Recorded 3 keys of ru'));
        expect(runChecks(repo).locales['ru']!.stale, isEmpty);
      });

      test('refuses a locale with bugs, whatever is named', () {
        writeArbs({'a': 'Folder {path}'}, {'a': 'Папка'});
        for (final args in [
          ['--record', 'ru'],
          ['--record', 'ru', 'languageName'],
          ['--record', 'ru', '--all'],
        ]) {
          final (code, out, err) = run(args);
          expect((code, out), (1, ''), reason: '$args');
          expect(
            err,
            contains('ru: a has other placeholders'),
            reason: '$args',
          );
          expect(readState(), isEmpty, reason: '$args');
        }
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
  List<Arb> translations = const [],
  List<HardcodedHit> hardcoded = const [],
  Set<String> unmigrated = const {},
}) {
  return buildReport(
    template: template ?? english({}),
    translations: translations,
    state: const {},
    hardcoded: hardcoded,
    unmigrated: unmigrated,
  );
}
