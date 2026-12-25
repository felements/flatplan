import 'dart:io';

import 'package:flatplan/src/storage/period_repository.dart';
import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flutter_test/flutter_test.dart';

import 'period_fixtures.dart';

/// Two devices sharing one folder through a sync client, as two app
/// instances over the same directory on disk.
void main() {
  late Directory folder;
  late DirectoryWorkspace onLaptop;
  late DirectoryWorkspace onDesktop;
  late PeriodRepository laptop;
  late PeriodRepository desktop;

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('flatplan-synced');
    onLaptop = DirectoryWorkspace(folder.path, createFolder: false);
    onDesktop = DirectoryWorkspace(folder.path, createFolder: false);
    laptop = repositoryOver(onLaptop, folderMayVanish: true);
    desktop = repositoryOver(onDesktop, folderMayVanish: true);
    await laptop.savePeriod(december(categories: [food()]));
  });

  tearDown(() async {
    await laptop.dispose();
    await desktop.dispose();
    await folder.delete(recursive: true);
  });

  List<String> filesOnDisk() =>
      folder.listSync().map((e) => e.uri.pathSegments.last).toList()..sort();

  test('edits made on both devices from one version both survive', () async {
    final onLaptopScreen = (await laptop.loadAllPeriods()).single;
    final onDesktopScreen = (await desktop.loadAllPeriods()).single;

    await laptop.savePeriod(
      withExpense(onLaptopScreen, 'coffee', at: DateTime(2026, 12, 24, 10)),
    );
    final conflict = await desktop.savePeriod(
      withExpense(onDesktopScreen, 'bread', at: DateTime(2026, 12, 24, 11)),
    );

    // The desktop's edit is newer: it keeps the file, the laptop's goes to
    // a side file. Nothing is lost and nothing is merged.
    expect(conflict!.kind, ConflictKind.keptMine);
    expect(filesOnDisk(), [sideName, '2026-12-december.yaml']);
    final onDisk = await periodsOnDisk(onLaptop);
    expect(expenseIds(onDisk['2026-12-december.yaml']!), ['bread']);
    expect(expenseIds(onDisk[sideName]!), ['coffee']);

    // Both devices now see one period with one copy.
    final seen = await laptop.loadAll();
    expect(seen.periods.single.id, 'p1');
    expect(seen.copies.single.fileName, sideName);
  });

  test('the other device notices the change and nothing of its own', () async {
    await desktop.loadAll();
    final onLaptopScreen = (await laptop.loadAllPeriods()).single;

    await laptop.savePeriod(withExpense(onLaptopScreen, 'coffee'));

    expect(await desktop.changedFiles(), {'2026-12-december.yaml'});
    expect(await laptop.changedFiles(), isEmpty);
  });

  test('a copy made by the sync client is a copy, not a second period', () async {
    await File(
      '${folder.path}/2026-12-december.sync-conflict-20261224-101500-ABCDEF.yaml',
    ).writeAsString(await onLaptop.readString('2026-12-december.yaml'));

    final seen = await desktop.loadAll();
    final onScreen = seen.periods.single;
    await desktop.savePeriod(withExpense(onScreen, 'bread'));

    expect(seen.copies.single.sameAsMain, isTrue);
    final onDisk = await periodsOnDisk(onLaptop);
    expect(expenseIds(onDisk['2026-12-december.yaml']!), ['bread']);
    expect(
      expenseIds(
        onDisk['2026-12-december.sync-conflict-20261224-101500-ABCDEF.yaml']!,
      ),
      isEmpty,
    );
  });

  test(
    'saves leave no temporary file, and a leftover one is not a period',
    () async {
      final onScreen = (await laptop.loadAllPeriods()).single;
      await laptop.savePeriod(withExpense(onScreen, 'coffee'));
      expect(filesOnDisk(), ['2026-12-december.yaml']);

      // A write cut short on another device, recent enough to be in progress.
      await File(
        '${folder.path}/.flatplan-20261224T1432000001~2026-12-december.yaml.tmp',
      ).writeAsString('categories: [');
      final seen = await desktop.loadAll();

      expect(seen.periods, hasLength(1));
      expect(seen.failures, isEmpty);
    },
  );

  test('a folder unmounted under the app is unavailable, not empty', () async {
    await desktop.loadAll();
    final mountPoint = '${folder.path}-mounted';
    await folder.rename(mountPoint);
    await Directory(folder.path).create();
    addTearDown(() => Directory(mountPoint).delete(recursive: true));

    await expectLater(desktop.loadAll(), throwsA(isA<VaultFolderEmptied>()));
    final onScreen = december(categories: [food()]);
    await expectLater(
      desktop.savePeriod(withExpense(onScreen, 'bread')),
      throwsA(isA<VaultFolderEmptied>()),
    );
    expect(filesOnDisk(), isEmpty);
  });
}
