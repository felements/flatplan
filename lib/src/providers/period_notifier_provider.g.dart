// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'period_notifier_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// A family provider that loads and mutates any period by its [periodId].
///
/// Use this instead of [currentPeriodProvider] when operating on a
/// period that may not be the latest one (e.g. historical periods).
///
/// Every edit is recorded as made from the period on screen and handed to
/// the repository at once; the repository saves it after the debounce,
/// keeps it on screen through any reload until it is on disk, and checks it
/// against the file version it was made from.

@ProviderFor(PeriodNotifier)
final periodProvider = PeriodNotifierFamily._();

/// A family provider that loads and mutates any period by its [periodId].
///
/// Use this instead of [currentPeriodProvider] when operating on a
/// period that may not be the latest one (e.g. historical periods).
///
/// Every edit is recorded as made from the period on screen and handed to
/// the repository at once; the repository saves it after the debounce,
/// keeps it on screen through any reload until it is on disk, and checks it
/// against the file version it was made from.
final class PeriodNotifierProvider
    extends $AsyncNotifierProvider<PeriodNotifier, Period?> {
  /// A family provider that loads and mutates any period by its [periodId].
  ///
  /// Use this instead of [currentPeriodProvider] when operating on a
  /// period that may not be the latest one (e.g. historical periods).
  ///
  /// Every edit is recorded as made from the period on screen and handed to
  /// the repository at once; the repository saves it after the debounce,
  /// keeps it on screen through any reload until it is on disk, and checks it
  /// against the file version it was made from.
  PeriodNotifierProvider._({
    required PeriodNotifierFamily super.from,
    required String super.argument,
  }) : super(
         retry: retryUnlessVaultUnavailable,
         name: r'periodProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$periodNotifierHash();

  @override
  String toString() {
    return r'periodProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  PeriodNotifier create() => PeriodNotifier();

  @override
  bool operator ==(Object other) {
    return other is PeriodNotifierProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$periodNotifierHash() => r'29fa944aa8eeb1f57a7bf754ac9ed4b43d23bd2a';

/// A family provider that loads and mutates any period by its [periodId].
///
/// Use this instead of [currentPeriodProvider] when operating on a
/// period that may not be the latest one (e.g. historical periods).
///
/// Every edit is recorded as made from the period on screen and handed to
/// the repository at once; the repository saves it after the debounce,
/// keeps it on screen through any reload until it is on disk, and checks it
/// against the file version it was made from.

final class PeriodNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
          PeriodNotifier,
          AsyncValue<Period?>,
          Period?,
          FutureOr<Period?>,
          String
        > {
  PeriodNotifierFamily._()
    : super(
        retry: retryUnlessVaultUnavailable,
        name: r'periodProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// A family provider that loads and mutates any period by its [periodId].
  ///
  /// Use this instead of [currentPeriodProvider] when operating on a
  /// period that may not be the latest one (e.g. historical periods).
  ///
  /// Every edit is recorded as made from the period on screen and handed to
  /// the repository at once; the repository saves it after the debounce,
  /// keeps it on screen through any reload until it is on disk, and checks it
  /// against the file version it was made from.

  PeriodNotifierProvider call(String periodId) =>
      PeriodNotifierProvider._(argument: periodId, from: this);

  @override
  String toString() => r'periodProvider';
}

/// A family provider that loads and mutates any period by its [periodId].
///
/// Use this instead of [currentPeriodProvider] when operating on a
/// period that may not be the latest one (e.g. historical periods).
///
/// Every edit is recorded as made from the period on screen and handed to
/// the repository at once; the repository saves it after the debounce,
/// keeps it on screen through any reload until it is on disk, and checks it
/// against the file version it was made from.

abstract class _$PeriodNotifier extends $AsyncNotifier<Period?> {
  late final _$args = ref.$arg as String;
  String get periodId => _$args;

  FutureOr<Period?> build(String periodId);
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
    return element.handleCreate(ref, () => build(_$args));
  }
}
