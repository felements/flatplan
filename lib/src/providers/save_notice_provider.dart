import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../storage/period_repository.dart';
import '../storage/period_save_problem.dart';
import 'open_vault_provider.dart';
import 'repository_provider.dart';

part 'save_notice_provider.g.dart';

/// What the open vault's repository reports as it saves: `AppShell` says a
/// conflict, a failed save and a vault that does not answer there and then,
/// since an edit the person just made may leave the screen or not reach the
/// disk.
@riverpod
Stream<PeriodRepositoryEvent> saveNotice(Ref ref) async* {
  final repo = await ref.watch(periodRepositoryProvider.future);
  yield* repo.events;
}

/// Periods whose edits are not on disk yet, with why: the edits the
/// repository holds after a failed save, or, while the vault cannot be
/// opened, the edits kept from an earlier session. One entry per period.
@riverpod
Future<List<PeriodSaveFailed>> unsavedEdits(Ref ref) async {
  final PeriodRepository repo;
  try {
    repo = await ref.watch(periodRepositoryProvider.future);
  } on VaultUnavailable {
    final open = await ref.watch(openVaultProvider.future);
    final kept = await open.notes?.unsavedEdits() ?? const {};
    return _onePerPeriod([
      for (final edit in kept.values)
        PeriodSaveFailed(
          periodId: edit.period.id,
          periodName: edit.period.name,
          problem: const PeriodSaveVaultUnavailable(),
        ),
    ]);
  }
  final events = repo.events.listen((event) {
    if (event is PeriodUnsavedChanged) ref.invalidateSelf();
  });
  ref.onDispose(events.cancel);
  return _onePerPeriod(repo.unsaved);
}

List<PeriodSaveFailed> _onePerPeriod(List<PeriodSaveFailed> entries) {
  final seen = <String>{};
  return [
    for (final entry in entries)
      if (seen.add(entry.periodId)) entry,
  ];
}
