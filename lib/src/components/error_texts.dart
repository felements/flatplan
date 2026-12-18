import '../../l10n/app_localizations.dart';
import '../providers/repository_provider.dart';
import '../providers/vaults_provider.dart';
import '../sync/sync_problem.dart';
import 'sync_texts.dart';
import 'vault_texts.dart';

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
