import 'package:flatplan/src/components/period_load_warning.dart';
import 'package:flatplan/src/storage/period_load_problem.dart';
import 'package:flatplan/src/storage/period_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/localized_app.dart';

PeriodLoadFailure _failure(
  String fileName, [
  PeriodLoadProblem problem = const PeriodNotAMapping(),
]) => PeriodLoadFailure(
  fileName: fileName,
  location: '/periods/$fileName',
  problem: problem,
);

Widget _wrap(Widget child) => localizedApp(Scaffold(body: child));

void main() {
  testWidgets('banner renders nothing when no files failed', (tester) async {
    await tester.pumpWidget(
      _wrap(PeriodLoadBanner(failures: const [], onViewDetails: () {})),
    );

    expect(find.byType(Card), findsNothing);
    expect(find.textContaining('could not be read'), findsNothing);
  });

  testWidgets('banner summarises a single unreadable file', (tester) async {
    await tester.pumpWidget(
      _wrap(
        PeriodLoadBanner(
          failures: [_failure('broken.yaml')],
          onViewDetails: () {},
        ),
      ),
    );

    expect(find.text('1 period file could not be read'), findsOneWidget);
  });

  testWidgets('banner pluralises and reports details on tap', (tester) async {
    var tapped = 0;
    await tester.pumpWidget(
      _wrap(
        PeriodLoadBanner(
          failures: [_failure('a.yaml'), _failure('b.yaml')],
          onViewDetails: () => tapped++,
        ),
      ),
    );

    expect(find.text('2 period files could not be read'), findsOneWidget);

    await tester.tap(find.text('View details'));
    await tester.pump();

    expect(tapped, 1);
  });

  testWidgets('failure list shows each filename with its error', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        PeriodLoadFailureList(
          failures: [
            _failure(
              '2026-03-march.yaml',
              const PeriodYamlInvalid(
                line: 4,
                column: 2,
                detail: 'bad indentation',
              ),
            ),
            _failure('list.yaml', const PeriodNotAMapping()),
          ],
        ),
      ),
    );

    expect(
      find.text(
        'These files are in the periods folder but could not be read. '
        'They are left untouched — fix or remove them and restart the app.',
      ),
      findsOneWidget,
    );
    expect(find.text('2026-03-march.yaml'), findsOneWidget);
    expect(find.text('line 4, column 2: bad indentation'), findsOneWidget);
    expect(find.text('list.yaml'), findsOneWidget);
    expect(find.text('top level is not a mapping'), findsOneWidget);
  });

  testWidgets('failure list renders nothing when there are no failures', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(const PeriodLoadFailureList(failures: [])));

    expect(find.byIcon(Icons.warning_amber_rounded), findsNothing);
  });
}
