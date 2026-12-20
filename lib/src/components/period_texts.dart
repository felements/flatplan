import '../../l10n/app_localizations.dart';
import '../storage/period_load_problem.dart';

/// [problem] as the line under an unreadable file's name, in the language of
/// [l10n].
///
/// A field name is what the file spells, and a `detail` is the parser's or
/// the system's own message: both are put in as they came.
String periodLoadProblemText(AppLocalizations l10n, PeriodLoadProblem problem) {
  return switch (problem) {
    PeriodYamlInvalid(:final line, :final column, :final detail) =>
      l10n.periodLoadYamlInvalid(line: line, column: column, detail: detail),
    PeriodNotAMapping() => l10n.periodLoadNotAMapping,
    PeriodFieldMissing(:final field, :final line) =>
      l10n.periodLoadFieldMissing(line: line, field: field),
    PeriodFieldInvalid(:final field, :final line, :final detail) =>
      l10n.periodLoadFieldInvalid(line: line, field: field, detail: detail),
    PeriodUnreadable(:final detail) => detail,
  };
}
