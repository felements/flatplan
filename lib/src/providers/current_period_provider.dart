import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../logic/period_extensions.dart';
import '../models/models.dart';
import '../storage/period_repository.dart';
import 'all_periods_provider.dart';
import 'repository_provider.dart';

part 'current_period_provider.g.dart';

/// The period the dashboard opens on: the one whose dates contain today,
/// else the latest.
///
/// Edits go through `periodProvider(id)`; this provider reads again after a
/// debounced save, the save of an edit taken over from an earlier
/// repository, a save conflict and a save that failed, so it shows them (an
/// edit not saved yet in place of its file's version).
@Riverpod(retry: retryUnlessVaultUnavailable)
class CurrentPeriod extends _$CurrentPeriod {
  @override
  FutureOr<Period?> build() async {
    // Registered before the first await: a build replaced while it waits
    // must not leave its subscription behind.
    var superseded = false;
    StreamSubscription<PeriodRepositoryEvent>? events;
    ref.onDispose(() {
      superseded = true;
      events?.cancel();
    });
    final repo = await ref.watch(periodRepositoryProvider.future);
    if (superseded) return null;
    events = repo.events.listen((event) {
      if ((event is PeriodSaved && (event.debounced || event.adopted)) ||
          event is PeriodSaveConflict ||
          event is PeriodSaveFailed) {
        ref.invalidateSelf();
      }
    });
    final periods = await repo.loadAllPeriods();

    if (periods.isEmpty) {
      return null; // Open setup or empty state
    }

    // Find the period whose date range contains today.
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    for (final period in periods) {
      final start = DateTime(
        period.startDate.year,
        period.startDate.month,
        period.startDate.day,
      );
      final end = effectiveEndDate(period, periods);
      final endDay = DateTime(end.year, end.month, end.day);

      if (!today.isBefore(start) && !today.isAfter(endDay)) {
        return period;
      }
    }

    // Fallback: no period spans today — pick the latest by start date.
    periods.sort((a, b) => b.startDate.compareTo(a.startDate));
    return periods.first;
  }

  /// Sets a brand-new period (e.g. first period on cold start) and
  /// persists it immediately without debouncing.
  ///
  /// Throws [VaultUnavailable], showing nothing, when the vault cannot be
  /// opened; throws the save's error when the vault does not take it, and
  /// the repository then keeps the period and saves it when it can.
  Future<void> setPeriod(Period newPeriod) async {
    // The repository first: with none, nothing would hold the period, and
    // showing it would hide why.
    final repo = await ref.read(periodRepositoryProvider.future);
    state = AsyncData(newPeriod);
    await repo.savePeriod(newPeriod);
    // Invalidate the underlying disk read, not the derived allPeriodsProvider:
    // the dashboard's load warning banner holds periodLoadResultProvider
    // alive, so invalidating the derived provider alone would replay the
    // cached, pre-save result.
    ref.invalidate(periodLoadResultProvider);
  }
}
