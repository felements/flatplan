import 'sync_problem.dart';

enum SyncState { idle, syncing, offline, error }

/// What the switcher and Settings show for the open remote vault.
class SyncStatus {
  final SyncState state;
  final int dirtyCount;
  final DateTime? lastPullAt;
  final DateTime? lastPushAt;
  final SyncProblem? lastProblem;

  /// True when the last failure needs the user (rejected token, untrusted
  /// certificate). The dashboard shows a bar with a way to the vault's
  /// settings; the switcher says "Needs attention".
  final bool needsAttention;

  const SyncStatus({
    required this.state,
    required this.dirtyCount,
    this.lastPullAt,
    this.lastPushAt,
    this.lastProblem,
    this.needsAttention = false,
  });

  /// The later of the last pull and the last push, null when it never synced.
  DateTime? get lastSyncAt {
    final pull = lastPullAt;
    final push = lastPushAt;
    if (pull == null) return push;
    if (push == null) return pull;
    return pull.isAfter(push) ? pull : push;
  }
}
