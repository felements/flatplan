import 'package:flutter/foundation.dart';

import '../sync/remote_store.dart';
import 'connect_problem.dart';

/// Ends an action with [problem] as the form's error.
class ConnectStop implements Exception {
  final ConnectProblem problem;

  const ConnectStop(this.problem);
}

/// How the S3 and WebDAV connect forms run an action against the server:
/// what they show while it runs and when it fails, and how a rejected
/// certificate is offered, trusted and pinned.
///
/// A subclass decides when an answer has gone stale, which host its form
/// points at and what an error means to its user.
abstract class ConnectActions extends ChangeNotifier {
  ConnectProblem? connectError;

  /// A certificate the server showed that is neither publicly trusted nor
  /// pinned, for the form to ask about.
  CertificateRejected? pendingCertificate;

  /// The pin the vault will be saved with.
  String? certFingerprint;

  /// The last action started, for [trustCertificate] to run again.
  @protected
  Future<void> Function()? retry;

  int _inFlight = 0;
  bool _disposed = false;

  bool get busy => _inFlight > 0;

  /// The host the form's fields send requests to, or null while they name
  /// none.
  @protected
  String? get requestHost;

  /// What [error] is to the user of this form.
  @protected
  ConnectProblem problemOf(Object error);

  /// Pins the offered certificate and runs the last action again. A pin
  /// belongs to one host: when the form moved to another while the offer was
  /// out, that fingerprint says nothing about the host now configured, and
  /// the offer is dropped.
  Future<void> trustCertificate() async {
    final offer = pendingCertificate;
    final again = retry;
    if (offer == null || again == null) return;
    final sameHost = offer.host == requestHost;
    if (sameHost) certFingerprint = offer.fingerprint;
    pendingCertificate = null;
    notify();
    if (sameHost) await again();
  }

  void dismissCertificate() {
    pendingCertificate = null;
    notify();
  }

  /// Runs one action: clears the previous error, tracks [busy], turns a
  /// rejected certificate into an offer and every other failure into
  /// [connectError], and notifies. A failure that arrives once [stale] is
  /// dropped: an offer to trust one server's certificate is never pinned for
  /// another, and no error shows for fields nobody looks at any more.
  @protected
  Future<void> run(
    Future<void> Function() action, {
    required bool Function() stale,
  }) async {
    if (_disposed) return;
    connectError = null;
    _inFlight++;
    notify();
    try {
      await action();
    } on CertificateRejected catch (e) {
      if (!stale()) pendingCertificate = e;
    } on ConnectStop catch (e) {
      if (!stale()) connectError = e.problem;
    } catch (e) {
      if (!stale()) connectError = problemOf(e);
    } finally {
      _inFlight--;
      notify();
    }
  }

  /// [notifyListeners], or nothing once the form is closed: an answer can
  /// come after that.
  @protected
  void notify() {
    if (_disposed) return;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
