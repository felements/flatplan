import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../logic/period_extensions.dart';
import '../logic/period_stats.dart';
import '../logic/period_stats_markdown.dart';
import '../storage/period_stats_writer.dart';
import 'ai_stats_settings_provider.dart';
import 'all_periods_provider.dart';
import 'current_period_provider.dart';
import 'period_stats_provider.dart';
import 'repository_provider.dart';

part 'current_period_stats_sync_provider.g.dart';

/// Keeps `current_stats.md` in the periods directory in sync with the
/// current period's data.
///
/// Purely reactive: every mutation path already funnels into
/// [currentPeriodProvider] / [periodStatsProvider] invalidation, so watching
/// them regenerates the file on any change — no explicit hook needed in the
/// mutation notifiers. Must be kept alive by a `ref.watch` at the app root.
///
/// Write/delete failures are swallowed: a stats-file problem must never
/// interrupt normal period editing.
@Riverpod(retry: retryUnlessVaultUnavailable)
Future<void> currentPeriodStatsSync(Ref ref) async {
  // A rebuild replaced this one (newer figures): it writes nothing. A flag,
  // not `ref.mounted`, which stays true from the invalidation until the
  // rebuild runs.
  var superseded = false;
  ref.onDispose(() => superseded = true);
  final repo = await ref.watch(periodRepositoryProvider.future);
  // On the repository's queue: a stats write never overlaps a save and ends
  // with the repository, before the vault is opened again.
  Future<void> withWriter(Future<void> Function(PeriodStatsWriter) task) => repo
      .runQueued((workspace) => task(PeriodStatsWriter(workspace: workspace)));

  final enabled = await ref.watch(aiStatsSettingsProvider.future);
  if (!enabled) {
    try {
      await withWriter((writer) => writer.deleteStatsFile());
    } catch (_) {}
    return;
  }

  final period = await ref.watch(currentPeriodProvider.future);
  final stats = await ref.watch(periodStatsProvider.future);
  if (period == null || stats == null) return;

  final allPeriods = await ref.watch(allPeriodsProvider.future);
  final endDate = effectiveEndDate(period, allPeriods);
  final now = DateTime.now();

  final markdown = formatCurrentPeriodStatsMarkdown(
    period: period,
    stats: stats,
    endDate: endDate,
    now: now,
    sourceFileName: repo.filenameForPeriod(period.id),
    previousPeriods: precedingPeriodStats(
      period: period,
      allPeriods: allPeriods,
      now: now,
    ),
  );
  if (superseded) return;
  try {
    await withWriter((writer) => writer.writeStatsFile(markdown));
  } catch (_) {}
}
