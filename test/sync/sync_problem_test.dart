import 'dart:convert';
import 'dart:io';

import 'package:flatplan/src/sync/sync_problem.dart';
import 'package:flutter_test/flutter_test.dart';

/// One of every variant, with a branch of each optional field.
const _samples = <SyncProblem>[
  RemoteUnreachable(
    reason: UnreachableReason.tls,
    host: 'git.example.org',
    detail: 'Handshake error',
  ),
  RemoteUnreachable(
    reason: UnreachableReason.timeout,
    host: 'git.example.org',
    seconds: 30,
  ),
  RemoteUnreachable(
    reason: UnreachableReason.network,
    host: 'git.example.org',
    detail: 'Connection refused',
  ),
  RemoteUnreachable(
    reason: UnreachableReason.busy,
    host: 'git.example.org',
    status: 503,
  ),
  RemoteUnreachable(
    reason: UnreachableReason.rateLimited,
    host: 'api.github.com',
  ),
  RemoteAuthRejected(provider: RemoteProvider.gitea),
  RemoteAuthRejected(
    provider: RemoteProvider.gitlab,
    reason: 'Token is expired',
  ),
  CertificateRejected(
    host: 'git.example.org',
    subject: 'CN=git.example.org',
    fingerprint: 'AA:BB:CC',
  ),
  RemoteRequestFailed(provider: RemoteProvider.github, status: 500),
  RemoteRequestFailed(
    provider: RemoteProvider.gitlab,
    status: 400,
    detail: 'Bad request',
  ),
  RemoteUnexpectedAnswer(
    provider: RemoteProvider.gitea,
    detail: 'Unexpected character',
  ),
  RemoteBlobIdMissing(path: '2026-05.yaml'),
  RemoteRedirected(provider: RemoteProvider.github, status: 301),
  RemoteRedirected(
    provider: RemoteProvider.gitea,
    status: 301,
    location: 'https://git.example.org/new/budget',
  ),
  RemoteRepositoryChanged(
    provider: RemoteProvider.gitea,
    change: RepositoryChange.renamed,
    repository: 'me/budget',
    newName: 'me/budget-2',
  ),
  RemoteRepositoryChanged(
    provider: RemoteProvider.github,
    change: RepositoryChange.moved,
    repository: 'me/budget',
  ),
  RemoteRepositoryChanged(
    provider: RemoteProvider.github,
    change: RepositoryChange.missing,
    repository: 'me/budget',
  ),
  RemoteRepositoryChanged(
    provider: RemoteProvider.gitlab,
    change: RepositoryChange.replaced,
    repository: 'me/budget',
  ),
  RemoteRepositoryArchived(repository: 'me/budget'),
  RemoteBranchMissing(branch: 'main', repository: 'me/budget'),
  RemoteNotAFolder(path: 'budget'),
  RemotePartialListing(folder: 'budget'),
  RemotePushRefused(
    provider: RemoteProvider.gitlab,
    branch: 'main',
    detail: 'Token is expired',
  ),
  SyncKeptChanging(),
  WebDavFolderMissing(folder: 'cloud.example.com · Budget'),
  WebDavVaultMarkerMissing(marker: '.flatplan-vault-0123456789abcdef'),
  WebDavVersionMissing(name: '2026-05.yaml'),
  WebDavVersionsWeak(name: '2026-05.yaml'),
  WebDavFileUnusable(name: 'photo.jpg', reason: WebDavFileProblem.notText),
  WebDavFileUnusable(name: 'big.yaml', reason: WebDavFileProblem.tooLarge),
  WebDavFileUnusable(name: r'a\b', reason: WebDavFileProblem.badName),
  WebDavWriteRefused(status: 403),
  WebDavStorageFull(),
  UnknownSyncProblem(detail: 'disk full'),
  UnknownSyncProblem(),
];

void main() {
  group('the stored form', () {
    for (final problem in _samples) {
      test(
        '${problem.runtimeType} ${jsonEncode(problem.toJson())} round-trips',
        () {
          final stored = jsonDecode(jsonEncode(problem.toJson()));

          final read = SyncProblem.fromJson(stored);

          expect(read, isNotNull);
          expect(read.runtimeType, problem.runtimeType);
          expect(read!.toJson(), problem.toJson());
          expect(read, problem);
        },
      );
    }

    test('names its kind, with snake_case fields and enums by name', () {
      const problem = RemoteRepositoryChanged(
        provider: RemoteProvider.gitea,
        change: RepositoryChange.renamed,
        repository: 'me/budget',
        newName: 'me/budget-2',
      );

      expect(problem.toJson(), {
        'kind': 'repository_changed',
        'provider': 'gitea',
        'change': 'renamed',
        'repository': 'me/budget',
        'new_name': 'me/budget-2',
      });
    });

    test('every variant has a kind of its own', () {
      final kinds = [for (final problem in _samples) problem.toJson()['kind']];

      expect(kinds.toSet().length, 22);
    });

    test('WebDAV problems name their kind and fields', () {
      const problem = WebDavFileUnusable(
        name: 'a.yaml',
        reason: WebDavFileProblem.notText,
      );

      expect(problem.toJson(), {
        'kind': 'webdav_file_unusable',
        'name': 'a.yaml',
        'reason': 'notText',
      });
      expect(SyncProblem.fromJson(problem.toJson()), problem);
      expect(const WebDavStorageFull().toJson(), {'kind': 'webdav_storage_full'});
    });

    test('a webdav_file_unusable without its reason is unknown', () {
      expect(
        SyncProblem.fromJson({'kind': 'webdav_file_unusable', 'name': 'a.yaml'}),
        const UnknownSyncProblem(),
      );
    });

    test('null is no problem', () {
      expect(SyncProblem.fromJson(null), isNull);
    });

    test(
      'a string from a journal of today\'s release is the detail of an unknown problem',
      () {
        final problem = SyncProblem.fromJson('GitLab rejected the token.');

        expect(problem, isA<UnknownSyncProblem>());
        expect(
          (problem! as UnknownSyncProblem).detail,
          'GitLab rejected the token.',
        );
        expect(problem.needsAttention, isFalse);
      },
    );

    test('a kind from a newer build is an unknown problem without detail', () {
      final problem = SyncProblem.fromJson({
        'kind': 'from_the_future',
        'detail': 'x',
      });

      expect(problem, isA<UnknownSyncProblem>());
      expect((problem! as UnknownSyncProblem).detail, isNull);
    });

    test(
      'a known kind with a missing field is an unknown problem without detail',
      () {
        final problem = SyncProblem.fromJson({'kind': 'branch_missing'});

        expect(problem, isA<UnknownSyncProblem>());
        expect((problem! as UnknownSyncProblem).detail, isNull);
      },
    );

    // A damaged journal must not render "renamed to . Create…" or "Could not
    // reach h: ", so the field the sentence needs is required on reading.
    const needsItsField = <String, Map<String, Object>>{
      'a renamed repository without its new name': {
        'kind': 'repository_changed',
        'provider': 'gitea',
        'change': 'renamed',
        'repository': 'me/budget',
      },
      'a TLS failure without its detail': {
        'kind': 'unreachable',
        'reason': 'tls',
        'host': 'git.example.org',
      },
      'a network failure without its detail': {
        'kind': 'unreachable',
        'reason': 'network',
        'host': 'git.example.org',
      },
      'a timeout without its seconds': {
        'kind': 'unreachable',
        'reason': 'timeout',
        'host': 'git.example.org',
      },
      'a busy server without its status': {
        'kind': 'unreachable',
        'reason': 'busy',
        'host': 'git.example.org',
      },
    };
    for (final MapEntry(key: name, value: stored) in needsItsField.entries) {
      test('$name is an unknown problem without detail', () {
        final problem = SyncProblem.fromJson(stored);

        expect(problem, isA<UnknownSyncProblem>());
        expect((problem! as UnknownSyncProblem).detail, isNull);
      });
    }

    test('a field the sentence does not need may be missing', () {
      for (final stored in <Object>[
        {'kind': 'unreachable', 'reason': 'rateLimited', 'host': 'h'},
        {
          'kind': 'repository_changed',
          'provider': 'github',
          'change': 'moved',
          'repository': 'me/budget',
        },
      ]) {
        expect(
          SyncProblem.fromJson(stored),
          isNot(isA<UnknownSyncProblem>()),
          reason: '$stored',
        );
      }
    });

    test(
      'a field of the wrong type, an unknown enum name or a stranger never throws',
      () {
        for (final stored in <Object>[
          {'kind': 'branch_missing', 'branch': 1, 'repository': 'me/budget'},
          {'kind': 'unreachable', 'reason': 'volcano', 'host': 'h'},
          {
            'kind': 'unreachable',
            'reason': 'busy',
            'host': 'h',
            'status': 'many',
          },
          {'kind': 7},
          {'no_kind': true},
          <Object?>[],
          42,
        ]) {
          final problem = SyncProblem.fromJson(stored);

          expect(problem, isA<UnknownSyncProblem>(), reason: '$stored');
          expect(
            (problem! as UnknownSyncProblem).detail,
            isNull,
            reason: '$stored',
          );
        }
      },
    );
  });

  group('needsAttention', () {
    test('is true exactly for the problems only the user can fix', () {
      const attention = {
        RemoteAuthRejected,
        CertificateRejected,
        RemoteRepositoryChanged,
        RemoteRepositoryArchived,
        WebDavVaultMarkerMissing,
        WebDavVersionMissing,
        WebDavWriteRefused,
        WebDavFileUnusable,
      };

      for (final problem in _samples) {
        expect(
          problem.needsAttention,
          attention.contains(problem.runtimeType),
          reason: '${problem.runtimeType}',
        );
        expect(problem is RemoteNeedsAttention, problem.needsAttention);
      }
    });
  });

  group('UnknownSyncProblem.hasNoText', () {
    test('is true without a detail and with an empty one', () {
      expect(const UnknownSyncProblem().hasNoText, isTrue);
      expect(const UnknownSyncProblem(detail: '').hasNoText, isTrue);
    });

    test('is false with a detail', () {
      expect(const UnknownSyncProblem(detail: 'disk full').hasNoText, isFalse);
    });
  });

  group('SyncProblem.of', () {
    test('a problem is itself', () {
      const problem = SyncKeptChanging();

      expect(identical(SyncProblem.of(problem), problem), isTrue);
    });

    test('a raw exception becomes an unknown problem carrying its text', () {
      final problem = SyncProblem.of(
        const FileSystemException('disk full', '/m/a.yaml'),
      );

      expect(problem, isA<UnknownSyncProblem>());
      expect((problem as UnknownSyncProblem).detail, contains('disk full'));
      expect(problem.needsAttention, isFalse);
    });

    test('an error without a message still names its type', () {
      final problem = SyncProblem.of(TypeError());

      expect((problem as UnknownSyncProblem).detail, isNotEmpty);
    });
  });
}
