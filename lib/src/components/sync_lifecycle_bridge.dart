import 'dart:async';
import 'dart:ui' show AppExitResponse;

import 'package:flutter/widgets.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../providers/open_vault_provider.dart';
import '../providers/repository_provider.dart';
import '../providers/vault_change_monitor_provider.dart';
import '../storage/vault_access_problem.dart';

/// Ties the open vault to the app's lifecycle.
///
/// When the app comes back (on desktop: the window regains focus) it checks
/// the vault for files changed outside the app, or opens it again when its
/// folder could not be found or opened. When the app loses focus, goes to the
/// background or is closed, it saves edits still waiting for their debounce,
/// then pushes the open remote vault, the moment Android may kill the app.
///
/// Keeps [openVaultProvider] and the change monitor alive for the app's
/// lifetime.
class SyncLifecycleBridge extends ConsumerStatefulWidget {
  final Widget child;

  /// The longest the app waits for its edits to be saved before it quits.
  final Duration exitFlushLimit;

  const SyncLifecycleBridge({
    super.key,
    required this.child,
    this.exitFlushLimit = const Duration(seconds: 2),
  });

  @override
  ConsumerState<SyncLifecycleBridge> createState() =>
      _SyncLifecycleBridgeState();
}

class _SyncLifecycleBridgeState extends ConsumerState<SyncLifecycleBridge> {
  late final AppLifecycleListener _listener;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(
      onResume: _onResume,
      onInactive: () => unawaited(_flush()),
      onHide: () => unawaited(_flush()),
      onPause: _onPause,
      onExitRequested: _onExitRequested,
    );
  }

  void _onResume() {
    final monitor = ref.read(vaultChangeMonitorProvider).value;
    if (monitor != null) {
      unawaited(monitor.checkNow());
      return;
    }
    // No repository: the vault could not be opened. A folder that was
    // missing or refused may be back.
    final problem = ref.read(openVaultProvider).value?.accessError;
    if (problem is VaultFolderMissing || problem is VaultFolderDenied) {
      ref.invalidate(openVaultProvider);
    }
  }

  /// Keeps every waiting edit where the next start finds it, then saves
  /// them; a vault that does not answer cannot hold the app longer than
  /// [limit].
  Future<void> _flush({Duration? limit}) async {
    final repo = ref.read(periodRepositoryProvider).value;
    if (repo == null) return;
    unawaited(repo.keepWaitingEdits());
    try {
      await repo.flushPending().timeout(limit ?? widget.exitFlushLimit);
    } catch (_) {
      // Failed or slow saves stay waiting, and kept for the next start.
    }
  }

  Future<void> _onPause() async {
    final open = ref.read(openVaultProvider).value;
    await _flush();
    open?.scheduler?.onAppPaused();
  }

  Future<AppExitResponse> _onExitRequested() async {
    await _flush(limit: widget.exitFlushLimit);
    return AppExitResponse.exit;
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(openVaultProvider);
    ref.listen(vaultChangeMonitorProvider, (_, _) {});
    return widget.child;
  }
}
