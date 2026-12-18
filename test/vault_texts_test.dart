import 'package:flatplan/l10n/app_localizations.dart';
import 'package:flatplan/src/components/vault_texts.dart';
import 'package:flatplan/src/providers/repository_provider.dart';
import 'package:flatplan/src/providers/vaults_provider.dart';
import 'package:flatplan/src/storage/vault_access_problem.dart';
import 'package:flatplan/src/sync/sync_problem.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/localized_app.dart';

/// A problem, its English sentence and the values the sentence shows (every
/// one of them must survive translation).
class _Case {
  final VaultAccessProblem problem;
  final String english;
  final List<String> shown;

  const _Case(this.problem, this.english, this.shown);
}

const _cases = <_Case>[
  // The kind is carried so the problem says what it is about, but the
  // sentence does not name it.
  _Case(
    VaultKindUnsupported('teleport'),
    'This vault type is not supported in this version.',
    [],
  ),
  _Case(
    VaultSecretMissing(),
    'Sign in to this vault again in its settings.',
    [],
  ),
  _Case(
    VaultFolderMissing('/home/me/budget'),
    'The folder "/home/me/budget" could not be found. '
    'Choose it again in the vault settings.',
    ['/home/me/budget'],
  ),
  _Case(
    VaultFolderDenied(
      '/Users/me/budget',
      detail: 'FormatException: stale bookmark',
    ),
    'FlatPlan could not open "/Users/me/budget" '
    '(FormatException: stale bookmark). '
    'Choose the folder again in the vault settings.',
    ['/Users/me/budget', 'FormatException: stale bookmark'],
  ),
  // Fix 5: access refused without a platform message.
  _Case(
    VaultFolderDenied('/Users/me/budget'),
    'FlatPlan could not open "/Users/me/budget": access was denied. '
    'Choose the folder again in the vault settings.',
    ['/Users/me/budget'],
  ),
  _Case(
    VaultOpenFailed(detail: 'Bad state: bad endpoint'),
    'This vault could not be opened: Bad state: bad endpoint',
    ['Bad state: bad endpoint'],
  ),
  // Fix 6: the unreachable fallback reads like its sibling.
  _Case(VaultOpenFailed(), 'This vault could not be opened.', []),
];

void main() {
  group('vaultAccessProblemText in English', () {
    for (final c in _cases) {
      test('${c.problem.runtimeType}: ${c.english}', () {
        expect(vaultAccessProblemText(enL10n, c.problem), c.english);
      });
    }
  });

  group('vaultAccessProblemText in every shipped language', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);
      for (final c in _cases) {
        test('$locale: ${c.problem.runtimeType} shows ${c.shown}', () {
          final text = vaultAccessProblemText(l10n, c.problem);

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
        VaultKindUnsupported,
        VaultSecretMissing,
        VaultFolderMissing,
        VaultFolderDenied,
        VaultOpenFailed,
      });
    });
  });

  group('errorText', () {
    test('a vault that cannot be used says why', () {
      expect(
        errorText(enL10n, const VaultUnavailable(VaultFolderMissing('/gone'))),
        'The folder "/gone" could not be found. '
        'Choose it again in the vault settings.',
      );
    });

    test('a sync problem is named as the sync status names it', () {
      expect(
        errorText(
          enL10n,
          const RemoteBranchMissing(branch: 'main', repository: 'me/budget'),
        ),
        "Branch 'main' was not found in me/budget.",
      );
    });

    test('the last vault cannot be removed, without a "Bad state" prefix', () {
      expect(
        errorText(enL10n, LastVaultNotRemovable()),
        'The last vault cannot be removed.',
      );
    });

    test('any other error shows its own text', () {
      expect(errorText(enL10n, StateError('boom')), 'Bad state: boom');
      expect(errorText(enL10n, 'plain'), 'plain');
    });
  });

  group('the default vault name', () {
    for (final locale in AppLocalizations.supportedLocales) {
      test('$locale has one', () {
        expect(lookupAppLocalizations(locale).vaultsDefaultName, isNotEmpty);
      });
    }

    test('is "My budget" in English', () {
      expect(enL10n.vaultsDefaultName, 'My budget');
    });
  });
}
