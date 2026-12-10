import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flatplan/src/sync/conflict_policy.dart';
import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flatplan/src/sync/sync_engine.dart';
import 'package:flatplan/src/sync/sync_journal.dart';

/// One device syncing a remote vault, set up as in
/// `test/sync/gitea/gitea_engine_test.dart`: the app writes through a
/// journal-listened workspace, and the engine's mirror is an unlistened one
/// over the same [files].
class SyncDevice {
  /// What the conflict policy takes as now, so conflict copies have a known
  /// name.
  static final now = DateTime(2026, 9, 16, 14, 32);

  final Map<String, String> files = {};
  final SyncJournal journal = SyncJournal();
  late final MemoryWorkspace app = MemoryWorkspace(files: files, changeListener: journal);
  late final SyncEngine engine;

  SyncDevice(RemoteStore remote) {
    engine = SyncEngine(
      mirror: MemoryWorkspace(files: files),
      remote: remote,
      journal: journal,
      policy: ConflictPolicy(timestampOf: periodLastModified, derivedFiles: {'current_stats.md'}, now: () => now),
    );
  }
}

/// A period file the conflict policy can date.
String period(String lastModified, {String note = ''}) => 'id: p1\nlast_modified: $lastModified\nnote: $note\n';
