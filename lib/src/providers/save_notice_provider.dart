import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../storage/period_repository.dart';
import '../storage/period_save_problem.dart';
import 'open_vault_provider.dart';
import 'repository_provider.dart';

part 'save_notice_provider.g.dart';

/// What the vault's repositories report as they save: `AppShell` says a
/// conflict, a failed save and a vault that does not answer there and then,
/// since an edit the person just made may leave the screen or not reach the
/// disk.
///
/// Each repository is followed until its events end, at the close of its
/// disposal: the save it makes on the way out (a vault switched within the
/// debounce) may meet another version, and that is said too.
///
/// A failed save is said once until its period saves: when a vault is
/// opened again, the closing repository and the live one, which adopts the
/// edit, each report the same failure.
@Riverpod(keepAlive: true)
Stream<PeriodRepositoryEvent> saveNotice(Ref ref) {
  final notices = StreamController<PeriodRepositoryEvent>();
  final followed = <PeriodRepository, StreamSubscription<void>>{};
  final failing = <String, PeriodSaveProblem>{};
  void forward(PeriodRepositoryEvent event) {
    switch (event) {
      case PeriodSaveFailed(:final periodId, :final problem):
        if (failing[periodId] == problem) return;
        failing[periodId] = problem;
      case PeriodSaved(:final periodId):
        failing.remove(periodId);
      default:
    }
    notices.add(event);
  }

  ref.listen(periodRepositoryProvider, (_, next) {
    final repo = next.value;
    if (repo == null || followed.containsKey(repo)) return;
    followed[repo] = repo.events.listen(
      forward,
      onDone: () => followed.remove(repo),
    );
  }, fireImmediately: true);
  ref.onDispose(() {
    for (final subscription in followed.values) {
      unawaited(subscription.cancel());
    }
    unawaited(notices.close());
  });
  return notices.stream;
}

/// Periods whose edits are not on disk yet, with why: the edits the
/// repository holds after a failed save, or, while the vault cannot be
/// opened, the edits kept from an earlier session. One entry per period.
@riverpod
Future<List<PeriodSaveFailed>> unsavedEdits(Ref ref) async {
  // Registered before the first await: a build replaced while it waits
  // must not leave its subscription behind. A flag, not `ref.mounted`,
  // which stays true from the invalidation until the rebuild runs.
  var superseded = false;
  StreamSubscription<PeriodRepositoryEvent>? events;
  ref.onDispose(() {
    superseded = true;
    events?.cancel();
  });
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
  if (superseded) return const [];
  events = repo.events.listen((event) {
    if (event is PeriodUnsavedChanged) ref.invalidateSelf();
  });
  return _onePerPeriod(repo.unsaved);
}

List<PeriodSaveFailed> _onePerPeriod(List<PeriodSaveFailed> entries) {
  final seen = <String>{};
  return [
    for (final entry in entries)
      if (seen.add(entry.periodId)) entry,
  ];
}
