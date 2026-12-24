import 'dart:async';
import 'dart:io' show FileSystemException;

import 'package:flatplan/src/storage/period_repository.dart';
import 'package:flatplan/src/storage/vault_notes.dart';
import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flutter_test/flutter_test.dart';

import 'period_fixtures.dart';

/// Refuses writes while [failWrites] is set, as a read-only folder does, and
/// holds them while [hold] is set, as a slow share does.
class _SlowShare extends MemoryWorkspace {
  _SlowShare({super.files});

  bool failWrites = false;
  Completer<void>? hold;

  @override
  Future<bool> writeStringIf(
    String name,
    String content, {
    required String? expected,
  }) async {
    await hold?.future;
    if (failWrites) throw const FileSystemException('Permission denied');
    return super.writeStringIf(name, content, expected: expected);
  }
}

void main() {
  late Map<String, String> files;
  late _SlowShare share;
  late VaultNotes notes;

  PeriodRepository make() => PeriodRepository(
    workspace: share,
    policy: testPolicy,
    notes: notes,
    rereadDelay: const Duration(milliseconds: 1),
    retryDelay: (_) => const Duration(hours: 1),
  );

  setUp(() async {
    files = {};
    share = _SlowShare(files: files);
    notes = VaultNotes(MemoryWorkspace());
    await repositoryOver(share).savePeriod(december(categories: [food()]));
  });

  test('an edit reaching a closing repository is neither merged into a kept '
      'edit the live one saves, nor lost', () async {
    // An edit the share refused is kept; then the vault is opened again (a
    // rename in the registry) while the share is slow, and still refusing.
    final old = make();
    final loaded = (await old.loadAllPeriods()).single;
    final x = withExpense(loaded, 'x');
    share.failWrites = true;
    await old.saveLater(x, delay: Duration.zero);
    expect(await notes.unsavedEdits(), hasLength(1));
    share.hold = Completer<void>();
    final closing = old.dispose(
      flushTimeout: const Duration(milliseconds: 100),
    );
    final live = make();
    final liveLoad = live.loadAll().then((_) {}, onError: (Object _) {});
    await Future<void>.delayed(const Duration(milliseconds: 20));

    // The screen still holds the old repository and edits on.
    final y = withExpense(x, 'y');
    unawaited(old.saveLater(y));
    await Future<void>.delayed(const Duration(milliseconds: 200));
    share.hold!.complete();
    share.hold = null;
    await closing;
    await liveLoad;

    // The share takes writes again; the live repository saves what it holds.
    share.failWrites = false;
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await live.flushPending();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await live.flushPending();

    final onDisk = await periodsOnDisk(share);
    final kept = await notes.unsavedEdits();
    final everywhere = [
      for (final period in onDisk.values) ...expenseIds(period),
      for (final edit in kept.values) ...expenseIds(edit.period),
    ];
    expect(everywhere, contains('y'));
    expect(expenseIds(onDisk['2026-12-december.yaml']!), ['x', 'y']);
    expect(kept, isEmpty);
  });

  test('an edit made after the close from an edit still waiting is saved '
      'on top of it, with no side file', () async {
    final old = make();
    final loaded = (await old.loadAllPeriods()).single;
    final x = withExpense(loaded, 'x');
    unawaited(old.saveLater(x, delay: const Duration(hours: 1)));
    share.hold = Completer<void>();
    final closing = old.dispose(flushTimeout: const Duration(milliseconds: 50));
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await old.saveLater(withExpense(x, 'y'));

    share.hold!.complete();
    share.hold = null;
    await closing;
    final live = make();
    await live.loadAll();
    await live.flushPending();

    expect(files.keys.where((f) => f.contains('.conflict-')), isEmpty);
    final onDisk = await periodsOnDisk(share);
    expect(expenseIds(onDisk.values.single), ['x', 'y']);
  });

  test(
    'a closing repository waits for its kept edits to be forgotten',
    () async {
      final area = _SlowDeleteWorkspace();
      notes = VaultNotes(area);
      final old = make();
      final loaded = (await old.loadAllPeriods()).single;
      unawaited(
        old.saveLater(
          withExpense(loaded, 'x'),
          delay: const Duration(hours: 1),
        ),
      );
      await old.keepWaitingEdits();
      expect(
        area.files.keys.where((k) => k.startsWith('unsaved-')),
        hasLength(1),
      );

      await old.dispose();

      expect(area.files.keys.where((k) => k.startsWith('unsaved-')), isEmpty);
    },
  );

  test('edits waiting behind a failing one are kept too', () async {
    final repo = make();
    final loaded = (await repo.loadAllPeriods()).single;
    share.failWrites = true;
    unawaited(
      repo.saveLater(withExpense(loaded, 'a'), delay: const Duration(hours: 1)),
    );
    // Not made from the first: it waits behind it.
    await expectLater(
      repo.savePeriod(withExpense(loaded, 'b')),
      throwsA(isA<FileSystemException>()),
    );

    final kept = await notes.unsavedEdits();
    expect(
      [for (final edit in kept.values) ...expenseIds(edit.period)]..sort(),
      ['a', 'b'],
    );
  });

  test(
    'a vault call still hanging after the close keeps nothing again',
    () async {
      final old = PeriodRepository(
        workspace: share,
        policy: testPolicy,
        notes: notes,
        slowTask: const Duration(milliseconds: 100),
        retryDelay: (_) => const Duration(hours: 1),
      );
      final loaded = (await old.loadAllPeriods()).single;
      unawaited(
        old.saveLater(
          withExpense(loaded, 'x'),
          delay: const Duration(hours: 1),
        ),
      );
      share.hold = Completer<void>();
      await old.dispose(flushTimeout: const Duration(milliseconds: 20));

      // A live repository over the same folder, answering at once, saves the
      // kept edit and forgets it.
      final live = PeriodRepository(
        workspace: MemoryWorkspace(files: files),
        policy: testPolicy,
        notes: notes,
      );
      final shown = (await live.loadAllPeriods()).single;
      expect(await notes.unsavedEdits(), isEmpty);
      // The person goes on editing there.
      await live.savePeriod(withExpense(shown, 'y'));

      // The old call's watchdog runs out meanwhile: the edit it would keep
      // again is older than the file and would come back as a conflict.
      await Future<void>.delayed(const Duration(milliseconds: 200));
      await live.flushPending();
      expect(await notes.unsavedEdits(), isEmpty);
      expect(files.keys.where((f) => f.contains('.conflict-')), isEmpty);
      share.hold!.complete();
      share.hold = null;
    },
  );
}

/// Deletes a moment late, as a slow disk does.
class _SlowDeleteWorkspace extends MemoryWorkspace {
  @override
  Future<void> delete(String name) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await super.delete(name);
  }
}
