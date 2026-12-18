import '../../l10n/app_localizations.dart';
import '../storage/vault_access_problem.dart';

/// [problem] as one sentence in the language of [l10n].
///
/// A path or the system's own words (a `detail`) are put into the sentence as
/// they came; they are not translated.
String vaultAccessProblemText(
  AppLocalizations l10n,
  VaultAccessProblem problem,
) {
  return switch (problem) {
    VaultKindUnsupported() => l10n.vaultAccessKindUnsupported,
    VaultSecretMissing() => l10n.vaultAccessSecretMissing,
    VaultFolderMissing(:final path) => l10n.vaultAccessFolderMissing(
      path: path,
    ),
    VaultFolderDenied(:final path, :final detail) =>
      detail == null || detail.isEmpty
          ? l10n.vaultAccessFolderDenied(path: path)
          : l10n.vaultAccessFolderDeniedDetail(path: path, detail: detail),
    VaultOpenFailed(:final detail) =>
      detail == null || detail.isEmpty
          ? l10n.vaultAccessOpenFailed
          : l10n.vaultAccessOpenFailedDetail(detail: detail),
  };
}
