import 'package:flatplan/l10n/app_localizations.dart';
import 'package:flatplan/src/components/period_texts.dart';
import 'package:flatplan/src/storage/period_load_problem.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/localized_app.dart';

/// A problem, its English text, and the values every language must show.
typedef _Case = (PeriodLoadProblem problem, String english, List<String> shown);

const _cases = <_Case>[
  (
    PeriodYamlInvalid(line: 4, column: 2, detail: 'bad indentation'),
    'line 4, column 2: bad indentation',
    ['4', '2', 'bad indentation'],
  ),
  (PeriodNotAMapping(), 'top level is not a mapping', []),
  (
    PeriodFieldMissing('name', line: 9),
    'line 9: missing field "name"',
    ['9', 'name'],
  ),
  (
    PeriodFieldInvalid('start_date', line: 5, detail: 'Invalid date format'),
    'line 5: invalid field "start_date": Invalid date format',
    ['5', 'start_date', 'Invalid date format'],
  ),
  (
    PeriodUnreadable(detail: 'Permission denied'),
    'Permission denied',
    ['Permission denied'],
  ),
];

void main() {
  group('periodLoadProblemText in English', () {
    for (final (problem, english, _) in _cases) {
      test('$problem reads "$english"', () {
        expect(periodLoadProblemText(enL10n, problem), english);
      });
    }
  });

  group('periodLoadProblemText in every shipped language', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);
      for (final (problem, _, shown) in _cases) {
        test('$locale: $problem shows $shown', () {
          final text = periodLoadProblemText(l10n, problem);

          expect(text, isNotEmpty);
          for (final value in shown) {
            expect(text, contains(value));
          }
        });
      }

      test('$locale: a line number is not grouped like an amount', () {
        const problem = PeriodYamlInvalid(line: 1234, column: 2, detail: 'bad');
        expect(periodLoadProblemText(l10n, problem), contains('1234'));
      });
    }

    test('every variant is in the cases', () {
      expect(
        {for (final (problem, _, _) in _cases) problem.runtimeType},
        {
          PeriodYamlInvalid,
          PeriodNotAMapping,
          PeriodFieldMissing,
          PeriodFieldInvalid,
          PeriodUnreadable,
        },
      );
    });
  });
}
