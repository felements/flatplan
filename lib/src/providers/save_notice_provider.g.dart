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

String _$saveNoticeHash() => r'a3f2ff5ef709375df8eb31d27482518e9f4e8aba';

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

String _$unsavedEditsHash() => r'a8ae700a2eaca5af63ee5443f1e18055899b81ae';
