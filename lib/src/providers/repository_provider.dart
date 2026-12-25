import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../storage/period_repository.dart';
import '../storage/vault_access_problem.dart';
import '../storage/vault_workspace.dart';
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

/// The retry of the providers that read periods: none for a vault that is
/// unavailable (its folder missing or emptied), which the views show as such
/// and the change monitor checks again; Riverpod's default otherwise.
Duration? retryUnlessVaultUnavailable(int retryCount, Object error) =>
    switch (error) {
      VaultUnavailable() ||
      WorkspaceFolderMissing() ||
      VaultFolderEmptied() => null,
      _ => ProviderContainer.defaultRetry(retryCount, error),
    };

/// A [PeriodRepository] over the open vault. Rebuilds when the vault
/// changes; errors with [VaultUnavailable] when the vault cannot be opened,
/// so nothing ever runs against a placeholder folder.
///
/// On dispose the repository saves what waits, keeps anything it could not
/// save in the vault's notes for the next repository, and stops. That last
/// save starts when the vault closes ([attachRepository]) and is held in
/// [retiringSchedulersProvider], so opening the vault again, resetting its
/// journal or removing it waits for it.
@Riverpod(retry: _neverRetry)
Future<PeriodRepository> periodRepository(Ref ref) async {
  final retiring = ref.read(retiringSchedulersProvider);
  final open = await ref.watch(openVaultProvider.future);
  final workspace = open.workspace;
  if (workspace == null) {
    throw VaultUnavailable(open.accessError ?? const VaultOpenFailed());
  }
  final repo = PeriodRepository(workspace: workspace, notes: open.notes);
  attachRepository(open, repo);
  ref.onDispose(
    () => retiring.hold(open.vault.id, closeRepository(open, repo)),
  );
  return repo;
}
