import 'package:flatplan/src/sync/sync_status.dart';
import 'package:flutter_test/flutter_test.dart';

// The status line's text is checked in test/sync_texts_test.dart.
void main() {
  final now = DateTime(2026, 9, 16, 12, 0);

  test('lastSyncAt is the most recent of pull and push', () {
    final pulled = now.subtract(const Duration(minutes: 1));
    final pushed = now.subtract(const Duration(hours: 1));

    expect(
      SyncStatus(
        state: SyncState.idle,
        dirtyCount: 0,
        lastPullAt: pulled,
        lastPushAt: pushed,
      ).lastSyncAt,
      pulled,
    );
    expect(
      SyncStatus(
        state: SyncState.idle,
        dirtyCount: 0,
        lastPullAt: pushed,
        lastPushAt: pulled,
      ).lastSyncAt,
      pulled,
    );
    expect(
      SyncStatus(
        state: SyncState.idle,
        dirtyCount: 0,
        lastPushAt: pushed,
      ).lastSyncAt,
      pushed,
    );
    expect(
      SyncStatus(
        state: SyncState.idle,
        dirtyCount: 0,
        lastPullAt: pulled,
      ).lastSyncAt,
      pulled,
    );
    expect(
      const SyncStatus(state: SyncState.idle, dirtyCount: 0).lastSyncAt,
      isNull,
    );
  });

  test('needsAttention defaults to false and is carried', () {
    expect(
      const SyncStatus(state: SyncState.error, dirtyCount: 0).needsAttention,
      isFalse,
    );
    expect(
      const SyncStatus(
        state: SyncState.error,
        dirtyCount: 0,
        needsAttention: true,
      ).needsAttention,
      isTrue,
    );
  });
}
