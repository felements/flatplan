import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../storage/period_repository.dart';
import '../storage/vault_change_monitor.dart';
import '../storage/vault_workspace.dart';
import 'all_periods_provider.dart';
import 'open_vault_provider.dart';
import 'period_reload.dart';
import 'repository_provider.dart';

part 'vault_change_monitor_provider.g.dart';

/// Watches the open vault for period files changed outside the app and reads
/// the periods again when some did, or when the folder went away or came
/// back. A remote vault gets no folder hints: its mirror changes only by the
/// app and the sync engine, which reports its own changes.
///
/// `SyncLifecycleBridge` keeps it alive and calls [VaultChangeMonitor.checkNow]
/// when the window regains focus.
@riverpod
Future<VaultChangeMonitor> vaultChangeMonitor(Ref ref) async {
  final open = await ref.watch(openVaultProvider.future);
  final repo = await ref.watch(periodRepositoryProvider.future);
  final workspace = open.workspace;
  final monitor = VaultChangeMonitor(
    repository: repo,
    hints: open.scheduler == null && workspace != null ? workspace.watch : null,
    onChanged: (_) => reloadPeriods(ref.invalidate),
    onFolderGone: () => reloadPeriods(ref.invalidate),
  );
  ref.onDispose(monitor.dispose);

  // A load that found the folder missing or emptied (at startup, say) shows
  // the vault as unavailable; the monitor then checks until it is back.
  ref.listen(periodLoadResultProvider, (_, next) {
    if (next.error case WorkspaceFolderMissing() || VaultFolderEmptied()) {
      monitor.noteFolderGone();
    }
  }, fireImmediately: true);
  return monitor;
}
