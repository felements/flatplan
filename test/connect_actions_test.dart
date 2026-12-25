import 'dart:async';

import 'package:flatplan/src/providers/connect_actions.dart';
import 'package:flatplan/src/providers/connect_problem.dart';
import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flutter_test/flutter_test.dart';

/// A form with one field, the host.
class _Form extends ConnectActions {
  String host = 'nas.local';
  int changes = 0;

  @override
  String? get requestHost => host;

  @override
  ConnectProblem problemOf(Object error) => ConnectUnexpected('$error');

  Future<void> act(Future<void> Function() action) {
    final before = changes;
    retry = () => act(action);
    return run(action, stale: () => before != changes);
  }
}

const _offer = CertificateRejected(host: 'nas.local', subject: 'CN=nas', fingerprint: 'AA:BB');

void main() {
  late _Form form;
  var notified = 0;

  setUp(() {
    notified = 0;
    form = _Form()..addListener(() => notified++);
  });

  test('is busy until the last of its actions ends', () async {
    final first = Completer<void>();
    final second = Completer<void>();
    final running = [form.act(() => first.future), form.act(() => second.future)];
    expect(form.busy, isTrue);

    first.complete();
    await running.first;
    expect(form.busy, isTrue);

    second.complete();
    await running.last;
    expect(form.busy, isFalse);
    expect(notified, 4);
  });

  test('an action clears the error of the one before', () async {
    await form.act(() async => throw StateError('first'));
    expect(form.connectError, isNotNull);

    final slow = Completer<void>();
    final running = form.act(() => slow.future);
    expect(form.connectError, isNull);
    slow.complete();
    await running;
    expect(form.connectError, isNull);
  });

  test('a stop shows its own problem, any other failure what it means here', () async {
    await form.act(() async => throw const ConnectStop(ConnectWebDavReadOnly()));
    expect(form.connectError, isA<ConnectWebDavReadOnly>());

    await form.act(() async => throw 'odd');
    expect(form.connectError, isA<ConnectUnexpected>());
  });

  test('a rejected certificate is an offer, not an error', () async {
    await form.act(() async => throw _offer);

    expect(form.pendingCertificate, same(_offer));
    expect(form.connectError, isNull);
  });

  test('a failure about fields nobody looks at any more is dropped', () async {
    for (final failure in <Object>[_offer, const ConnectStop(ConnectWebDavReadOnly()), 'odd']) {
      await form.act(() async {
        form.changes++;
        throw failure;
      });
      expect(form.connectError, isNull);
      expect(form.pendingCertificate, isNull);
      expect(form.busy, isFalse);
    }
  });

  group('trust', () {
    test('pins the offer and runs the action again', () async {
      var runs = 0;
      await form.act(() async {
        runs++;
        if (form.certFingerprint == null) throw _offer;
      });
      await form.trustCertificate();

      expect(form.certFingerprint, 'AA:BB');
      expect(form.pendingCertificate, isNull);
      expect(runs, 2);
    });

    test('never pins the certificate of a host the form has left', () async {
      var runs = 0;
      await form.act(() async {
        runs++;
        throw _offer;
      });
      form.host = 'other.local';
      await form.trustCertificate();

      expect(form.certFingerprint, isNull);
      expect(form.pendingCertificate, isNull);
      expect(runs, 1);
    });

    test('without an offer does nothing', () async {
      await form.act(() async {});
      notified = 0;
      await form.trustCertificate();

      expect(form.certFingerprint, isNull);
      expect(notified, 0);
    });

    test('dismissed, the offer is gone and nothing is pinned', () async {
      await form.act(() async => throw _offer);
      form.dismissCertificate();

      expect(form.pendingCertificate, isNull);
      expect(form.certFingerprint, isNull);
    });
  });

  test('says nothing once the form is closed, and starts no action', () async {
    final slow = Completer<void>();
    final running = form.act(() => slow.future);
    notified = 0;
    form.dispose();
    slow.complete();
    await running;
    expect(notified, 0);

    var ran = false;
    await form.act(() async => ran = true);
    expect(ran, isFalse);
  });
}
