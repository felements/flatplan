// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vault_change_monitor_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Watches the open vault for period files changed outside the app and reads
/// the periods again when some did, or when the folder went away or came
/// back. A remote vault gets no folder hints: its mirror changes only by the
/// app and the sync engine, which reports its own changes.
///
/// `SyncLifecycleBridge` keeps it alive and calls [VaultChangeMonitor.checkNow]
/// when the window regains focus.

@ProviderFor(vaultChangeMonitor)
final vaultChangeMonitorProvider = VaultChangeMonitorProvider._();

/// Watches the open vault for period files changed outside the app and reads
/// the periods again when some did, or when the folder went away or came
/// back. A remote vault gets no folder hints: its mirror changes only by the
/// app and the sync engine, which reports its own changes.
///
/// `SyncLifecycleBridge` keeps it alive and calls [VaultChangeMonitor.checkNow]
/// when the window regains focus.

final class VaultChangeMonitorProvider
    extends
        $FunctionalProvider<
          AsyncValue<VaultChangeMonitor>,
          VaultChangeMonitor,
          FutureOr<VaultChangeMonitor>
        >
    with
        $FutureModifier<VaultChangeMonitor>,
        $FutureProvider<VaultChangeMonitor> {
  /// Watches the open vault for period files changed outside the app and reads
  /// the periods again when some did, or when the folder went away or came
  /// back. A remote vault gets no folder hints: its mirror changes only by the
  /// app and the sync engine, which reports its own changes.
  ///
  /// `SyncLifecycleBridge` keeps it alive and calls [VaultChangeMonitor.checkNow]
  /// when the window regains focus.
  VaultChangeMonitorProvider._()
    : super(
        from: null,
        argument: null,
        retry: retryUnlessVaultUnavailable,
        name: r'vaultChangeMonitorProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$vaultChangeMonitorHash();

  @$internal
  @override
  $FutureProviderElement<VaultChangeMonitor> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<VaultChangeMonitor> create(Ref ref) {
    return vaultChangeMonitor(ref);
  }
}

String _$vaultChangeMonitorHash() =>
    r'02674ac3e8eef553e0b28c197f205e52848d4989';
