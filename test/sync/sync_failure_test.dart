import 'dart:async';
import 'dart:io';

import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flatplan/src/sync/sync_engine.dart';
import 'package:flutter_test/flutter_test.dart';

/// A failure of a provider that is not typed yet but asks for the user.
class _LegacyAttention implements RemoteNeedsAttention {
  @override
  String toString() => 'legacy: create a new vault';
}

void main() {
  group('isOffline', () {
    for (final reason in UnreachableReason.values) {
      test('RemoteUnreachable (${reason.name}) is offline', () {
        final failure = SyncFailure.from(
          RemoteUnreachable(reason: reason, host: 'git.example.org'),
        );

        expect(failure.isOffline, isTrue);
        expect(failure.problem, isA<RemoteUnreachable>());
      });
    }

    test('socket, HTTP and timeout errors are offline', () {
      expect(SyncFailure.from(const SocketException('x')).isOffline, isTrue);
      expect(SyncFailure.from(const HttpException('x')).isOffline, isTrue);
      expect(SyncFailure.from(TimeoutException('x')).isOffline, isTrue);
    });

    test(
      'a kept-changing remote and a refused push are errors, not offline',
      () {
        expect(SyncFailure.from(const SyncKeptChanging()).isOffline, isFalse);
        expect(
          SyncFailure.from(
            const RemotePushRefused(
              provider: RemoteProvider.gitea,
              branch: 'main',
              detail: 'protected',
            ),
          ).isOffline,
          isFalse,
        );
      },
    );

    test('a raw exception is an error, not offline', () {
      final failure = SyncFailure.from(
        const FileSystemException('disk full', '/m/a.yaml'),
      );

      expect(failure.isOffline, isFalse);
      expect(failure.problem, isA<UnknownSyncProblem>());
    });
  });

  group('needsAttention', () {
    test('follows the problem', () {
      const needing = <SyncProblem>[
        RemoteAuthRejected(provider: RemoteProvider.gitlab),
        CertificateRejected(host: 'h', subject: 's', fingerprint: 'f'),
        RemoteRepositoryChanged(
          provider: RemoteProvider.gitea,
          change: RepositoryChange.renamed,
          repository: 'a/b',
          newName: 'a/c',
        ),
        RemoteRepositoryArchived(repository: 'a/b'),
      ];
      const notNeeding = <SyncProblem>[
        RemoteUnreachable(reason: UnreachableReason.network, host: 'h'),
        RemoteRequestFailed(provider: RemoteProvider.gitlab, status: 500),
        RemoteUnexpectedAnswer(provider: RemoteProvider.github, detail: 'x'),
        RemoteBlobIdMissing(path: 'a.yaml'),
        RemoteRedirected(provider: RemoteProvider.gitea, status: 301),
        RemoteBranchMissing(branch: 'main', repository: 'a/b'),
        RemoteNotAFolder(path: 'budget'),
        RemotePartialListing(folder: 'budget'),
        RemotePushRefused(
          provider: RemoteProvider.github,
          branch: 'main',
          detail: 'protected',
        ),
        SyncKeptChanging(),
        UnknownSyncProblem(detail: 'x'),
      ];

      for (final problem in needing) {
        expect(
          SyncFailure.from(problem).needsAttention,
          isTrue,
          reason: '${problem.runtimeType}',
        );
      }
      for (final problem in notNeeding) {
        expect(
          SyncFailure.from(problem).needsAttention,
          isFalse,
          reason: '${problem.runtimeType}',
        );
      }
      expect(SyncFailure.from(StateError('x')).needsAttention, isFalse);
    });

    // Interim: a provider's own exception that is not a problem yet keeps
    // asking for the user until the provider throws a typed one.
    test('an untyped failure that needs the user still does', () {
      final failure = SyncFailure.from(_LegacyAttention());

      expect(failure.needsAttention, isTrue);
      expect(failure.isOffline, isFalse);
      expect(
        (failure.problem as UnknownSyncProblem).detail,
        'legacy: create a new vault',
      );
    });
  });
}
