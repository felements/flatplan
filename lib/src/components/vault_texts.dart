import '../../l10n/app_localizations.dart';
import '../providers/repository_provider.dart';
import '../providers/vaults_provider.dart';
import '../storage/vault_access_problem.dart';
import '../sync/sync_problem.dart';
import 'sync_texts.dart';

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

/// [error] as the text a view shows after "Error: " and the like.
///
/// The errors the app raises on purpose are named in the language of [l10n]:
/// a vault that cannot be used, a sync problem, the refusal to remove the
/// last vault. Anything else (an exception from the platform or a plugin)
/// shows its own text.
String errorText(AppLocalizations l10n, Object error) {
  return switch (error) {
    VaultUnavailable(:final problem) => vaultAccessProblemText(l10n, problem),
    SyncProblem() => syncProblemText(l10n, error),
    LastVaultNotRemovable() => l10n.vaultsLastNotRemovable,
    _ => '$error',
  };
}
