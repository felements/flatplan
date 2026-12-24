// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'all_periods_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Reads every period file once, keeping the periods that loaded, the files
/// that could not be read and the copies of a period.
///
/// Reads again after every save, every save conflict and every save that
/// failed, so the list follows edits made on any screen, even one closed
/// since; an edit not saved yet stays in it in place of its file's version.

@ProviderFor(periodLoadResult)
final periodLoadResultProvider = PeriodLoadResultProvider._();

/// Reads every period file once, keeping the periods that loaded, the files
/// that could not be read and the copies of a period.
///
/// Reads again after every save, every save conflict and every save that
/// failed, so the list follows edits made on any screen, even one closed
/// since; an edit not saved yet stays in it in place of its file's version.

final class PeriodLoadResultProvider
    extends
        $FunctionalProvider<
          AsyncValue<PeriodLoadResult>,
          PeriodLoadResult,
          FutureOr<PeriodLoadResult>
        >
    with $FutureModifier<PeriodLoadResult>, $FutureProvider<PeriodLoadResult> {
  /// Reads every period file once, keeping the periods that loaded, the files
  /// that could not be read and the copies of a period.
  ///
  /// Reads again after every save, every save conflict and every save that
  /// failed, so the list follows edits made on any screen, even one closed
  /// since; an edit not saved yet stays in it in place of its file's version.
  PeriodLoadResultProvider._()
    : super(
        from: null,
        argument: null,
        retry: retryUnlessVaultUnavailable,
        name: r'periodLoadResultProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$periodLoadResultHash();

  @$internal
  @override
  $FutureProviderElement<PeriodLoadResult> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PeriodLoadResult> create(Ref ref) {
    return periodLoadResult(ref);
  }
}

String _$periodLoadResultHash() => r'1dfaf1edd8be74cf31a1ce0fe372b29d64351c0f';

/// Provides all stored periods sorted descending by start date.

@ProviderFor(allPeriods)
final allPeriodsProvider = AllPeriodsProvider._();

/// Provides all stored periods sorted descending by start date.

final class AllPeriodsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Period>>,
          List<Period>,
          FutureOr<List<Period>>
        >
    with $FutureModifier<List<Period>>, $FutureProvider<List<Period>> {
  /// Provides all stored periods sorted descending by start date.
  AllPeriodsProvider._()
    : super(
        from: null,
        argument: null,
        retry: retryUnlessVaultUnavailable,
        name: r'allPeriodsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$allPeriodsHash();

  @$internal
  @override
  $FutureProviderElement<List<Period>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Period>> create(Ref ref) {
    return allPeriods(ref);
  }
}

String _$allPeriodsHash() => r'24fe04957693db5940c36c016deb226ad2adc6c0';

/// Period files that could not be read, for surfacing in the UI.

@ProviderFor(periodLoadFailures)
final periodLoadFailuresProvider = PeriodLoadFailuresProvider._();

/// Period files that could not be read, for surfacing in the UI.

final class PeriodLoadFailuresProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<PeriodLoadFailure>>,
          List<PeriodLoadFailure>,
          FutureOr<List<PeriodLoadFailure>>
        >
    with
        $FutureModifier<List<PeriodLoadFailure>>,
        $FutureProvider<List<PeriodLoadFailure>> {
  /// Period files that could not be read, for surfacing in the UI.
  PeriodLoadFailuresProvider._()
    : super(
        from: null,
        argument: null,
        retry: retryUnlessVaultUnavailable,
        name: r'periodLoadFailuresProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$periodLoadFailuresHash();

  @$internal
  @override
  $FutureProviderElement<List<PeriodLoadFailure>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<PeriodLoadFailure>> create(Ref ref) {
    return periodLoadFailures(ref);
  }
}

String _$periodLoadFailuresHash() =>
    r'60e846285e2083e1ec4aea6596a0a54f04479332';

/// Second files of a period in the vault, for surfacing in the UI.

@ProviderFor(periodCopies)
final periodCopiesProvider = PeriodCopiesProvider._();

/// Second files of a period in the vault, for surfacing in the UI.

final class PeriodCopiesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<PeriodCopy>>,
          List<PeriodCopy>,
          FutureOr<List<PeriodCopy>>
        >
    with $FutureModifier<List<PeriodCopy>>, $FutureProvider<List<PeriodCopy>> {
  /// Second files of a period in the vault, for surfacing in the UI.
  PeriodCopiesProvider._()
    : super(
        from: null,
        argument: null,
        retry: retryUnlessVaultUnavailable,
        name: r'periodCopiesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$periodCopiesHash();

  @$internal
  @override
  $FutureProviderElement<List<PeriodCopy>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<PeriodCopy>> create(Ref ref) {
    return periodCopies(ref);
  }
}

String _$periodCopiesHash() => r'c3e805423f4a49fd298a1b3147c5505881f9b229';
