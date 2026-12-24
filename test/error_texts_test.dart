import 'package:flatplan/src/components/error_texts.dart';
import 'package:flatplan/src/providers/repository_provider.dart';
import 'package:flatplan/src/providers/vaults_provider.dart';
import 'package:flatplan/src/storage/period_repository.dart';
import 'package:flatplan/src/storage/vault_access_problem.dart';
import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flatplan/src/sync/sync_problem.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/localized_app.dart';

void main() {
  group('errorText', () {
    test('a vault that cannot be used says why', () {
      expect(
        errorText(enL10n, const VaultUnavailable(VaultFolderMissing('/gone'))),
        'The folder "/gone" could not be found. '
        'Choose it again in the vault settings.',
      );
    });

    test('a vault folder gone during the session says so', () {
      expect(
        errorText(enL10n, const WorkspaceFolderMissing('/media/usb/budget')),
        'The folder "/media/usb/budget" could not be found. '
        'Choose it again in the vault settings.',
      );
    });

    test('a vault folder that lost its period files says so', () {
      expect(
        errorText(enL10n, const VaultFolderEmptied('/mnt/share/budget')),
        'The vault folder "/mnt/share/budget" has no period files any more. '
        'If it is on a disk or a network share, connect it again.',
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
}
