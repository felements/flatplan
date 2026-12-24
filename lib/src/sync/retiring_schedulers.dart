import 'sync_scheduler.dart';

/// The schedulers of vaults that are no longer open but may still be
/// syncing, by vault id: a vault switch or any registry change hands the
/// outgoing scheduler here, which flushes it, disposes it, and keeps it
/// reachable until its last run is over.
///
/// That run reads the vault's mirror and saves its journal. Removing the
/// vault (which deletes the mirror), resetting its journal on disk, and
/// opening the vault again (a second engine on the same mirror) all wait
/// for [whenIdle] first: a mirror deleted under a running push reads as
/// deleted files and pushes those deletions, and a journal saved after a
/// reset brings the old baseline back.
class RetiringSchedulers {
  final Map<String, Set<Future<void>>> _pending = {};

  /// [scheduler] has left the open vault [vaultId]: pushes what is pending
  /// (best effort, as before a switch), disposes it, and keeps it until it
  /// is idle.
  void retire(String vaultId, SyncScheduler scheduler) {
    final done = () async {
      try {
        await scheduler.flushBeforeSwitch();
      } finally {
        scheduler.dispose();
      }
      await scheduler.whenIdle();
    }();
    final pending = _pending.putIfAbsent(vaultId, () => {})..add(done);
    done.whenComplete(() {
      pending.remove(done);
      if (pending.isEmpty && identical(_pending[vaultId], pending)) _pending.remove(vaultId);
    });
  }

  /// Completes once every scheduler of [vaultId] handed to [retire] has
  /// finished its last run; at once when there is none.
  Future<void> whenIdle(String vaultId) async {
    while (true) {
      final pending = _pending[vaultId];
      if (pending == null || pending.isEmpty) return;
      await Future.wait(pending.toList());
    }
  }
}
