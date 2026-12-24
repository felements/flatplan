import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/providers/all_periods_provider.dart';
import 'package:flatplan/src/providers/open_vault_provider.dart';
import 'package:flatplan/src/providers/period_notifier_provider.dart';
import 'package:flatplan/src/providers/repository_provider.dart';
import 'package:flatplan/src/providers/vault_change_monitor_provider.dart';
import 'package:flatplan/src/storage/period_repository.dart';
import 'package:flatplan/src/storage/period_yaml.dart';
import 'package:flatplan/src/storage/vault_resolver.dart';
import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// A fresh value per use: a period value remembers which file it was
/// written to, and every in-memory workspace reads as the same place.
Period _december() => Period(
  id: 'p1',
  name: 'December',
  startDate: DateTime(2026, 12, 1),
  baseCurrency: 'EUR',
  lastModified: DateTime(2026, 12, 24, 9),
);

final _vault = Vault(
  id: 'v',
  name: 'Home',
  location: const VaultLocation.local(path: '/home'),
  createdAt: DateTime.utc(2026, 1, 1),
);

/// Waits until [done] holds, for at most a few seconds: the monitor runs on
/// real timers.
Future<void> _until(bool Function() done) async {
  final deadline = DateTime.now().add(const Duration(seconds: 5));
  while (!done() && DateTime.now().isBefore(deadline)) {
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

void main() {
  late MemoryWorkspace ws;
  late PeriodRepository repo;
  late ProviderContainer container;

  Future<void> open({bool mayVanish = false, bool empty = false}) async {
    ws = MemoryWorkspace(mayVanish: mayVanish);
    repo = PeriodRepository(workspace: ws);
    await repo.savePeriod(_december());
    if (empty) {
      // Seen once, so an empty folder reads as an unmounted share.
      await repo.loadAll();
      ws.files.clear();
    }
    container = ProviderContainer(
      overrides: [
        openVaultProvider.overrideWith(
          (ref) async => OpenVault(vault: _vault, workspace: ws),
        ),
        periodRepositoryProvider.overrideWith((ref) => repo),
      ],
    );
    addTearDown(container.dispose);
  }

  test(
    'a period file changed outside the app is read again on screen',
    () async {
      await open();
      container.listen(periodProvider('p1'), (_, _) {});
      container.listen(vaultChangeMonitorProvider, (_, _) {});
      await container.read(periodProvider('p1').future);
      await container.read(vaultChangeMonitorProvider.future);

      ws.files[repo.filenameForPeriod('p1')!] = encodePeriodYaml(
        _december().copyWith(baseCurrency: 'CZK').toJson(),
      );
      ws.notifyChanged();
      await _until(
        () => container.read(periodProvider('p1')).value?.baseCurrency == 'CZK',
      );

      expect(container.read(periodProvider('p1')).value?.baseCurrency, 'CZK');
    },
  );

  test(
    'a load that found the folder emptied starts the check for its return',
    () async {
      await open(mayVanish: true, empty: true);
      container.listen(periodLoadResultProvider, (_, _) {});
      container.listen(vaultChangeMonitorProvider, (_, _) {});
      final monitor = await container.read(vaultChangeMonitorProvider.future);
      await _until(() => container.read(periodLoadResultProvider).hasError);

      expect(
        container.read(periodLoadResultProvider).error,
        isA<VaultFolderEmptied>(),
      );
      expect(monitor.folderGone, isTrue);
    },
  );
}
