import 'package:flatplan/l10n/app_localizations.dart';
import 'package:flatplan/src/components/connect_texts.dart';
import 'package:flatplan/src/providers/connect_problem.dart';
import 'package:flatplan/src/providers/remote_connect.dart';
import 'package:flatplan/src/sync/sync_problem.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/localized_app.dart';

/// A problem, its English sentence and the values the sentence shows (every
/// one of them must survive translation).
class _Case {
  final ConnectProblem problem;
  final String english;
  final List<String> shown;

  const _Case(this.problem, this.english, this.shown);
}

const _cases = <_Case>[
  _Case(ConnectAddressMissing(), 'Enter the server address first.', []),
  _Case(ConnectTokenMissing(), 'Enter an access token first.', []),
  // A rejected token, by provider.
  _Case(
    ConnectTokenRejected(RemoteProvider.gitea),
    'The server rejected this token. Check it and try again.',
    [],
  ),
  _Case(
    ConnectTokenRejected(RemoteProvider.github),
    'GitHub rejected this token. Check it and try again.',
    [],
  ),
  _Case(
    ConnectTokenRejected(RemoteProvider.gitlab),
    'GitLab rejected this token. Check it and try again.',
    [],
  ),
  _Case(
    ConnectCannotPush(),
    'You can read this repository but not push to it.',
    [],
  ),
  _Case(
    ConnectRepositoryArchived(),
    'This repository is archived, so nothing can be pushed to it.',
    [],
  ),
  // A token that can only read, by provider.
  _Case(
    ConnectTokenReadOnly(RemoteProvider.gitea),
    'This token can read but not write. '
    'Create a token with Repository: Read and Write.',
    [],
  ),
  _Case(
    ConnectTokenReadOnly(RemoteProvider.github),
    'This token can read but not write. '
    'Create a token with Contents: Read and write.',
    [],
  ),
  _Case(
    ConnectClassicTokenWithoutRepo(),
    'This classic token cannot reach private repositories. '
    'Create a fine-grained token with the button below.',
    [],
  ),
  _Case(
    ConnectLegacyTokenWithoutApi(),
    'This legacy token needs the "api" scope. Create a new token with '
    'that scope, or a fine-grained token with the permissions listed below.',
    [],
  ),
  // An address that cannot be used.
  _Case(
    ConnectNoGiteaApi('https://git.example.org'),
    'No Gitea or Forgejo API found at https://git.example.org. '
    'Check the address.',
    ['https://git.example.org'],
  ),
  _Case(
    ConnectServerRedirects('https://git.example.org'),
    'The server redirects to https://git.example.org. '
    'Use that address instead.',
    ['https://git.example.org'],
  ),
  _Case(
    ConnectServerTooOld('1.19.4', 20),
    'This server runs version 1.19.4; '
    'FlatPlan needs Gitea or Forgejo 1.20 or newer.',
    ['1.19.4', '20'],
  ),
  // A sync problem, named as the sync status names it.
  // Fix 2: the unreachable server says why, in the problem's own sentence.
  _Case(
    ConnectRemoteFailed(
      RemoteUnreachable(
        reason: UnreachableReason.network,
        host: 'git.example.org',
        detail: 'Connection refused',
      ),
    ),
    'Could not reach git.example.org: Connection refused',
    ['git.example.org', 'Connection refused'],
  ),
  _Case(
    ConnectRemoteFailed(
      RemoteRequestFailed(
        provider: RemoteProvider.gitea,
        status: 403,
        detail: 'forced 403',
      ),
    ),
    'forced 403',
    ['forced 403'],
  ),
  // R6: a server that gave no message reads as its status.
  _Case(
    ConnectRemoteFailed(
      RemoteRequestFailed(
        provider: RemoteProvider.gitea,
        status: 502,
        detail: '',
      ),
    ),
    'HTTP 502',
    ['502'],
  ),
  // A busy or rate-limited server: the wizard does not retry, so it does not
  // say "will retry later" as the sync status does.
  _Case(
    ConnectRemoteFailed(
      RemoteUnreachable(
        reason: UnreachableReason.busy,
        host: 'git.example.org',
        status: 503,
      ),
    ),
    'git.example.org answered 503. Try again in a moment.',
    ['git.example.org', '503'],
  ),
  _Case(
    ConnectRemoteFailed(
      RemoteUnreachable(
        reason: UnreachableReason.rateLimited,
        host: 'api.github.com',
      ),
    ),
    'GitHub asked FlatPlan to slow down. Try again in a moment.',
    [],
  ),
  _Case(
    ConnectRemoteFailed(
      RemoteRepositoryChanged(
        provider: RemoteProvider.github,
        change: RepositoryChange.missing,
        repository: 'alice/budget',
      ),
    ),
    'Repository alice/budget was not found, or the token cannot see it. '
    'It may have been renamed or deleted.',
    ['alice/budget'],
  ),
  _Case(
    ConnectRemoteFailed(
      RemoteBranchMissing(branch: 'main', repository: 'alice/budget'),
    ),
    "Branch 'main' was not found in alice/budget.",
    ['main', 'alice/budget'],
  ),
  _Case(ConnectUnexpected('boom'), 'Unexpected error: boom', ['boom']),
  // WebDAV.
  _Case(
    ConnectWebDavFieldMissing(WebDavField.address),
    'Enter the folder address first.',
    [],
  ),
  _Case(
    ConnectWebDavFieldMissing(WebDavField.user),
    'Enter the user name.',
    [],
  ),
  _Case(
    ConnectWebDavFieldMissing(WebDavField.password),
    'Enter the app password.',
    [],
  ),
  _Case(
    ConnectWebDavAddressInvalid(),
    "This is not a folder address. Start it with https:// and the server's name.",
    ['https://'],
  ),
  _Case(
    ConnectWebDavCredentialsRejected(),
    'The server rejected this user name or app password. Check them and try again.',
    [],
  ),
  _Case(
    ConnectWebDavNotWebDav('https://cloud.example.com/Budget/'),
    'No WebDAV folder answers at https://cloud.example.com/Budget/. Check the address.',
    ['https://cloud.example.com/Budget/'],
  ),
  _Case(
    ConnectWebDavRedirects('https://cloud.example.com/dav/Budget/', sameHost: true),
    'This address redirects to https://cloud.example.com/dav/Budget/.',
    ['https://cloud.example.com/dav/Budget/'],
  ),
  _Case(
    ConnectWebDavRedirects('https://elsewhere.example/Budget/', sameHost: false),
    'This address redirects to https://elsewhere.example/Budget/.',
    ['https://elsewhere.example/Budget/'],
  ),
  _Case(
    ConnectWebDavReadOnly(),
    'This account can read the folder but not change files in it.',
    [],
  ),
  _Case(
    ConnectWebDavUnsafe(WebDavUnsafeReason.ignoresIfNoneMatch),
    'The server overwrites a file that already exists. '
    'FlatPlan cannot sync with this server safely.',
    [],
  ),
  _Case(
    ConnectWebDavUnsafe(WebDavUnsafeReason.ignoresIfMatch),
    'The server ignores file versions when changing a file. '
    'FlatPlan cannot sync with this server safely.',
    [],
  ),
  _Case(
    ConnectWebDavUnsafe(WebDavUnsafeReason.hidesDotFiles),
    'The server does not list files whose names start with a dot. '
    'FlatPlan cannot sync with this server safely.',
    [],
  ),
  _Case(
    ConnectWebDavUnsafe(WebDavUnsafeReason.noVersions),
    'The server gives no file versions (ETags). '
    'FlatPlan cannot sync with this server safely.',
    [],
  ),
  _Case(
    ConnectWebDavUnsafe(WebDavUnsafeReason.weakVersions),
    'The server gives only weak file versions, often because its clock is behind. '
    'FlatPlan cannot sync with this server safely.',
    [],
  ),
  _Case(
    ConnectWebDavUnsafe(WebDavUnsafeReason.tagsDiffer),
    'The server gives different versions for the same file. '
    'FlatPlan cannot sync with this server safely.',
    [],
  ),
  _Case(
    ConnectWebDavUnsafe(WebDavUnsafeReason.refusesCurrentVersion),
    'The server refuses changes to a file at its current version. '
    'FlatPlan cannot sync with this server safely.',
    [],
  ),
  _Case(
    ConnectWebDavParentMissing('cloud.example.com · Budget'),
    'The folder cloud.example.com · Budget does not exist either. Check the address.',
    ['cloud.example.com · Budget'],
  ),
  _Case(
    ConnectWebDavMarkerMissing(),
    "This folder does not hold this vault's marker file. "
    'Use the account the vault was created with.',
    [],
  ),
];

class _FolderCase {
  final FolderCheck check;
  final String english;
  final List<String> shown;

  const _FolderCase(this.check, this.english, this.shown);
}

const _folderCases = <_FolderCase>[
  _FolderCase(FolderCheck.checking(), 'Checking folder…', []),
  _FolderCase(
    FolderCheck.periodFiles(1, first: '2026-01', last: '2026-01'),
    '1 period file found',
    ['1'],
  ),
  _FolderCase(
    FolderCheck.periodFiles(2, first: '2026-01', last: '2026-02'),
    '2 period files found',
    ['2'],
  ),
  _FolderCase(
    FolderCheck.empty(),
    'No period files here yet, they will be created on first sync',
    [],
  ),
  _FolderCase(
    FolderCheck.missing(),
    'Folder not found, it will be created on first sync',
    [],
  ),
  _FolderCase(
    FolderCheck.newRepository(),
    'New repository, the branch will be created on first sync',
    [],
  ),
  _FolderCase(
    FolderCheck.error(
      ConnectRemoteFailed(RemoteNotAFolder(path: 'budget/notes.md')),
    ),
    "'budget/notes.md' is a file, not a folder.",
    ['budget/notes.md'],
  ),
  _FolderCase(
    FolderCheck.error(ConnectTokenRejected(RemoteProvider.gitea)),
    'The server rejected this token. Check it and try again.',
    [],
  ),
  _FolderCase(FolderCheck.error(), 'Could not read the folder', []),
];

void main() {
  group('connectProblemText in English', () {
    for (final c in _cases) {
      test('${c.problem.runtimeType}: ${c.english}', () {
        expect(connectProblemText(enL10n, c.problem), c.english);
      });
    }
  });

  group('connectProblemText in every shipped language', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);
      for (final c in _cases) {
        test('$locale: ${c.problem.runtimeType} shows ${c.shown}', () {
          final text = connectProblemText(l10n, c.problem);

          expect(text, isNotEmpty);
          for (final value in c.shown) {
            expect(text, contains(value));
          }
        });
      }
    }

    test('every variant is in the cases', () {
      final types = {for (final c in _cases) c.problem.runtimeType};

      expect(types, {
        ConnectAddressMissing,
        ConnectTokenMissing,
        ConnectTokenRejected,
        ConnectCannotPush,
        ConnectRepositoryArchived,
        ConnectTokenReadOnly,
        ConnectClassicTokenWithoutRepo,
        ConnectLegacyTokenWithoutApi,
        ConnectNoGiteaApi,
        ConnectServerRedirects,
        ConnectServerTooOld,
        ConnectRemoteFailed,
        ConnectUnexpected,
        ConnectWebDavFieldMissing,
        ConnectWebDavAddressInvalid,
        ConnectWebDavCredentialsRejected,
        ConnectWebDavNotWebDav,
        ConnectWebDavRedirects,
        ConnectWebDavReadOnly,
        ConnectWebDavUnsafe,
        ConnectWebDavParentMissing,
        ConnectWebDavMarkerMissing,
      });
      expect(
        {
          for (final c in _cases)
            if (c.problem case ConnectWebDavUnsafe(:final reason)) reason,
        },
        WebDavUnsafeReason.values.toSet(),
      );
      expect(
        {
          for (final c in _cases)
            if (c.problem case ConnectWebDavFieldMissing(:final field)) field,
        },
        WebDavField.values.toSet(),
      );
    });
  });

  group('folderCheckText in English', () {
    for (final c in _folderCases) {
      test('${c.check.kind}: ${c.english}', () {
        expect(folderCheckText(enL10n, c.check), c.english);
      });
    }
  });

  group('folderCheckText in every shipped language', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);
      for (final c in _folderCases) {
        test('$locale: ${c.check.kind} shows ${c.shown}', () {
          final text = folderCheckText(l10n, c.check);

          expect(text, isNotEmpty);
          for (final value in c.shown) {
            expect(text, contains(value));
          }
        });
      }
    }

    test('every kind of check is in the cases', () {
      final kinds = {for (final c in _folderCases) c.check.kind};

      expect(kinds, FolderCheckKind.values.toSet());
    });
  });

  group('gitHubListHintText', () {
    test('says how to reach a public repository', () {
      expect(
        gitHubListHintText(enL10n, GitHubListHint.publicRepository),
        'Public repository? Paste owner/repo.',
      );
    });

    test('says why the list is empty', () {
      expect(
        gitHubListHintText(enL10n, GitHubListHint.noPrivateRepositories),
        'This token has no private repositories. Pick one under Repository '
        'access when creating the token, or paste owner/repo.',
      );
    });

    for (final locale in AppLocalizations.supportedLocales) {
      for (final hint in GitHubListHint.values) {
        test('$locale: $hint is not empty', () {
          expect(
            gitHubListHintText(lookupAppLocalizations(locale), hint),
            isNotEmpty,
          );
        });
      }
    }
  });
}
