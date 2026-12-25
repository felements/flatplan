import '../../l10n/app_localizations.dart';
import '../storage/period_load_problem.dart';
import '../storage/period_repository.dart';
import '../storage/period_save_problem.dart';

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

/// Why a period's edits are not saved yet, as the clause after the colon of
/// `periodSaveUnsaved` and `periodSaveFailed`. The system's own message is
/// put in as it came.
String periodSaveProblemText(AppLocalizations l10n, PeriodSaveProblem problem) {
  return switch (problem) {
    PeriodSaveFolderMissing(:final path) => l10n.periodSaveReasonFolderMissing(
      path: path,
    ),
    PeriodSaveVaultEmptied(:final path) => l10n.periodSaveReasonVaultEmptied(
      path: path,
    ),
    PeriodSaveVaultUnavailable() => l10n.periodSaveReasonVaultUnavailable,
    PeriodSaveFailedWith(:final detail) => detail,
  };
}

/// What to tell the person the moment the repository reports [event], or
/// null when it needs no word: a conflict, a failed save, a vault that does
/// not answer.
String? periodSaveNoticeText(
  AppLocalizations l10n,
  PeriodRepositoryEvent event,
) {
  return switch (event) {
    PeriodSaveConflict(
      kind: ConflictKind.keptMine,
      :final periodName,
      :final sideFileName,
    ) =>
      l10n.periodSaveKeptMine(period: periodName, file: sideFileName),
    PeriodSaveConflict(
      kind: ConflictKind.keptTheirs,
      :final periodName,
      :final sideFileName,
    ) =>
      l10n.periodSaveKeptTheirs(period: periodName, file: sideFileName),
    PeriodSaveConflict(
      kind: ConflictKind.savedAside,
      :final periodName,
      :final fileName,
      :final sideFileName,
    ) =>
      l10n.periodSaveSavedAside(
        mainFile: fileName,
        period: periodName,
        file: sideFileName,
      ),
    PeriodSaveFailed(:final periodName, :final problem) =>
      l10n.periodSaveFailed(
        period: periodName,
        reason: periodSaveProblemText(l10n, problem),
      ),
    VaultNotResponding() => l10n.periodSaveNotResponding,
    PeriodSaved() || PeriodUnsavedChanged() => null,
  };
}
