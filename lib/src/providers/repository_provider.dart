import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../storage/period_repository.dart';
import '../storage/vault_access_problem.dart';
import 'open_vault_provider.dart';

part 'repository_provider.g.dart';

/// The selected vault cannot be worked in. Carries the resolver's problem;
/// the views name it (`vaultAccessProblemText`).
class VaultUnavailable implements Exception {
  final VaultAccessProblem problem;

  const VaultUnavailable(this.problem);

  /// A debug form, never shown to a person.
  @override
  String toString() => '$runtimeType($problem)';
}

/// Riverpod retries a failed provider by default, which would leave the
/// repository stuck in `loading` (retrying) instead of surfacing
/// [VaultUnavailable]. An unusable vault is not a transient failure: the user
/// fixes it, and the fix re-resolves [openVaultProvider] anyway.
Duration? _neverRetry(int retryCount, Object error) => null;

/// A [PeriodRepository] over the open vault. Rebuilds when the vault
/// changes; errors with [VaultUnavailable] when the vault cannot be opened,
/// so nothing ever runs against a placeholder folder.
@Riverpod(retry: _neverRetry)
Future<PeriodRepository> periodRepository(Ref ref) async {
  final open = await ref.watch(openVaultProvider.future);
  final workspace = open.workspace;
  if (workspace == null) {
    throw VaultUnavailable(open.accessError ?? const VaultOpenFailed());
  }
  return PeriodRepository(workspace: workspace);
}
