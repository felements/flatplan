import 'package:flatplan/l10n/app_localizations.dart';
import 'package:flatplan/src/components/sync_texts.dart';
import 'package:flatplan/src/sync/sync_problem.dart';
import 'package:flatplan/src/sync/sync_status.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/localized_app.dart';

/// A problem, its English sentence and the values the sentence shows (every
/// one of them must survive translation).
class _Case {
  final SyncProblem problem;
  final String english;
  final List<String> shown;

  const _Case(this.problem, this.english, this.shown);
}

const _host = 'git.example.org';

const _cases = <_Case>[
  // Unreachable, by reason.
  _Case(
    RemoteUnreachable(
      reason: UnreachableReason.tls,
      host: _host,
      detail: 'Connection refused',
    ),
    'Secure connection to git.example.org failed: Connection refused',
    [_host, 'Connection refused'],
  ),
  _Case(
    RemoteUnreachable(
      reason: UnreachableReason.timeout,
      host: _host,
      seconds: 30,
    ),
    'git.example.org did not answer within 30 s.',
    [_host, '30'],
  ),
  _Case(
    RemoteUnreachable(
      reason: UnreachableReason.network,
      host: _host,
      detail: 'Connection refused',
    ),
    'Could not reach git.example.org: Connection refused',
    [_host, 'Connection refused'],
  ),
  _Case(
    RemoteUnreachable(reason: UnreachableReason.busy, host: _host, status: 503),
    'git.example.org answered 503; will retry later.',
    [_host, '503'],
  ),
  _Case(
    RemoteUnreachable(
      reason: UnreachableReason.rateLimited,
      host: 'api.github.com',
    ),
    'GitHub asked FlatPlan to slow down; will retry later.',
    [],
  ),
  // A rejected token, by provider and with a reason.
  _Case(
    RemoteAuthRejected(provider: RemoteProvider.gitlab),
    'GitLab rejected the token. Replace it in the vault settings.',
    [],
  ),
  _Case(
    RemoteAuthRejected(provider: RemoteProvider.github),
    'GitHub rejected the token. Replace it in the vault settings.',
    [],
  ),
  _Case(
    RemoteAuthRejected(provider: RemoteProvider.gitea),
    'The server rejected the token. Replace it in the vault settings.',
    [],
  ),
  _Case(
    RemoteAuthRejected(
      provider: RemoteProvider.gitlab,
      reason: 'Token is expired',
    ),
    'GitLab rejected the token: Token is expired. Replace it in the vault settings.',
    ['Token is expired'],
  ),
  _Case(
    CertificateRejected(
      host: _host,
      subject: 'CN=git.example.org',
      fingerprint: 'AA:BB',
    ),
    'The certificate of git.example.org is not trusted or has changed. Trust it in the vault settings.',
    [_host],
  ),
  // A request that failed, with and without the server's message.
  _Case(
    RemoteRequestFailed(
      provider: RemoteProvider.gitlab,
      status: 400,
      detail: 'Connection refused',
    ),
    'Connection refused',
    ['Connection refused'],
  ),
  _Case(
    RemoteRequestFailed(provider: RemoteProvider.gitea, status: 503),
    'HTTP 503',
    ['503'],
  ),
  // An answer that could not be read, by provider.
  _Case(
    RemoteUnexpectedAnswer(
      provider: RemoteProvider.gitlab,
      detail: 'Connection refused',
    ),
    'Unexpected answer from GitLab: Connection refused',
    ['Connection refused'],
  ),
  _Case(
    RemoteUnexpectedAnswer(
      provider: RemoteProvider.github,
      detail: 'Connection refused',
    ),
    'Unexpected answer from GitHub: Connection refused',
    ['Connection refused'],
  ),
  _Case(
    RemoteUnexpectedAnswer(
      provider: RemoteProvider.gitea,
      detail: 'Connection refused',
    ),
    'Unexpected answer from the server: Connection refused',
    ['Connection refused'],
  ),
  _Case(
    RemoteBlobIdMissing(path: '2026-05.yaml'),
    'GitLab did not return a blob id for 2026-05.yaml',
    ['2026-05.yaml'],
  ),
  // A redirect, by provider, with and without where to.
  _Case(
    RemoteRedirected(
      provider: RemoteProvider.github,
      status: 301,
      location: 'https://git.example.org/new/budget',
    ),
    'GitHub redirects to https://git.example.org/new/budget.',
    ['https://git.example.org/new/budget'],
  ),
  _Case(
    RemoteRedirected(
      provider: RemoteProvider.gitea,
      status: 301,
      location: 'https://git.example.org/new/budget',
    ),
    'The server redirects to https://git.example.org/new/budget.',
    ['https://git.example.org/new/budget'],
  ),
  _Case(
    RemoteRedirected(provider: RemoteProvider.github, status: 503),
    'GitHub answered HTTP 503 without saying where to.',
    ['503'],
  ),
  _Case(
    RemoteRedirected(provider: RemoteProvider.gitea, status: 503),
    'The server answered HTTP 503 without saying where to.',
    ['503'],
  ),
  // The repository changed, by change and provider.
  _Case(
    RemoteRepositoryChanged(
      provider: RemoteProvider.gitea,
      change: RepositoryChange.renamed,
      repository: 'me/budget',
      newName: 'me/budget-2',
    ),
    'me/budget was renamed to me/budget-2. Create a new vault for it.',
    ['me/budget', 'me/budget-2'],
  ),
  _Case(
    RemoteRepositoryChanged(
      provider: RemoteProvider.github,
      change: RepositoryChange.moved,
      repository: 'me/budget',
    ),
    'me/budget has moved. Create a new vault for it.',
    ['me/budget'],
  ),
  _Case(
    RemoteRepositoryChanged(
      provider: RemoteProvider.gitea,
      change: RepositoryChange.missing,
      repository: 'me/budget',
    ),
    'Repository me/budget was not found. It may have been renamed or deleted.',
    ['me/budget'],
  ),
  _Case(
    RemoteRepositoryChanged(
      provider: RemoteProvider.gitlab,
      change: RepositoryChange.missing,
      repository: 'me/budget',
    ),
    'Repository me/budget was not found. It may have been renamed or deleted.',
    ['me/budget'],
  ),
  _Case(
    RemoteRepositoryChanged(
      provider: RemoteProvider.github,
      change: RepositoryChange.missing,
      repository: 'me/budget',
    ),
    'Repository me/budget was not found, or the token cannot see it. It may have been renamed or deleted.',
    ['me/budget'],
  ),
  _Case(
    RemoteRepositoryChanged(
      provider: RemoteProvider.gitea,
      change: RepositoryChange.replaced,
      repository: 'me/budget',
    ),
    'me/budget is no longer the repository this vault was created with. Create a new vault.',
    ['me/budget'],
  ),
  _Case(
    RemoteRepositoryArchived(repository: 'me/budget'),
    'me/budget is archived on GitHub, so nothing can be pushed to it.',
    ['me/budget'],
  ),
  _Case(
    RemoteBranchMissing(branch: 'main', repository: 'me/budget'),
    "Branch 'main' was not found in me/budget.",
    ['main', 'me/budget'],
  ),
  _Case(RemoteNotAFolder(path: 'budget'), "'budget' is a file, not a folder.", [
    'budget',
  ]),
  _Case(
    RemotePartialListing(folder: 'budget'),
    "GitHub listed 'budget' only in part, so FlatPlan will not sync it.",
    ['budget'],
  ),
  // A refused push, by provider.
  _Case(
    RemotePushRefused(
      provider: RemoteProvider.gitlab,
      branch: 'main',
      detail: 'Token is expired',
    ),
    "GitLab refused the push to 'main': Token is expired. Use another branch or a token with the Maintainer role.",
    ['main', 'Token is expired'],
  ),
  _Case(
    RemotePushRefused(
      provider: RemoteProvider.github,
      branch: 'main',
      detail: 'Token is expired',
    ),
    "GitHub refused the push to 'main': Token is expired. Check that the token has Contents: Read and write and the branch is not protected.",
    ['main', 'Token is expired'],
  ),
  _Case(
    RemotePushRefused(
      provider: RemoteProvider.gitea,
      branch: 'main',
      detail: 'Token is expired',
    ),
    "The server refused the push to 'main': Token is expired. Check that the token has write:repository and the branch is not protected.",
    ['main', 'Token is expired'],
  ),
  _Case(
    SyncKeptChanging(),
    'The remote kept changing during sync; will retry later.',
    [],
  ),
  _Case(UnknownSyncProblem(detail: 'disk full'), 'disk full', ['disk full']),
  _Case(UnknownSyncProblem(), 'Something went wrong.', []),
  _Case(UnknownSyncProblem(detail: ''), 'Something went wrong.', []),
];

void main() {
  group('syncProblemText in English', () {
    for (final c in _cases) {
      test('${c.problem.runtimeType}: ${c.english}', () {
        expect(syncProblemText(enL10n, c.problem), c.english);
      });
    }
  });

  group('syncProblemText in every shipped language', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);
      for (final c in _cases) {
        test('$locale: ${c.problem.runtimeType} shows ${c.shown}', () {
          final text = syncProblemText(l10n, c.problem);

          expect(text, isNotEmpty);
          for (final value in c.shown) {
            expect(text, contains(value));
          }
        });
      }
    }

    test('every variant, reason, change and provider is in the cases', () {
      final types = {for (final c in _cases) c.problem.runtimeType};
      final reasons = {
        for (final c in _cases)
          if (c.problem case RemoteUnreachable(:final reason)) reason,
      };
      final changes = {
        for (final c in _cases)
          if (c.problem case RemoteRepositoryChanged(:final change)) change,
      };

      expect(types.length, 15);
      expect(reasons, UnreachableReason.values.toSet());
      expect(changes, RepositoryChange.values.toSet());
    });
  });

  group('syncStatusText', () {
    final now = DateTime(2026, 9, 16, 12, 0);

    String text(SyncStatus status) => syncStatusText(enL10n, status, now);

    SyncStatus idle({int dirty = 0, DateTime? pushed, DateTime? pulled}) =>
        SyncStatus(
          state: SyncState.idle,
          dirtyCount: dirty,
          lastPushAt: pushed,
          lastPullAt: pulled,
        );

    test('covers every state', () {
      expect(
        text(const SyncStatus(state: SyncState.syncing, dirtyCount: 0)),
        'Syncing…',
      );
      expect(
        text(const SyncStatus(state: SyncState.offline, dirtyCount: 0)),
        'Offline',
      );
      expect(
        text(const SyncStatus(state: SyncState.offline, dirtyCount: 1)),
        'Offline · 1 change pending',
      );
      expect(
        text(const SyncStatus(state: SyncState.offline, dirtyCount: 2)),
        'Offline · 2 changes pending',
      );
      expect(
        text(const SyncStatus(state: SyncState.error, dirtyCount: 0)),
        'Sync failed',
      );
      expect(text(idle(dirty: 1)), '1 change pending');
      expect(text(idle(dirty: 3)), '3 changes pending');
      expect(text(idle()), 'Not synced yet');
    });

    test('a failure names its problem', () {
      expect(
        text(
          const SyncStatus(
            state: SyncState.error,
            dirtyCount: 0,
            lastProblem: RemoteBranchMissing(
              branch: 'main',
              repository: 'me/budget',
            ),
          ),
        ),
        "Sync failed: Branch 'main' was not found in me/budget.",
      );
      expect(
        text(
          const SyncStatus(
            state: SyncState.error,
            dirtyCount: 0,
            lastProblem: UnknownSyncProblem(detail: 'disk full'),
          ),
        ),
        'Sync failed: disk full',
      );
    });

    test('a failure without a text of its own is plain "Sync failed"', () {
      for (final problem in const [
        UnknownSyncProblem(),
        UnknownSyncProblem(detail: ''),
      ]) {
        expect(
          text(
            SyncStatus(
              state: SyncState.error,
              dirtyCount: 0,
              lastProblem: problem,
            ),
          ),
          'Sync failed',
        );
      }
    });

    test('says how long ago the last sync was', () {
      expect(
        text(idle(pushed: now.subtract(const Duration(seconds: 30)))),
        'Synced just now',
      );
      expect(
        text(idle(pushed: now.subtract(const Duration(minutes: 1)))),
        'Synced 1 min ago',
      );
      expect(
        text(idle(pushed: now.subtract(const Duration(minutes: 5)))),
        'Synced 5 min ago',
      );
      expect(
        text(idle(pulled: now.subtract(const Duration(hours: 3)))),
        'Synced 3 h ago',
      );
      expect(
        text(idle(pushed: now.subtract(const Duration(days: 2)))),
        'Synced 2 d ago',
      );
    });

    test('the most recent of pull and push counts', () {
      final status = idle(
        pulled: now.subtract(const Duration(minutes: 1)),
        pushed: now.subtract(const Duration(hours: 1)),
      );

      expect(text(status), 'Synced 1 min ago');
    });

    test('pending changes win over how long ago it was', () {
      expect(
        text(idle(dirty: 2, pushed: now.subtract(const Duration(minutes: 5)))),
        '2 changes pending',
      );
    });
  });
}
