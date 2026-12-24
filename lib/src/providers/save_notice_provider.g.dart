// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'save_notice_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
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

@ProviderFor(saveNotice)
final saveNoticeProvider = SaveNoticeProvider._();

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

final class SaveNoticeProvider
    extends
        $FunctionalProvider<
          AsyncValue<PeriodRepositoryEvent>,
          PeriodRepositoryEvent,
          Stream<PeriodRepositoryEvent>
        >
    with
        $FutureModifier<PeriodRepositoryEvent>,
        $StreamProvider<PeriodRepositoryEvent> {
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
  SaveNoticeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'saveNoticeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$saveNoticeHash();

  @$internal
  @override
  $StreamProviderElement<PeriodRepositoryEvent> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<PeriodRepositoryEvent> create(Ref ref) {
    return saveNotice(ref);
  }
}

String _$saveNoticeHash() => r'202fcde41e18a85e77b937f14ed7e5ba12d3d727';

/// Periods whose edits are not on disk yet, with why: the edits the
/// repository holds after a failed save, or, while the vault cannot be
/// opened, the edits kept from an earlier session. One entry per period.

@ProviderFor(unsavedEdits)
final unsavedEditsProvider = UnsavedEditsProvider._();

/// Periods whose edits are not on disk yet, with why: the edits the
/// repository holds after a failed save, or, while the vault cannot be
/// opened, the edits kept from an earlier session. One entry per period.

final class UnsavedEditsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<PeriodSaveFailed>>,
          List<PeriodSaveFailed>,
          FutureOr<List<PeriodSaveFailed>>
        >
    with
        $FutureModifier<List<PeriodSaveFailed>>,
        $FutureProvider<List<PeriodSaveFailed>> {
  /// Periods whose edits are not on disk yet, with why: the edits the
  /// repository holds after a failed save, or, while the vault cannot be
  /// opened, the edits kept from an earlier session. One entry per period.
  UnsavedEditsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'unsavedEditsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$unsavedEditsHash();

  @$internal
  @override
  $FutureProviderElement<List<PeriodSaveFailed>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<PeriodSaveFailed>> create(Ref ref) {
    return unsavedEdits(ref);
  }
}

String _$unsavedEditsHash() => r'8c6a2b220261d94cf53b116059359b0aa5d01651';
