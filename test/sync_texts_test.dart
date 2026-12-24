import 'package:flatplan/l10n/app_localizations.dart';
import 'package:flatplan/src/components/sync_texts.dart';
import 'package:flatplan/src/sync/sync_problem.dart';
import 'package:flatplan/src/sync/sync_status.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/localized_app.dart';

/// A problem, its English sentence and the values the sentence shows (every
/// one of them must survive translation).
class _Case {
  /// Tells the case apart in a test name; no two cases share one.
  final String name;
  final SyncProblem problem;
  final String english;
  final List<String> shown;

  const _Case(this.name, this.problem, this.english, this.shown);
}

const _host = 'git.example.org';

const _cases = <_Case>[
  // Unreachable, by reason.
  _Case(
    'unreachable: TLS',
    RemoteUnreachable(
      reason: UnreachableReason.tls,
      host: _host,
      detail: 'Connection refused',
    ),
    'Secure connection to git.example.org failed: Connection refused',
    [_host, 'Connection refused'],
  ),
  _Case(
    'unreachable: timeout',
    RemoteUnreachable(
      reason: UnreachableReason.timeout,
      host: _host,
      seconds: 30,
    ),
    'git.example.org did not answer within 30 s.',
    [_host, '30'],
  ),
  _Case(
    'unreachable: network',
    RemoteUnreachable(
      reason: UnreachableReason.network,
      host: _host,
      detail: 'Connection refused',
    ),
    'Could not reach git.example.org: Connection refused',
    [_host, 'Connection refused'],
  ),
  _Case(
    'unreachable: busy',
    RemoteUnreachable(reason: UnreachableReason.busy, host: _host, status: 503),
    'git.example.org answered 503; will retry later.',
    [_host, '503'],
  ),
  _Case(
    'unreachable: rate limited',
    RemoteUnreachable(
      reason: UnreachableReason.rateLimited,
      host: 'api.github.com',
    ),
    'GitHub asked FlatPlan to slow down; will retry later.',
    [],
  ),
  // A rejected token, by provider and with a reason.
  _Case(
    'token rejected: GitLab',
    RemoteAuthRejected(provider: RemoteProvider.gitlab),
    'GitLab rejected the token. Replace it in the vault settings.',
    [],
  ),
  _Case(
    'token rejected: GitHub',
    RemoteAuthRejected(provider: RemoteProvider.github),
    'GitHub rejected the token. Replace it in the vault settings.',
    [],
  ),
  _Case(
    'token rejected: Gitea',
    RemoteAuthRejected(provider: RemoteProvider.gitea),
    'The server rejected the token. Replace it in the vault settings.',
    [],
  ),
  _Case(
    'token rejected: with a reason',
    RemoteAuthRejected(
      provider: RemoteProvider.gitlab,
      reason: 'Token is expired',
    ),
    'GitLab rejected the token: Token is expired. Replace it in the vault settings.',
    ['Token is expired'],
  ),
  _Case(
    'token rejected: with a reason, GitHub',
    RemoteAuthRejected(
      provider: RemoteProvider.github,
      reason: 'Bad credentials',
    ),
    'GitHub rejected the token: Bad credentials. Replace it in the vault settings.',
    ['Bad credentials'],
  ),
  _Case(
    'token rejected: with a reason, Gitea / Forgejo',
    RemoteAuthRejected(
      provider: RemoteProvider.gitea,
      reason: 'token does not exist',
    ),
    'The server rejected the token: token does not exist. Replace it in the vault settings.',
    ['token does not exist'],
  ),
  _Case(
    'certificate rejected',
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
    'request failed: with a message',
    RemoteRequestFailed(
      provider: RemoteProvider.gitlab,
      status: 400,
      detail: 'Connection refused',
    ),
    'Connection refused',
    ['Connection refused'],
  ),
  _Case(
    'request failed: without a message',
    RemoteRequestFailed(provider: RemoteProvider.gitea, status: 503),
    'HTTP 503',
    ['503'],
  ),
  _Case(
    'request failed: with an empty message',
    RemoteRequestFailed(
      provider: RemoteProvider.gitlab,
      status: 500,
      detail: '',
    ),
    'HTTP 500',
    ['500'],
  ),
  // An answer that could not be read, by provider.
  _Case(
    'unexpected answer: GitLab',
    RemoteUnexpectedAnswer(
      provider: RemoteProvider.gitlab,
      detail: 'Connection refused',
    ),
    'Unexpected answer from GitLab: Connection refused',
    ['Connection refused'],
  ),
  _Case(
    'unexpected answer: GitHub',
    RemoteUnexpectedAnswer(
      provider: RemoteProvider.github,
      detail: 'Connection refused',
    ),
    'Unexpected answer from GitHub: Connection refused',
    ['Connection refused'],
  ),
  _Case(
    'unexpected answer: Gitea',
    RemoteUnexpectedAnswer(
      provider: RemoteProvider.gitea,
      detail: 'Connection refused',
    ),
    'Unexpected answer from the server: Connection refused',
    ['Connection refused'],
  ),
  _Case(
    'unexpected answer: S3',
    RemoteUnexpectedAnswer(
      provider: RemoteProvider.s3,
      detail: 'not a listing of this bucket',
    ),
    'Unexpected answer from the server: not a listing of this bucket',
    ['not a listing of this bucket'],
  ),
  _Case(
    'blob id missing',
    RemoteBlobIdMissing(path: '2026-05.yaml'),
    'GitLab did not return a blob id for 2026-05.yaml',
    ['2026-05.yaml'],
  ),
  // A redirect, by provider, with and without where to.
  _Case(
    'redirect: GitHub, with a target',
    RemoteRedirected(
      provider: RemoteProvider.github,
      status: 301,
      location: 'https://git.example.org/new/budget',
    ),
    'GitHub redirects to https://git.example.org/new/budget.',
    ['https://git.example.org/new/budget'],
  ),
  _Case(
    'redirect: Gitea, with a target',
    RemoteRedirected(
      provider: RemoteProvider.gitea,
      status: 301,
      location: 'https://git.example.org/new/budget',
    ),
    'The server redirects to https://git.example.org/new/budget.',
    ['https://git.example.org/new/budget'],
  ),
  _Case(
    'redirect: GitLab, with a target',
    RemoteRedirected(
      provider: RemoteProvider.gitlab,
      status: 301,
      location: 'https://git.example.org/new/budget',
    ),
    'The server redirects to https://git.example.org/new/budget.',
    ['https://git.example.org/new/budget'],
  ),
  _Case(
    'redirect: GitHub, without a target',
    RemoteRedirected(provider: RemoteProvider.github, status: 503),
    'GitHub answered HTTP 503 without saying where to.',
    ['503'],
  ),
  _Case(
    'redirect: Gitea, without a target',
    RemoteRedirected(provider: RemoteProvider.gitea, status: 503),
    'The server answered HTTP 503 without saying where to.',
    ['503'],
  ),
  _Case(
    'redirect: S3, with a target',
    RemoteRedirected(
      provider: RemoteProvider.s3,
      status: 307,
      location: 'https://family-budget.s3.eu-west-3.amazonaws.com/',
    ),
    'The server redirects to https://family-budget.s3.eu-west-3.amazonaws.com/.',
    ['https://family-budget.s3.eu-west-3.amazonaws.com/'],
  ),
  _Case(
    'redirect: S3, without a target',
    RemoteRedirected(provider: RemoteProvider.s3, status: 307),
    'The server answered HTTP 307 without saying where to.',
    ['307'],
  ),
  _Case(
    'redirect: GitLab, without a target',
    RemoteRedirected(provider: RemoteProvider.gitlab, status: 503),
    'The server answered HTTP 503 without saying where to.',
    ['503'],
  ),
  // The repository changed, by change and provider.
  _Case(
    'repository: renamed',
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
    'repository: moved',
    RemoteRepositoryChanged(
      provider: RemoteProvider.github,
      change: RepositoryChange.moved,
      repository: 'me/budget',
    ),
    'me/budget has moved. Create a new vault for it.',
    ['me/budget'],
  ),
  _Case(
    'repository: missing, Gitea',
    RemoteRepositoryChanged(
      provider: RemoteProvider.gitea,
      change: RepositoryChange.missing,
      repository: 'me/budget',
    ),
    'Repository me/budget was not found. It may have been renamed or deleted.',
    ['me/budget'],
  ),
  _Case(
    'repository: missing, GitLab',
    RemoteRepositoryChanged(
      provider: RemoteProvider.gitlab,
      change: RepositoryChange.missing,
      repository: 'me/budget',
    ),
    'Repository me/budget was not found. It may have been renamed or deleted.',
    ['me/budget'],
  ),
  _Case(
    'repository: missing, GitHub',
    RemoteRepositoryChanged(
      provider: RemoteProvider.github,
      change: RepositoryChange.missing,
      repository: 'me/budget',
    ),
    'Repository me/budget was not found, or the token cannot see it. It may have been renamed or deleted.',
    ['me/budget'],
  ),
  _Case(
    'repository: replaced',
    RemoteRepositoryChanged(
      provider: RemoteProvider.gitea,
      change: RepositoryChange.replaced,
      repository: 'me/budget',
    ),
    'me/budget is no longer the repository this vault was created with. Create a new vault.',
    ['me/budget'],
  ),
  _Case(
    'repository: archived',
    RemoteRepositoryArchived(repository: 'me/budget'),
    'me/budget is archived on GitHub, so nothing can be pushed to it.',
    ['me/budget'],
  ),
  _Case(
    'branch missing',
    RemoteBranchMissing(branch: 'main', repository: 'me/budget'),
    "Branch 'main' was not found in me/budget.",
    ['main', 'me/budget'],
  ),
  _Case(
    'not a folder',
    RemoteNotAFolder(path: 'budget'),
    "'budget' is a file, not a folder.",
    ['budget'],
  ),
  _Case(
    'partial listing',
    RemotePartialListing(folder: 'budget'),
    "GitHub listed 'budget' only in part, so FlatPlan will not sync it.",
    ['budget'],
  ),
  // A refused push, by provider.
  _Case(
    'push refused: GitLab',
    RemotePushRefused(
      provider: RemoteProvider.gitlab,
      branch: 'main',
      detail: 'Token is expired',
    ),
    "GitLab refused the push to 'main': Token is expired. Use another branch or a token with the Maintainer role.",
    ['main', 'Token is expired'],
  ),
  _Case(
    'push refused: GitHub',
    RemotePushRefused(
      provider: RemoteProvider.github,
      branch: 'main',
      detail: 'Token is expired',
    ),
    "GitHub refused the push to 'main': Token is expired. Check that the token has Contents: Read and write and the branch is not protected.",
    ['main', 'Token is expired'],
  ),
  _Case(
    'push refused: Gitea',
    RemotePushRefused(
      provider: RemoteProvider.gitea,
      branch: 'main',
      detail: 'Token is expired',
    ),
    "The server refused the push to 'main': Token is expired. Check that the token has write:repository and the branch is not protected.",
    ['main', 'Token is expired'],
  ),
  // WebDAV.
  _Case(
    'credentials rejected: WebDAV',
    RemoteAuthRejected(provider: RemoteProvider.webdav),
    'The server rejected the user name or app password. Replace them in the vault settings.',
    [],
  ),
  _Case(
    'unexpected answer: WebDAV',
    RemoteUnexpectedAnswer(provider: RemoteProvider.webdav, detail: 'no multistatus'),
    'Unexpected answer from the server: no multistatus',
    ['no multistatus'],
  ),
  _Case(
    'redirect: WebDAV, with a target',
    RemoteRedirected(
      provider: RemoteProvider.webdav,
      status: 301,
      location: 'https://cloud.example.com/dav/Budget/',
    ),
    'The server redirects to https://cloud.example.com/dav/Budget/.',
    ['https://cloud.example.com/dav/Budget/'],
  ),
  _Case(
    'redirect: WebDAV, without a target',
    RemoteRedirected(provider: RemoteProvider.webdav, status: 302),
    'The server answered HTTP 302 without saying where to.',
    ['302'],
  ),
  _Case(
    'WebDAV folder missing',
    WebDavFolderMissing(folder: 'cloud.example.com · Budget'),
    'The folder cloud.example.com · Budget is not on the server. '
    'If it is on a disk that is not mounted, mount the disk.',
    ['cloud.example.com · Budget'],
  ),
  _Case(
    'WebDAV vault marker missing',
    WebDavVaultMarkerMissing(marker: '.flatplan-vault-0123456789abcdef'),
    "The folder no longer holds this vault's marker file "
    '.flatplan-vault-0123456789abcdef. If the folder is on a disk that is '
    "not mounted, mount the disk. Otherwise, open the vault's settings and "
    'check the folder; do not remove the vault, it holds the changes not yet synced.',
    ['.flatplan-vault-0123456789abcdef'],
  ),
  _Case(
    'WebDAV version missing',
    WebDavVersionMissing(name: '2026-05.yaml'),
    'The server gave no version (ETag) for 2026-05.yaml, so FlatPlan cannot sync it safely.',
    ['2026-05.yaml'],
  ),
  _Case(
    'WebDAV versions weak',
    WebDavVersionsWeak(name: '2026-05.yaml'),
    'The server keeps giving a weak version for 2026-05.yaml, often because '
    'its clock is behind. FlatPlan will try again later.',
    ['2026-05.yaml'],
  ),
  _Case(
    'WebDAV file not text',
    WebDavFileUnusable(name: 'photo.jpg', reason: WebDavFileProblem.notText),
    'photo.jpg is not a text file. Move it out of the vault folder.',
    ['photo.jpg'],
  ),
  _Case(
    'WebDAV file too large',
    WebDavFileUnusable(name: 'big.yaml', reason: WebDavFileProblem.tooLarge),
    'big.yaml is larger than 4 MB. Move it out of the vault folder.',
    ['big.yaml', '4'],
  ),
  _Case(
    'WebDAV file name refused',
    WebDavFileUnusable(name: r'a\b', reason: WebDavFileProblem.badName),
    r'FlatPlan cannot store a file named a\b. Rename it on the server.',
    [r'a\b'],
  ),
  _Case(
    'WebDAV write refused',
    WebDavWriteRefused(status: 403),
    'The server refused to change files in this folder (HTTP 403). '
    'Check that the account may write there.',
    ['403'],
  ),
  _Case(
    'WebDAV storage full',
    WebDavStorageFull(),
    'The server has no space left for this folder.',
    [],
  ),
  _Case(
    'kept changing',
    SyncKeptChanging(),
    'The remote kept changing during sync; will retry later.',
    [],
  ),
  _Case(
    'unknown: with a detail',
    UnknownSyncProblem(detail: 'disk full'),
    'disk full',
    ['disk full'],
  ),
  _Case(
    'unknown: without a detail',
    UnknownSyncProblem(),
    'Something went wrong.',
    [],
  ),
  _Case(
    'unknown: with an empty detail',
    UnknownSyncProblem(detail: ''),
    'Something went wrong.',
    [],
  ),
];

void main() {
  group('syncProblemText in English', () {
    for (final c in _cases) {
      test('${c.name}: ${c.english}', () {
        expect(syncProblemText(enL10n, c.problem), c.english);
      });
    }
  });

  group('syncProblemText in every shipped language', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);
      for (final c in _cases) {
        test('$locale: ${c.name} shows ${c.shown}', () {
          final text = syncProblemText(l10n, c.problem);

          expect(text, isNotEmpty);
          for (final value in c.shown) {
            expect(text, contains(value));
          }
        });
      }
    }

    test('no two cases share a name', () {
      final names = [for (final c in _cases) c.name];

      expect(names.toSet().length, names.length);
    });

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

      expect(types.length, 22);
      expect(reasons, UnreachableReason.values.toSet());
      expect(changes, RepositoryChange.values.toSet());
    });

    test('every variant whose sentence depends on the provider has a case '
        'per provider', () {
      final providersOf = <Type, Set<RemoteProvider>>{};
      for (final c in _cases) {
        final provider = switch (c.problem) {
          RemoteAuthRejected(:final provider) ||
          RemoteUnexpectedAnswer(:final provider) ||
          RemoteRedirected(:final provider) ||
          RemoteRepositoryChanged(:final provider) ||
          RemotePushRefused(:final provider) => provider,
          _ => null,
        };
        if (provider != null) {
          (providersOf[c.problem.runtimeType] ??= {}).add(provider);
        }
      }

      expect(providersOf.keys.toSet(), {
        RemoteAuthRejected,
        RemoteUnexpectedAnswer,
        RemoteRedirected,
        RemoteRepositoryChanged,
        RemotePushRefused,
      });
      // S3 names a refused key, a changed folder and a refused write with
      // problems of its own (S3KeyRejected, S3FolderChanged,
      // S3AccessDenied), so it never raises these three. WebDAV has no
      // repository and no push to refuse: it never raises those two.
      const notRaised = {
        RemoteAuthRejected: {RemoteProvider.s3},
        RemoteRepositoryChanged: {RemoteProvider.s3, RemoteProvider.webdav},
        RemotePushRefused: {RemoteProvider.s3, RemoteProvider.webdav},
      };
      for (final MapEntry(key: type, value: providers) in providersOf.entries) {
        expect(
          providers,
          RemoteProvider.values.toSet().difference(notRaised[type] ?? {}),
          reason: '$type',
        );
      }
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

    test('a server error without a message shows its HTTP status', () {
      expect(
        text(
          const SyncStatus(
            state: SyncState.error,
            dirtyCount: 0,
            lastProblem: RemoteRequestFailed(
              provider: RemoteProvider.gitlab,
              status: 500,
              detail: '',
            ),
          ),
        ),
        'Sync failed: HTTP 500',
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
