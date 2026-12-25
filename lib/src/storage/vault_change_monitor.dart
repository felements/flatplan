import 'dart:async';
import 'dart:developer' show log;

import 'period_repository.dart';

/// Notices period files changed outside the app: a sync client, another
/// editor, a copy restored by hand.
///
/// Hints from the vault folder (a file watcher) start a check once they
/// settle; [checkNow] starts one at once, as when the window regains focus.
/// A check is the repository's [PeriodRepository.changedFiles]: it compares
/// what the folder holds with what the app last noticed, so the app's own
/// writes and a hint about a file that did not change report nothing. Checks
/// run one at a time, with at most one waiting.
///
/// While the folder is gone (unmounted, unplugged, emptied at once) a check
/// runs every [goneRetry] until one succeeds.
class VaultChangeMonitor {
  final PeriodRepository repository;

  /// The folder's change hints; null for a vault whose files only the app
  /// and its sync engine write.
  final Stream<void> Function()? hints;

  /// Period files were added, removed or changed; after the folder came back
  /// the set may be empty.
  final void Function(Set<String> names) onChanged;

  /// A check found the folder gone. Called once until a check succeeds.
  final void Function() onFolderGone;

  /// How long hints must be quiet before the check, and how long after the
  /// first hint the check runs at the latest.
  final Duration settle;
  final Duration settleCap;
  final Duration goneRetry;

  StreamSubscription<void>? _hints;
  Timer? _settleTimer;
  final _sinceFirstHint = Stopwatch();
  Timer? _goneTimer;
  bool _gone = false;
  bool _mayResubscribe = true;
  Future<void>? _running;
  Completer<void>? _next;
  bool _disposed = false;

  VaultChangeMonitor({
    required this.repository,
    this.hints,
    required this.onChanged,
    required this.onFolderGone,
    this.settle = const Duration(milliseconds: 300),
    this.settleCap = const Duration(seconds: 2),
    this.goneRetry = const Duration(seconds: 30),
  }) {
    _subscribe();
  }

  /// Whether the last check found the folder gone.
  bool get folderGone => _gone;

  /// Checks the folder now. Joins the check that waits, if one does.
  Future<void> checkNow() {
    _mayResubscribe = true;
    return _request();
  }

  /// Something other than a check found the folder gone (a load, at
  /// startup): check every [goneRetry] until it is back, without calling
  /// [onFolderGone], whose caller already knows.
  void noteFolderGone() {
    if (_disposed || _gone) return;
    _gone = true;
    _startGoneRetry();
  }

  void dispose() {
    _disposed = true;
    _settleTimer?.cancel();
    _goneTimer?.cancel();
    unawaited(_hints?.cancel());
    _hints = null;
    final next = _next;
    _next = null;
    next?.complete();
  }

  void _subscribe() {
    final hints = this.hints;
    if (hints == null || _hints != null || _disposed) return;
    _hints = hints().listen(
      (_) => _onHint(),
      onError: (Object _) {},
      onDone: () {
        _hints = null;
        if (_disposed) return;
        // The folder may have gone. This check does not watch again, so a
        // stream that keeps ending cannot spin; the next one does.
        _mayResubscribe = false;
        unawaited(_request());
      },
    );
  }

  void _onHint() {
    if (_disposed) return;
    if (_settleTimer == null) {
      _sinceFirstHint
        ..reset()
        ..start();
    }
    _settleTimer?.cancel();
    final left = settleCap - _sinceFirstHint.elapsed;
    _settleTimer = Timer(left < settle ? left : settle, () {
      _settleTimer = null;
      _sinceFirstHint.stop();
      _mayResubscribe = true;
      unawaited(_request());
    });
  }

  Future<void> _request() {
    if (_disposed) return Future.value();
    if (_running != null) return (_next ??= Completer<void>()).future;
    final run = _run().whenComplete(() {
      _running = null;
      final next = _next;
      _next = null;
      if (next != null) next.complete(_request());
    });
    _running = run;
    return run;
  }

  Future<void> _run() async {
    try {
      final changed = await repository.changedFiles();
      if (_disposed) return;
      final wasGone = _gone;
      _gone = false;
      _goneTimer?.cancel();
      _goneTimer = null;
      if (wasGone) {
        // A remounted share may leave the old watch open and silent: watch
        // the folder that is there now.
        unawaited(_hints?.cancel());
        _hints = null;
      }
      if (_mayResubscribe || wasGone) _subscribe();
      if (changed.isNotEmpty || wasGone) onChanged(changed);
    } on VaultFolderGone {
      if (_disposed || _gone) return;
      _gone = true;
      _startGoneRetry();
      onFolderGone();
    } catch (e) {
      // A repository stopped meanwhile, or a read the next check retries.
      if (!_disposed) {
        log('Vault change check failed: $e', name: 'flatplan.storage');
      }
    }
  }

  void _startGoneRetry() {
    _goneTimer?.cancel();
    _goneTimer = Timer.periodic(goneRetry, (_) {
      _mayResubscribe = true;
      unawaited(_request());
    });
  }
}
