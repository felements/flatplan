import 'dart:async';

import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/providers/open_vault_provider.dart';
import 'package:flatplan/src/providers/repository_provider.dart';
import 'package:flatplan/src/providers/vaults_provider.dart';
import 'package:flatplan/src/storage/app_paths.dart';
import 'package:flatplan/src/storage/period_lineage.dart';
import 'package:flatplan/src/storage/vault_resolver.dart';
import 'package:flatplan/src/storage/vault_secrets.dart';
import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flatplan/src/sync/sync_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../support/fake_vaults.dart';

final _vault = Vault(
  id: 'v',
  name: 'Home',
  location: const VaultLocation.local(path: '/home'),
  createdAt: DateTime.utc(2026, 1, 1),
);

/// A fresh value per use: a period value remembers which file it was
/// written to, and every in-memory workspace reads as the same place.
Period _december() => Period(
  id: 'p1',
  name: 'December',
  startDate: DateTime(2026, 12, 1),
  baseCurrency: 'EUR',
  lastModified: DateTime(2026, 12, 24, 9),
);

/// A vault folder whose writes wait for [gate] once [hold] is set, as a
/// slow disk or share does.
class _HeldWorkspace extends MemoryWorkspace {
  bool hold = false;
  final gate = Completer<void>();

  Future<void> _wait() => hold ? gate.future : Future.value();

  @override
  Future<bool> writeStringIf(
    String name,
    String content, {
    required String? expected,
  }) async {
    await _wait();
    return super.writeStringIf(name, content, expected: expected);
  }

  @override
  Future<void> writeString(String name, String content) async {
    await _wait();
    return super.writeString(name, content);
  }
}

/// Opens every vault on [workspace] and counts the openings.
class _CountingResolver extends VaultResolver {
  _CountingResolver(this.workspace)
    : super(
        paths: AppPaths(appSupportDir: '/nowhere'),
        remoteStores: RemoteStoreRegistry(),
        secrets: MemoryVaultSecrets(),
        useBookmarks: false,
      );

  final VaultWorkspace workspace;
  var opens = 0;

  @override
  Future<OpenVault> open(
    Vault vault, {
    void Function(SyncStatus)? onStatus,
    void Function(Set<String> names)? onMirrorChanged,
  }) async {
    opens++;
    return OpenVault(vault: vault, workspace: workspace);
  }
}

void main() {
  test("opening the vault again waits for the closing repository's last "
      'save', () async {
    final workspace = _HeldWorkspace();
    final resolver = _CountingResolver(workspace);
    final vaults = FakeVaults(
      VaultRegistry(vaults: [_vault], lastSelectedVaultId: _vault.id),
    );
    final container = ProviderContainer(
      overrides: [
        vaultsProvider.overrideWith(() => vaults),
        vaultResolverProvider.overrideWith((ref) async => resolver),
      ],
    );
    addTearDown(container.dispose);
    final keep = container.listen(periodRepositoryProvider, (_, _) {});
    addTearDown(keep.close);

    final repo = await container.read(periodRepositoryProvider.future);
    await repo.savePeriod(_december());
    final period = (await repo.loadAllPeriods()).single;
    workspace.hold = true;
    repo.saveLater(markEdited(period, period.copyWith(baseCurrency: 'CZK')));

    // A registry change opens the same vault again. The vault is read
    // first, as a view watching it does, before anything reads the
    // repository again.
    await vaults.updateVault(_vault.copyWith(name: 'Home again'));
    final opening = container.read(openVaultProvider.future);
    var reopenedDone = false;
    unawaited(opening.then((_) => reopenedDone = true));
    await Future<void>.delayed(const Duration(milliseconds: 100));

    expect(
      resolver.opens,
      1,
      reason: 'the vault opened again while its last save was still running',
    );
    expect(reopenedDone, isFalse);

    workspace.gate.complete();
    await opening;
    final next = await container.read(periodRepositoryProvider.future);
    expect(resolver.opens, 2);
    expect(identical(next, repo), isFalse);
    expect(
      (await next.loadAllPeriods()).single.baseCurrency,
      'CZK',
      reason: 'the closing repository saved the waiting edit',
    );
  });
}
