import 'package:flatplan/src/components/period_texts.dart';
import 'package:flatplan/src/storage/period_load_problem.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/localized_app.dart';

void main() {
  group('periodLoadProblemText', () {
    const cases = <(PeriodLoadProblem, String)>[
      (
        PeriodYamlInvalid(line: 4, column: 2, detail: 'bad indentation'),
        'line 4, column 2: bad indentation',
      ),
      (PeriodNotAMapping(), 'top level is not a mapping'),
      (PeriodFieldMissing('name'), 'missing field "name"'),
      (
        PeriodFieldInvalid('start_date', detail: 'Invalid date format'),
        'invalid field "start_date": Invalid date format',
      ),
      (PeriodUnreadable(detail: 'Permission denied'), 'Permission denied'),
    ];
    for (final (problem, text) in cases) {
      test('$problem reads "$text"', () {
        expect(periodLoadProblemText(enL10n, problem), text);
      });
    }

    test('a line number is not grouped like an amount', () {
      const problem = PeriodYamlInvalid(line: 1234, column: 2, detail: 'bad');
      expect(
        periodLoadProblemText(enL10n, problem),
        'line 1234, column 2: bad',
      );
    });
  });
}
