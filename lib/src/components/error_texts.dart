import 'package:hooks_riverpod/misc.dart' show ProviderException;

import '../../l10n/app_localizations.dart';
import '../providers/repository_provider.dart';
import '../providers/vaults_provider.dart';
import '../storage/period_repository.dart';
import '../storage/vault_access_problem.dart';
import '../storage/vault_workspace.dart';
import '../sync/sync_problem.dart';
import 'sync_texts.dart';
import 'vault_texts.dart';

/// [error] as the text a view shows after "Error: " and the like.
///
/// The errors the app raises on purpose are named in the language of [l10n]:
/// a vault that cannot be used, a vault folder that went away or lost its
/// period files, a sync problem, the refusal to remove the last vault. Anything else (an exception from the platform or a plugin)
/// shows its own text.
String errorText(AppLocalizations l10n, Object error) {
  return switch (error) {
    // A provider that read another one in error: the other one's error.
    ProviderException(:final exception) => errorText(l10n, exception),
    VaultUnavailable(:final problem) => vaultAccessProblemText(l10n, problem),
    WorkspaceFolderMissing(:final path) => vaultAccessProblemText(
      l10n,
      VaultFolderMissing(path),
    ),
    VaultFolderEmptied(:final path) => l10n.vaultFolderEmptied(path: path),
    SyncProblem() => syncProblemText(l10n, error),
    LastVaultNotRemovable() => l10n.vaultsLastNotRemovable,
    _ => '$error',
  };
}

/// [error] without the [ProviderException]s a provider wraps around the
/// error of a provider it read.
Object rootError(Object error) {
  var root = error;
  while (root is ProviderException) {
    root = root.exception;
  }
  return root;
}
