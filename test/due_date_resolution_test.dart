import 'package:flatplan/src/logic/period_extensions.dart';
import 'package:flatplan/src/logic/period_stats.dart';
import 'package:flatplan/src/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final periodStart = DateTime(2026, 2, 1);

  test('exact due date passes through unchanged', () {
    final due = resolveDueDate(
      DueDate.exact(date: DateTime(2026, 2, 10)),
      periodStart: periodStart,
    );
    expect(due, DateTime(2026, 2, 10));
  });

  test('dayOfMonth resolves within the month the period starts in', () {
    final due = resolveDueDate(
      const DueDate.dayOfMonth(day: 27),
      periodStart: periodStart,
    );
    expect(due, DateTime(2026, 2, 27));
  });

  test('dayOfMonth before the period start shifts one month forward', () {
    // Period starts on the 15th; day 5 of its first month lands before it.
    final due = resolveDueDate(
      const DueDate.dayOfMonth(day: 5),
      periodStart: DateTime(2026, 2, 15),
    );
    expect(due, DateTime(2026, 3, 5));
  });

  test('dayOfMonth on the day the period starts is that day', () {
    // A period's start can carry the time it was created at.
    final due = resolveDueDate(
      const DueDate.dayOfMonth(day: 20),
      periodStart: DateTime(2026, 12, 20, 14, 30),
    );
    expect(due, DateTime(2026, 12, 20));
  });

  test('dayOfMonth past the end of a short month is its last day', () {
    DateTime due(int day, DateTime periodStart) =>
        resolveDueDate(DueDate.dayOfMonth(day: day), periodStart: periodStart);
    expect(due(31, DateTime(2027, 2, 1)), DateTime(2027, 2, 28));
    expect(due(30, DateTime(2028, 2, 1)), DateTime(2028, 2, 29));
    // The 30th is over when the period starts, so February's end is next.
    expect(due(30, DateTime(2027, 1, 31)), DateTime(2027, 2, 28));
    expect(due(31, DateTime(2027, 4, 10)), DateTime(2027, 4, 30));
  });

  test('an unpaid payment stays overdue after the month turns', () {
    // The period runs from 20 December to 19 January: its only 25th is in
    // December, whichever day it is read on.
    final start = DateTime(2026, 12, 20);
    final period = Period(
      id: 'december',
      name: 'December 26',
      startDate: start,
      baseCurrency: 'EUR',
      lastModified: start,
      categories: const [
        Category(
          id: 'bills',
          name: 'Bills',
          type: CategoryType.mandatoryExpense,
          plannedExpenses: [
            PlannedExpense(
              id: 'internet',
              description: 'Internet',
              amount: 30,
              dueDate: DueDate.dayOfMonth(day: 25),
            ),
          ],
        ),
      ],
    );
    PlannedExpenseStatus statusOn(DateTime now) => periodStatsFor(
      period: period,
      allPeriods: [period],
      now: now,
    ).categoryStats.single.plannedExpenseStatuses.single;

    expect(statusOn(DateTime(2026, 12, 24)), PlannedExpenseStatus.pending);
    expect(statusOn(DateTime(2026, 12, 31)), PlannedExpenseStatus.overdue);
    expect(statusOn(DateTime(2027, 1, 1)), PlannedExpenseStatus.overdue);
    expect(statusOn(DateTime(2027, 1, 10)), PlannedExpenseStatus.overdue);
  });
}
