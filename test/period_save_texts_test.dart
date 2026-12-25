import 'package:flatplan/l10n/app_localizations.dart';
import 'package:flatplan/src/components/period_texts.dart';
import 'package:flatplan/src/storage/period_repository.dart';
import 'package:flatplan/src/storage/period_save_problem.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/localized_app.dart';

const _side = '2026-12-december.conflict-2026-12-24-1432.yaml';

PeriodSaveConflict _conflict(ConflictKind kind) => PeriodSaveConflict(
  periodId: 'p1',
  periodName: 'December 2026',
  fileName: '2026-12-december.yaml',
  sideFileName: _side,
  kind: kind,
);

void main() {
  group('periodSaveProblemText in English', () {
    test('names each reason as a clause', () {
      expect(
        periodSaveProblemText(
          enL10n,
          const PeriodSaveFolderMissing('/media/usb/budget'),
        ),
        'the vault folder "/media/usb/budget" cannot be found',
      );
      expect(
        periodSaveProblemText(
          enL10n,
          const PeriodSaveVaultEmptied('/mnt/share/budget'),
        ),
        'the vault folder "/mnt/share/budget" has no period files any more',
      );
      expect(
        periodSaveProblemText(enL10n, const PeriodSaveVaultUnavailable()),
        'the vault cannot be opened',
      );
      expect(
        periodSaveProblemText(
          enL10n,
          const PeriodSaveFailedWith('No space left on device'),
        ),
        'No space left on device',
      );
    });
  });

  group('periodSaveNoticeText in English', () {
    test('a conflict the app won names the side file', () {
      expect(
        periodSaveNoticeText(enL10n, _conflict(ConflictKind.keptMine)),
        '"December 2026" was also changed elsewhere. Your version is saved; '
        'the other one is kept in $_side.',
      );
    });

    test('a conflict the other version won says the change is kept', () {
      expect(
        periodSaveNoticeText(enL10n, _conflict(ConflictKind.keptTheirs)),
        '"December 2026" was changed elsewhere more recently, and that '
        'version is shown. Your change is kept in $_side.',
      );
    });

    test('a change saved aside names both files', () {
      expect(
        periodSaveNoticeText(enL10n, _conflict(ConflictKind.savedAside)),
        '2026-12-december.yaml could not be read or kept changing, so your '
        'change to "December 2026" was saved to $_side instead.',
      );
    });

    test('a failed save says why and that the change is kept', () {
      expect(
        periodSaveNoticeText(
          enL10n,
          const PeriodSaveFailed(
            periodId: 'p1',
            periodName: 'December 2026',
            problem: PeriodSaveFolderMissing('/media/usb/budget'),
          ),
        ),
        'Changes to "December 2026" could not be saved yet: the vault folder '
        '"/media/usb/budget" cannot be found. FlatPlan keeps them and tries '
        'again.',
      );
    });

    test('a vault that does not answer is said once', () {
      expect(
        periodSaveNoticeText(enL10n, const VaultNotResponding()),
        'The vault folder is not responding. FlatPlan keeps your changes and '
        'saves them when it answers.',
      );
    });

    test('a save and a change of the unsaved list say nothing', () {
      expect(
        periodSaveNoticeText(
          enL10n,
          const PeriodSaved('p1', debounced: true),
        ),
        isNull,
      );
      expect(
        periodSaveNoticeText(enL10n, const PeriodUnsavedChanged()),
        isNull,
      );
    });
  });

  group('in every shipped language', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);
      test('$locale: the notices carry the names and files', () {
        for (final kind in ConflictKind.values) {
          final text = periodSaveNoticeText(l10n, _conflict(kind))!;
          expect(text, contains('December 2026'));
          expect(text, contains(_side));
        }
        expect(
          periodSaveProblemText(l10n, const PeriodSaveFolderMissing('/x/y')),
          contains('/x/y'),
        );
      });
    }
  });
}
