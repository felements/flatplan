import '../models/models.dart';

/// Default period length in days when no subsequent period exists.
const int defaultPeriodLengthDays = 30;

/// Whole calendar days from [from] to [to], ignoring the time of day.
///
/// `to.difference(from).inDays` cannot do this job. It truncates, so a
/// period ending 20 calendar days from now reads as 19 when `now` carries
/// any time of day at all — which it does, since `DateTime.now()` is
/// stamped onto a period's start date whenever the date picker is left
/// untouched. It is also local-time arithmetic, so a span crossing a
/// spring-forward is an hour short and loses another whole day.
///
/// Both errors shrink the count, and every figure divided by it —
/// the daily allowance, the projection, the trips left — is inflated in
/// the "you can spend more" direction as a result, the opposite of what
/// these insights are for.
///
/// Rebuilding both ends as UTC midnights drops the time of day and takes
/// the arithmetic out of any zone with a DST rule, so the answer is the
/// plain difference in calendar dates. Negative when [to] precedes [from].
int wholeDaysBetween(DateTime from, DateTime to) {
  final f = DateTime.utc(from.year, from.month, from.day);
  final t = DateTime.utc(to.year, to.month, to.day);
  return t.difference(f).inDays;
}

/// Returns the effective end date for [period] given the full [allPeriods] list.
///
/// If a subsequent period exists (sorted by `startDate`), returns
/// `nextPeriod.startDate - 1 day`. Otherwise returns
/// `period.startDate + 30 days`.
DateTime effectiveEndDate(Period period, List<Period> allPeriods) {
  // Work on a copy sorted ascending by startDate.
  final sorted = [...allPeriods]
    ..sort((a, b) => a.startDate.compareTo(b.startDate));

  final index = sorted.indexWhere((p) => p.id == period.id);

  if (index == -1 || index == sorted.length - 1) {
    // Last period or not found — default to 30 days.
    return period.startDate.add(const Duration(days: defaultPeriodLengthDays));
  }

  // End date is one day before the next period starts.
  return sorted[index + 1].startDate.subtract(const Duration(days: 1));
}

/// Up to [count] of the periods starting before [period], newest first.
List<Period> periodsBefore(
  Period period,
  List<Period> allPeriods, {
  required int count,
}) {
  final earlier =
      allPeriods.where((p) => p.startDate.isBefore(period.startDate)).toList()
        ..sort((a, b) => b.startDate.compareTo(a.startDate));
  return earlier.take(count).toList();
}

/// True when a period other than [period] starts on [day]'s calendar date.
///
/// Two periods starting the same day would leave the first one ending the
/// day before it begins, so such a day cannot be given to [period].
bool isStartDateTaken(Period period, DateTime day, List<Period> allPeriods) {
  return allPeriods.any(
    (p) => p.id != period.id && wholeDaysBetween(p.startDate, day) == 0,
  );
}

/// The periods [period] would move past if it started on [newStart]
/// instead, in ascending date order. Empty when the order is unchanged.
///
/// Periods are ordered by start date, so passing one changes which period
/// ends when, which one is current, and which one seeds the next rollover.
List<Period> periodsPassedBy(
  Period period,
  DateTime newStart,
  List<Period> allPeriods,
) {
  final forward = wholeDaysBetween(period.startDate, newStart) > 0;
  final from = forward ? period.startDate : newStart;
  final to = forward ? newStart : period.startDate;
  return allPeriods
      .where(
        (p) =>
            p.id != period.id &&
            wholeDaysBetween(from, p.startDate) > 0 &&
            wholeDaysBetween(p.startDate, to) > 0,
      )
      .toList()
    ..sort((a, b) => a.startDate.compareTo(b.startDate));
}

/// Resolves a [DueDate] to a concrete calendar date.
///
/// `dayOfMonth` is the first such day on or after [periodStart]'s calendar
/// date. A period can start on any day and run into the next month, so the
/// answer comes from the period alone and never from today's date: a payment
/// due on the 25th in a period from 20 December stays due on 25 December
/// after New Year. In a month too short to have the day, it is the month's
/// last day.
DateTime resolveDueDate(DueDate dueDate, {required DateTime periodStart}) {
  return dueDate.when(
    exact: (d) => d,
    dayOfMonth: (day) {
      final due = _dayInMonth(periodStart.year, periodStart.month, day);
      return wholeDaysBetween(periodStart, due) < 0
          ? _dayInMonth(periodStart.year, periodStart.month + 1, day)
          : due;
    },
  );
}

/// [day] of [month], or the month's last day when it has fewer days.
DateTime _dayInMonth(int year, int month, int day) {
  final lastDay = DateTime(year, month + 1, 0).day;
  return DateTime(year, month, day > lastDay ? lastDay : day);
}
