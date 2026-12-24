import '../storage/app_paths.dart';
import '../storage/vault_workspace.dart';
import 'sync_journal.dart';
import 'sync_scheduler.dart';

/// Makes the next sync of vault [vaultId] start from scratch: the baseline
/// is cleared and every mirror file is marked dirty. That pull then deletes
/// nothing from the mirror (no name is in the baseline) and compares every
/// file by content: equal files are adopted, differing ones keep both
/// versions, and files on one side only are copied to the other.
///
/// Used before a vault is pointed at a folder whose history the journal
/// does not describe. Run it before the vault's settings change: settings
/// for the new folder with the old baseline would let an empty folder
/// delete the mirror.
///
/// [openScheduler] is the scheduler of the vault when it is open: its
/// journal is reset in memory, under the engine's lock, so the engine never
/// saves the old baseline back. Otherwise `sync.json` is reset on disk.
Future<void> restartSyncFromScratch({
  required String vaultId,
  required AppPaths paths,
  SyncScheduler? openScheduler,
}) async {
  if (openScheduler != null) {
    final engine = openScheduler.engine;
    await engine.lock.synchronized(() => _reset(engine.journal, engine.mirror));
    return;
  }
  final journal = await SyncJournal.load(paths.journalFor(vaultId));
  await _reset(journal, DirectoryWorkspace(paths.mirrorFor(vaultId)));
}

Future<void> _reset(SyncJournal journal, VaultWorkspace mirror) async {
  journal.baseline.clear();
  journal.dirty.addAll(await mirror.listFiles());
  await journal.save();
}
