import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/providers/open_vault_provider.dart';
import 'package:flatplan/src/providers/period_reload.dart';
import 'package:flatplan/src/providers/repository_provider.dart';
import 'package:flatplan/src/providers/vaults_provider.dart';
import 'package:flatplan/src/storage/period_lineage.dart';
import 'package:flatplan/src/storage/period_repository.dart';
import 'package:flatplan/src/storage/vault_resolver.dart';
import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flatplan/src/views/dashboard_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/localized_app.dart';
import 'support/fake_vaults.dart';

final _vault = Vault(
  id: 'v',
  name: 'Home',
  location: const VaultLocation.local(path: '/media/usb/budget'),
  createdAt: DateTime.utc(2026, 1, 1),
);

Period _period() {
  final start = DateTime.now().subtract(const Duration(days: 5));
  return Period(
    id: 'p1',
    name: 'This Month',
    startDate: DateTime(start.year, start.month, start.day),
    baseCurrency: 'EUR',
    lastModified: DateTime(2026, 1, 1),
  );
}

/// A user-picked folder whose writes can be refused, as a full disk does.
class _Folder extends MemoryWorkspace {
  bool failWrites = false;

  @override
  Future<void> writeString(String name, String content) => failWrites
      ? Future.error(StateError('disk full'))
      : super.writeString(name, content);

  @override
  Future<bool> writeStringIf(
    String name,
    String content, {
    required String? expected,
  }) => failWrites
      ? Future.error(StateError('disk full'))
      : super.writeStringIf(name, content, expected: expected);
}

/// Lets the in-memory loads finish and the frame settle; the dashboard's
/// clock never lets `pumpAndSettle` end.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  late _Folder folder;
  late PeriodRepository repo;
  late ProviderContainer container;

  Future<void> pumpDashboard(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1600, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    folder = _Folder();
    repo = PeriodRepository(workspace: folder, folderMayVanish: true);
    await tester.runAsync(() => repo.savePeriod(_period()));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          vaultsProvider.overrideWith(
            () => FakeVaults(
              VaultRegistry(lastSelectedVaultId: 'v', vaults: [_vault]),
            ),
          ),
          openVaultProvider.overrideWith(
            (ref) async => OpenVault(vault: _vault, workspace: folder),
          ),
          periodRepositoryProvider.overrideWith((ref) => repo),
        ],
        child: localizedApp(const DashboardView()),
      ),
    );
    await _settle(tester);
    container = ProviderScope.containerOf(
      tester.element(find.byType(DashboardView)),
    );
  }

  /// The share is unmounted: every period file vanishes at once.
  Future<void> emptyTheFolder(WidgetTester tester) async {
    folder.files.clear();
    reloadPeriods(container.invalidate);
    await _settle(tester);
  }

  testWidgets('a folder that lost its period files is unavailable', (
    tester,
  ) async {
    await pumpDashboard(tester);
    expect(find.text('This Month'), findsWidgets);

    await emptyTheFolder(tester);

    expect(find.text('Vault unavailable'), findsOne);
    expect(
      find.text(
        'The vault folder "in-memory" has no period files any more. If it is '
        'on a disk or a network share, connect it again.',
      ),
      findsOne,
    );
    expect(find.text('Check again'), findsOne);
    expect(find.text('Use this folder as it is'), findsOne);
    expect(find.text('Open vault settings'), findsOne);
    // Nothing was written into the empty folder.
    expect(folder.files, isEmpty);
  });

  testWidgets('"Check again" shows the vault once the files are back', (
    tester,
  ) async {
    await pumpDashboard(tester);
    final files = Map.of(folder.files);
    await emptyTheFolder(tester);

    folder.files.addAll(files);
    await tester.tap(find.text('Check again'));
    await _settle(tester);

    expect(find.text('Vault unavailable'), findsNothing);
    expect(find.text('This Month'), findsWidgets);
  });

  testWidgets('a folder emptied on purpose can be used as it is', (
    tester,
  ) async {
    await pumpDashboard(tester);
    await emptyTheFolder(tester);

    await tester.tap(find.text('Use this folder as it is'));
    await _settle(tester);

    expect(find.text('Vault unavailable'), findsNothing);
    expect(find.text('Welcome to FlatPlan'), findsOne);
    expect(find.text('Create first period'), findsOne);
  });

  testWidgets('unsaved edits are listed, the unavailable view included', (
    tester,
  ) async {
    await pumpDashboard(tester);
    folder.failWrites = true;
    await tester.runAsync(() async {
      final period = (await repo.loadAllPeriods()).single;
      final edited = markEdited(period, period.copyWith(baseCurrency: 'CZK'));
      await repo.savePeriod(edited).then((_) {}, onError: (_) {});
    });
    await _settle(tester);

    const unsaved =
        'Changes to "This Month" are not saved yet: Bad state: disk full. '
        'FlatPlan keeps these changes and saves them when it can.';
    expect(find.text(unsaved), findsOne);

    await emptyTheFolder(tester);
    expect(find.text('Vault unavailable'), findsOne);
    expect(find.text(unsaved), findsOne);

    await tester.runAsync(repo.dispose);
  });

  testWidgets('a copy of a period file is announced', (tester) async {
    await pumpDashboard(tester);
    final file = repo.filenameForPeriod('p1')!;
    folder.files[file.replaceFirst('.yaml', ' (1).yaml')] = folder.files[file]!;
    reloadPeriods(container.invalidate);
    await _settle(tester);

    expect(find.text('1 copy of a period file is in the vault'), findsOne);
    expect(find.text('View copies'), findsOne);

    // Not while the vault cannot be read: the copy may be gone with it.
    await emptyTheFolder(tester);
    expect(find.text('1 copy of a period file is in the vault'), findsNothing);
  });
}
