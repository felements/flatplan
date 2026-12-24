import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'all_periods_provider.dart';
import 'current_period_provider.dart';
import 'period_notifier_provider.dart';

/// Reads every period again: the list, the current period and every period
/// a screen holds. Edits not yet on disk stay on screen: each load puts them
/// back over what it read.
///
/// [invalidate] is a container's, a provider's or a widget's: a provider
/// that the period providers depend on (the open vault) must go through its
/// container.
void reloadPeriods(void Function(ProviderOrFamily provider) invalidate) {
  invalidate(periodLoadResultProvider);
  invalidate(currentPeriodProvider);
  invalidate(periodProvider);
}
