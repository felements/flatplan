// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'current_period_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The period the dashboard opens on: the one whose dates contain today,
/// else the latest.
///
/// Edits go through `periodProvider(id)`; this provider reads again after a
/// debounced save and after a save conflict, so it shows them.

@ProviderFor(CurrentPeriod)
final currentPeriodProvider = CurrentPeriodProvider._();

/// The period the dashboard opens on: the one whose dates contain today,
/// else the latest.
///
/// Edits go through `periodProvider(id)`; this provider reads again after a
/// debounced save and after a save conflict, so it shows them.
final class CurrentPeriodProvider
    extends $AsyncNotifierProvider<CurrentPeriod, Period?> {
  /// The period the dashboard opens on: the one whose dates contain today,
  /// else the latest.
  ///
  /// Edits go through `periodProvider(id)`; this provider reads again after a
  /// debounced save and after a save conflict, so it shows them.
  CurrentPeriodProvider._()
    : super(
        from: null,
        argument: null,
        retry: retryUnlessVaultUnavailable,
        name: r'currentPeriodProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentPeriodHash();

  @$internal
  @override
  CurrentPeriod create() => CurrentPeriod();
}

String _$currentPeriodHash() => r'ee370631469e2bd1b96e16202d28007cd04a3832';

/// The period the dashboard opens on: the one whose dates contain today,
/// else the latest.
///
/// Edits go through `periodProvider(id)`; this provider reads again after a
/// debounced save and after a save conflict, so it shows them.

abstract class _$CurrentPeriod extends $AsyncNotifier<Period?> {
  FutureOr<Period?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<Period?>, Period?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Period?>, Period?>,
              AsyncValue<Period?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
