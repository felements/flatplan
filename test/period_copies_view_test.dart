import 'package:flatplan/src/components/period_copies.dart';
import 'package:flatplan/src/components/period_save_banner.dart';
import 'package:flatplan/src/storage/period_repository.dart';
import 'package:flatplan/src/storage/period_save_problem.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/localized_app.dart';

PeriodCopy _copy({bool same = false}) => PeriodCopy(
  fileName: '2026-12-december.sync-conflict-20261224-143200-ABCDEF.yaml',
  location: '/home/me/FlatPlan/2026-12-december.sync-conflict.yaml',
  mainFileName: '2026-12-december.yaml',
  periodId: 'p1',
  periodName: 'December 2026',
  copyLastModified: DateTime(2026, 12, 24, 14, 32),
  mainLastModified: DateTime(2026, 12, 24, 14, 5),
  sameAsMain: same,
);

void main() {
  group('the copies notice', () {
    testWidgets('counts the copies and opens the list', (tester) async {
      var opened = 0;
      await tester.pumpWidget(
        localizedApp(
          Scaffold(
            body: PeriodCopiesBanner(
              copies: [_copy(), _copy(same: true)],
              onViewDetails: () => opened++,
            ),
          ),
        ),
      );

      expect(find.text('2 copies of period files are in the vault'), findsOne);
      await tester.tap(find.text('View copies'));
      expect(opened, 1);
    });

    testWidgets('is absent with no copies', (tester) async {
      await tester.pumpWidget(
        localizedApp(
          Scaffold(
            body: PeriodCopiesBanner(copies: const [], onViewDetails: () {}),
          ),
        ),
      );

      expect(find.textContaining('in the vault'), findsNothing);
    });
  });

  group('the list of copies', () {
    testWidgets('names each copy and what FlatPlan shows instead', (
      tester,
    ) async {
      await tester.pumpWidget(
        localizedApp(
          Scaffold(body: PeriodCopyList(copies: [_copy()], remote: false)),
        ),
      );

      expect(
        find.text('2026-12-december.sync-conflict-20261224-143200-ABCDEF.yaml'),
        findsOne,
      );
      expect(
        find.text(
          'Copy of "December 2026", changed December 24, 2:32 PM · FlatPlan '
          'shows 2026-12-december.yaml, changed December 24, 2:05 PM',
        ),
        findsOne,
      );
      expect(
        find.textContaining('delete the copy from the vault folder'),
        findsOne,
      );
      expect(find.textContaining('you can delete it'), findsNothing);
    });

    testWidgets('says when a copy holds the same data', (tester) async {
      await tester.pumpWidget(
        localizedApp(
          Scaffold(
            body: PeriodCopyList(copies: [_copy(same: true)], remote: false),
          ),
        ),
      );

      expect(
        find.text('Holds the same data as the period: you can delete it.'),
        findsOne,
      );
    });

    testWidgets('for a remote vault points at the repository', (tester) async {
      await tester.pumpWidget(
        localizedApp(
          Scaffold(body: PeriodCopyList(copies: [_copy()], remote: true)),
        ),
      );

      expect(
        find.textContaining(
          "delete the copy from the vault's folder on the server",
        ),
        findsOne,
      );
    });
  });

  testWidgets('the unsaved banner lists each period once with why', (
    tester,
  ) async {
    await tester.pumpWidget(
      localizedApp(
        const Scaffold(
          body: PeriodSaveFailureBanner(
            unsaved: [
              PeriodSaveFailed(
                periodId: 'p1',
                periodName: 'December 2026',
                problem: PeriodSaveFolderMissing('/media/usb/budget'),
              ),
              PeriodSaveFailed(
                periodId: 'p2',
                periodName: 'January 2027',
                problem: PeriodSaveFailedWith('No space left on device'),
              ),
            ],
          ),
        ),
      ),
    );

    expect(
      find.text(
        'Changes to "December 2026" are not saved yet: the vault folder '
        '"/media/usb/budget" cannot be found. FlatPlan keeps these changes and saves '
        'them when it can.',
      ),
      findsOne,
    );
    expect(
      find.text(
        'Changes to "January 2027" are not saved yet: No space left on '
        'device. FlatPlan keeps these changes and saves them when it can.',
      ),
      findsOne,
    );
  });
}
