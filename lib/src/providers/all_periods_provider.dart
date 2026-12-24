import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/models.dart';
import '../storage/period_repository.dart';
import 'repository_provider.dart';

part 'all_periods_provider.g.dart';

/// Reads every period file once, keeping the periods that loaded, the files
/// that could not be read and the copies of a period.
///
/// Reads again after every save, every save conflict and every save that
/// failed, so the list follows edits made on any screen, even one closed
/// since; an edit not saved yet stays in it in place of its file's version.
@Riverpod(retry: retryUnlessVaultUnavailable)
Future<PeriodLoadResult> periodLoadResult(Ref ref) async {
  final repo = await ref.watch(periodRepositoryProvider.future);
  final events = repo.events.listen((event) {
    if (event is PeriodSaved ||
        event is PeriodSaveConflict ||
        event is PeriodSaveFailed) {
      ref.invalidateSelf();
    }
  });
  ref.onDispose(events.cancel);
  return repo.loadAll();
}

/// Provides all stored periods sorted descending by start date.
@Riverpod(retry: retryUnlessVaultUnavailable)
Future<List<Period>> allPeriods(Ref ref) async {
  final result = await ref.watch(periodLoadResultProvider.future);
  final periods = [...result.periods];
  periods.sort((a, b) => b.startDate.compareTo(a.startDate));
  return periods;
}

/// Period files that could not be read, for surfacing in the UI.
@Riverpod(retry: retryUnlessVaultUnavailable)
Future<List<PeriodLoadFailure>> periodLoadFailures(Ref ref) async {
  final result = await ref.watch(periodLoadResultProvider.future);
  return result.failures;
}

/// Second files of a period in the vault, for surfacing in the UI.
@Riverpod(retry: retryUnlessVaultUnavailable)
Future<List<PeriodCopy>> periodCopies(Ref ref) async {
  final result = await ref.watch(periodLoadResultProvider.future);
  return result.copies;
}
