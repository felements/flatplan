// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'save_notice_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What the open vault's repository reports as it saves: `AppShell` says a
/// conflict, a failed save and a vault that does not answer there and then,
/// since an edit the person just made may leave the screen or not reach the
/// disk.

@ProviderFor(saveNotice)
final saveNoticeProvider = SaveNoticeProvider._();

/// What the open vault's repository reports as it saves: `AppShell` says a
/// conflict, a failed save and a vault that does not answer there and then,
/// since an edit the person just made may leave the screen or not reach the
/// disk.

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
  /// What the open vault's repository reports as it saves: `AppShell` says a
  /// conflict, a failed save and a vault that does not answer there and then,
  /// since an edit the person just made may leave the screen or not reach the
  /// disk.
  SaveNoticeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'saveNoticeProvider',
        isAutoDispose: true,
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

String _$saveNoticeHash() => r'082b65cc9592b4a5471cf5f62b35f837071eeff2';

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

String _$unsavedEditsHash() => r'5c240ff9d247dd1acb13dedbdbdd2bf222eaa4cf';
