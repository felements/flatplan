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
/// Reads again after every save and every save conflict, so the list follows
/// edits made on any screen, even one closed since.

@ProviderFor(periodLoadResult)
final periodLoadResultProvider = PeriodLoadResultProvider._();

/// Reads every period file once, keeping the periods that loaded, the files
/// that could not be read and the copies of a period.
///
/// Reads again after every save and every save conflict, so the list follows
/// edits made on any screen, even one closed since.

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
  /// Reads again after every save and every save conflict, so the list follows
  /// edits made on any screen, even one closed since.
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

String _$periodLoadResultHash() => r'bce91f5f31e14f8756ad0c74801d9ddf4fd4b1a7';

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
        retry: null,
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

String _$allPeriodsHash() => r'3c6b8a84ff1beba269d257ff3e91c7cef8a4eaf9';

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
        retry: null,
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
    r'8e42e2262e7ec01cbea7d5a42f322dc069bdcd65';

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
        retry: null,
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

String _$periodCopiesHash() => r'0f77fbf2c9aa2cfcc922ce1a522f9a74bc8e6280';
