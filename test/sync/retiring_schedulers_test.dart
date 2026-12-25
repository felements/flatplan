import 'dart:async';

import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flatplan/src/sync/conflict_policy.dart';
import 'package:flatplan/src/sync/retiring_schedulers.dart';
import 'package:flatplan/src/sync/sync_engine.dart';
import 'package:flatplan/src/sync/sync_journal.dart';
import 'package:flatplan/src/sync/sync_scheduler.dart';
import 'package:flutter_test/flutter_test.dart';

import 'in_memory_remote_store.dart';

void main() {
  late Map<String, String> files;
  late MemoryWorkspace app;
  late InMemoryRemoteStore remote;
  late SyncScheduler scheduler;
  late RetiringSchedulers retiring;

  setUp(() {
    files = {};
    final journal = SyncJournal();
    app = MemoryWorkspace(files: files, changeListener: journal);
    remote = InMemoryRemoteStore();
    scheduler = SyncScheduler(
      engine: SyncEngine(
        mirror: MemoryWorkspace(files: files),
        remote: remote,
        journal: journal,
        policy: periodConflictPolicy,
      ),
      onStatus: (_) {},
      idleDelay: const Duration(seconds: 30),
      switchTimeout: const Duration(milliseconds: 50),
    );
    journal.onDirty = scheduler.noteChange;
    retiring = RetiringSchedulers();
  });

  tearDown(() => scheduler.dispose());

  test('whenIdle completes at once for a vault with nothing retiring', () async {
    await retiring.whenIdle('r').timeout(const Duration(milliseconds: 100));
  });

  test('a retired scheduler flushes its pending changes', () async {
    await app.writeString('a.yaml', 'a');

    retiring.retire('r', scheduler);
    await retiring.whenIdle('r');

    expect((await remote.listTree()).keys, ['a.yaml']);
  });

  test('whenIdle waits for the push a retired scheduler is still running, '
      'past its flush timeout', () async {
    final gate = Completer<void>();
    remote.onListTree = () => gate.future;
    await app.writeString('a.yaml', 'a');

    retiring.retire('r', scheduler);
    var idle = false;
    final waiting = retiring.whenIdle('r').then((_) => idle = true);
    await Future<void>.delayed(const Duration(milliseconds: 150));

    expect(idle, isFalse);
    expect(await retiring.whenIdle('other').then((_) => true), isTrue);
    gate.complete();
    await waiting;
    expect((await remote.listTree()).keys, ['a.yaml']);
  });

  test('a retired scheduler starts no run after it is idle', () async {
    retiring.retire('r', scheduler);
    await retiring.whenIdle('r');
    final calls = remote.calls.length;

    await app.writeString('b.yaml', 'b');
    await scheduler.syncNow();

    expect(remote.calls.length, calls);
  });

  test(
    'whenIdle waits for work held for the vault, and only that vault',
    () async {
      final save = Completer<void>();
      retiring.hold('r', save.future);
      var idle = false;
      final waiting = retiring.whenIdle('r').then((_) => idle = true);
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(idle, isFalse);
      expect(await retiring.whenIdle('other').then((_) => true), isTrue);
      save.complete();
      await waiting;
      expect(idle, isTrue);
    },
  );

  test('held work that fails ends the wait without an error', () async {
    final save = Completer<void>();
    retiring.hold('r', save.future);
    final waiting = retiring.whenIdle('r');
    save.completeError(StateError('disk gone'));

    await expectLater(waiting, completes);
    await expectLater(retiring.whenIdle('r'), completes);
  });

  test('a retired scheduler pushes once the work it was told to wait for is '
      'over, so a save landing then goes out too', () async {
    final save = Completer<void>();
    retiring.retire('r', scheduler, after: save.future);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    // The last save lands in the mirror.
    await app.writeString('late.yaml', 'l');
    save.complete();
    await retiring.whenIdle('r');

    expect((await remote.listTree()).keys, contains('late.yaml'));
  });

  test(
    'a retired scheduler still pushes when the work it waited for failed',
    () async {
      await app.writeString('a.yaml', 'a');
      retiring.retire(
        'r',
        scheduler,
        after: Future.error(StateError('save failed')),
      );
      await retiring.whenIdle('r');

      expect((await remote.listTree()).keys, ['a.yaml']);
    },
  );
}
