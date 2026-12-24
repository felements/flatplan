import 'dart:io';

import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flutter_test/flutter_test.dart';

import 'period_fixtures.dart';

void main() {
  late MemoryWorkspace ws;
  late String mainContent;

  setUp(() async {
    ws = MemoryWorkspace();
    await repositoryOver(ws).savePeriod(december(categories: [food()]));
    mainContent = ws.files['2026-12-december.yaml']!;
  });

  const copyNames = {
    'Syncthing': '2026-12-december.sync-conflict-20261224-143200-ABCDEFG.yaml',
    'Dropbox': "2026-12-december (Dmitry's conflicted copy 2026-12-24).yaml",
    'Dropbox in Russian':
        '2026-12-december (конфликтующая копия Dmitry 2026-12-24).yaml',
    'Nextcloud': '2026-12-december (conflicted copy 2026-12-24 143200).yaml',
    'Google Drive': '2026-12-december (1).yaml',
    'OneDrive': '2026-12-december-DESKTOP-4F2.yaml',
    'iCloud': '2026-12-december 2.yaml',
    'FlatPlan': '2026-12-december.conflict-2026-12-24-1432.yaml',
  };

  for (final MapEntry(key: client, value: copyName) in copyNames.entries) {
    test(
      'a $client copy is a copy of the period, not a second period',
      () async {
        ws.files[copyName] = mainContent;
        final repo = repositoryOver(ws);

        final result = await repo.loadAll();

        expect(result.periods.map((p) => p.id), ['p1']);
        expect(result.copies.single.fileName, copyName);
        expect(result.copies.single.mainFileName, '2026-12-december.yaml');
        expect(repo.filenameForPeriod('p1'), '2026-12-december.yaml');
      },
    );
  }

  test(
    'the main file does not depend on the order files are listed in',
    () async {
      final copy = copyNames['Syncthing']!;
      final reversed = _ReversedWorkspace({...ws.files, copy: mainContent});

      final repo = repositoryOver(reversed);
      await repo.loadAll();

      expect(repo.filenameForPeriod('p1'), '2026-12-december.yaml');
    },
  );

  test(
    'a legacy <id>.yaml beside its sync-client copy stays the main file',
    () async {
      ws.files
        ..clear()
        ..['p1.yaml'] = mainContent
        ..['p1.sync-conflict-20261224-143200-ABCDEFG.yaml'] = mainContent;
      final repo = repositoryOver(ws);

      final result = await repo.loadAll();

      expect(repo.filenameForPeriod('p1'), 'p1.yaml');
      expect(
        result.copies.single.fileName,
        'p1.sync-conflict-20261224-143200-ABCDEFG.yaml',
      );
    },
  );

  for (final (what, name) in [
    ('an S3 vault marker', '.flatplan-vault'),
    ('a WebDAV vault marker', '.flatplan-vault-3f9a0c41d2b7e855'),
    ('a WebDAV write probe', '.flatplan-check-3f9a0c41d2b7e855-a'),
    ('a WebDAV write probe', '.flatplan-check-3f9a0c41d2b7e855-b'),
    ('an S3 write probe', '.flatplan-probe-0123456789abcdef'),
  ]) {
    test('$what ($name) is neither a period, a copy nor a change', () async {
      // Remote vaults keep these in their folder; a local folder synced
      // from one may carry them too.
      final repo = repositoryOver(ws);
      await repo.loadAll();
      expect(await repo.changedFiles(), isEmpty);
      ws.files[name] = 'flatplan-vault 1';

      final result = await repo.loadAll();

      expect(result.periods.map((p) => p.id), ['p1']);
      expect(result.copies, isEmpty);
      expect(result.failures, isEmpty);
      expect(await repo.changedFiles(), isEmpty);
      expect(DirectoryWorkspace.isTemporaryName(name), isFalse);
      expect(DirectoryWorkspace.targetOfTemporary(name), isNull);
      // The rule a real folder applies to a write a crash cut short.
      final folder = Directory.systemTemp.createTempSync('flatplan_marker_');
      addTearDown(() => folder.deleteSync(recursive: true));
      expect(
        DirectoryWorkspace(folder.path).targetOfInterruptedWrite(name),
        isNull,
      );
    });
  }

  test('a copy is located with the separator of the vault path', () async {
    final windows = _WindowsWorkspace({
      ...ws.files,
      copyNames['Syncthing']!: mainContent,
    });

    final result = await repositoryOver(windows).loadAll();

    expect(
      result.copies.single.location,
      r'C:\Users\me\Budget\' + copyNames['Syncthing']!,
    );
  });

  test('a lone conflict side file loads as the period', () async {
    ws.files
      ..clear()
      ..[sideName] = mainContent;

    final result = await repositoryOver(ws).loadAll();

    expect(result.periods.single.id, 'p1');
    expect(result.copies, isEmpty);
  });

  test(
    'a copy says whether it holds the same data, and when each changed',
    () async {
      final repo = repositoryOver(ws);
      final loaded = (await repo.loadAllPeriods()).single;
      final newer = withExpense(
        loaded,
        'e1',
        at: DateTime(2026, 12, 24, 14, 5),
      );
      await repositoryOver(MemoryWorkspace(files: ws.files)).savePeriod(newer);
      final changed = ws.files['2026-12-december.yaml']!;
      ws.files['2026-12-december (1).yaml'] = mainContent;
      ws.files['2026-12-december (2).yaml'] = changed;

      final copies = (await repositoryOver(ws).loadAll()).copies;

      expect(copies.map((c) => c.fileName), [
        '2026-12-december (1).yaml',
        '2026-12-december (2).yaml',
      ]);
      expect(copies.first.sameAsMain, isFalse);
      expect(copies.first.copyLastModified, DateTime(2026, 12, 24, 9));
      expect(copies.first.mainLastModified, DateTime(2026, 12, 24, 14, 5));
      expect(copies.last.sameAsMain, isTrue);
      expect(copies.first.periodName, 'December');
      expect(copies.first.location, 'in-memory/2026-12-december (1).yaml');
    },
  );

  test('a copy that does not read as a period is a load failure', () async {
    ws.files['2026-12-december (1).yaml'] = 'id: p1\nname: [broken';

    final result = await repositoryOver(ws).loadAll();

    expect(result.copies, isEmpty);
    expect(result.failures.single.fileName, '2026-12-december (1).yaml');
  });

  test('saves go to the main file, never to a copy', () async {
    ws.files['2026-12-december (1).yaml'] = mainContent;
    final repo = repositoryOver(ws);
    final loaded = (await repo.loadAllPeriods()).single;

    await repo.savePeriod(withExpense(loaded, 'e1'));

    expect(ws.files['2026-12-december (1).yaml'], mainContent);
    expect(ws.files['2026-12-december.yaml'], isNot(mainContent));
  });

  test('loads requested together read the vault once', () async {
    final counting = _CountingWorkspace(Map.of(ws.files));
    final repo = repositoryOver(counting);

    final results = await Future.wait([
      repo.loadAll(),
      repo.loadAll(),
      repo.loadAll(),
    ]);

    expect(counting.reads['2026-12-december.yaml'], 1);
    expect(identical(results[0], results[2]), isTrue);
  });
}

class _ReversedWorkspace extends MemoryWorkspace {
  _ReversedWorkspace(Map<String, String> files) : super(files: files);

  @override
  Future<List<String>> listFiles() async =>
      (await super.listFiles()).reversed.toList();
}

class _CountingWorkspace extends MemoryWorkspace {
  _CountingWorkspace(Map<String, String> files) : super(files: files);

  final reads = <String, int>{};

  @override
  Future<String> readString(String name) {
    reads[name] = (reads[name] ?? 0) + 1;
    return super.readString(name);
  }
}

/// A folder on Windows, as the person sees its path.
class _WindowsWorkspace extends MemoryWorkspace {
  _WindowsWorkspace(Map<String, String> files) : super(files: files);

  @override
  String get displayPath => r'C:\Users\me\Budget';
}
