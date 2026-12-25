import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../storage/period_repository.dart';
import '../storage/vault_resolver.dart';
import '../sync/gitea/gitea_provider.dart';
import '../sync/github/github_provider.dart';
import '../sync/gitlab/gitlab_provider.dart';
import '../sync/remote_store.dart';
import '../sync/retiring_schedulers.dart';
import '../sync/s3/s3_provider.dart';
import '../sync/sync_status.dart';
import '../sync/webdav/webdav_provider.dart';
import 'app_paths_provider.dart';
import 'period_reload.dart';
import 'vaults_provider.dart';

part 'open_vault_provider.g.dart';

/// The repository working on each opened vault, set by
/// `periodRepositoryProvider`.
final _repositories = Expando<PeriodRepository>('repository');

/// Records [repository] as the one working on [open], so that closing the
/// vault starts the repository's last save at once and holds it in
/// [RetiringSchedulers]: the next opening of the vault, a journal reset and
/// a removal then wait for it.
void attachRepository(OpenVault open, PeriodRepository repository) =>
    _repositories[open] = repository;

/// The repository [attachRepository] recorded for [open], if any.
PeriodRepository? repositoryOf(OpenVault open) => _repositories[open];

/// Closes [repository], the one working on [open], and completes when it no
/// longer writes into the vault. For a remote vault that includes a call
/// that outlasted the flush timeout: its mirror is on the app's own disk,
/// and a late write there would mark a journal no engine reads any more. A
/// folder the user picked has no journal, and a call into a share that went
/// away may never return, so there it is the flush timeout.
Future<void> closeRepository(OpenVault open, PeriodRepository repository) =>
    open.isRemote ? repository.whenQuiet() : repository.dispose();

/// Remote kinds this build can open.
@Riverpod(keepAlive: true)
RemoteStoreRegistry remoteStoreRegistry(Ref ref) {
  final registry = RemoteStoreRegistry();
  registerGitLabProvider(registry);
  registerGiteaProvider(registry);
  registerGitHubProvider(registry);
  registerS3Provider(registry);
  registerWebDavProvider(registry);
  return registry;
}

@Riverpod(keepAlive: true)
Future<VaultResolver> vaultResolver(Ref ref) async {
  final paths = await ref.watch(appPathsProvider.future);
  return VaultResolver(
    paths: paths,
    remoteStores: ref.watch(remoteStoreRegistryProvider),
    secrets: ref.watch(vaultSecretsProvider),
  );
}

/// The schedulers of vaults that are no longer open but may still be
/// syncing. Removing a vault, resetting its journal and opening it again
/// wait for its entry here.
@Riverpod(keepAlive: true)
RetiringSchedulers retiringSchedulers(Ref ref) => RetiringSchedulers();

/// Sync status of the open vault. Null for local vaults.
@Riverpod(keepAlive: true)
class CurrentSyncStatus extends _$CurrentSyncStatus {
  @override
  SyncStatus? build() => null;

  void set(SyncStatus? status) => state = status;
}

/// The selected vault, resolved. Re-resolves when the selection changes;
/// the outgoing remote vault gets a best-effort push first.
@Riverpod(keepAlive: true)
Future<OpenVault> openVault(Ref ref) async {
  // Held directly rather than re-read on every tick: the status callback also
  // fires from the outgoing scheduler's flush, which runs inside onDispose
  // where touching `ref` is forbidden.
  final status = ref.read(currentSyncStatusProvider.notifier);
  final retiring = ref.read(retiringSchedulersProvider);
  // Cleared on dispose so the outgoing vault's farewell push cannot overwrite
  // the incoming vault's status.
  var live = true;
  // Registered before the first await: `ref.onDispose` throws once this build
  // is superseded, which would leave a scheduler running and publishing.
  OpenVault? opened;
  ref.onDispose(() {
    live = false;
    final vaultOpened = opened;
    if (vaultOpened == null) return;
    // The repository is closed here, before Riverpod gets to its own
    // onDispose: the scheduler's farewell push waits for its last save, so
    // an edit still waiting for its debounce goes out with it.
    final repository = repositoryOf(vaultOpened);
    final closing = repository == null
        ? null
        : closeRepository(vaultOpened, repository);
    if (closing != null) retiring.hold(vaultOpened.vault.id, closing);
    final scheduler = vaultOpened.scheduler;
    if (scheduler != null) {
      retiring.retire(vaultOpened.vault.id, scheduler, after: closing);
    }
  });

  final registry = await ref.watch(vaultsProvider.future);
  final vault = registry.selected;
  if (vault == null) throw StateError('No vault is configured.');

  final resolver = await ref.watch(vaultResolverProvider.future);
  // A registry change reopens the same vault: never let two engines work
  // on one mirror and journal.
  await retiring.whenIdle(vault.id);
  final open = await resolver.open(
    vault,
    onStatus: (value) {
      if (live) status.set(value);
    },
    onMirrorChanged: (_) {
      if (live && ref.mounted) _reloadPeriods(ref.container);
    },
  );
  // `live`, not `ref.mounted`: the ref reads as mounted from an
  // invalidation until the rebuild runs, and the onDispose above has then
  // already run with nothing to retire.
  if (!live) {
    // A newer selection won while this vault was opening. Nothing has been
    // written through this workspace yet, so there is nothing to flush.
    open.scheduler?.dispose();
    throw StateError('Vault open superseded by a newer selection.');
  }
  opened = open;
  status.set(open.scheduler?.status);

  // Pulls when nothing is dirty; pushes (pulling first) when an interrupted
  // session left changes pending.
  unawaited(open.scheduler?.syncNow());
  return open;
}

/// A pull changed files in the mirror the app is reading: every period is
/// read again. An edit still waiting for its save stays on screen, because
/// each load puts what is not yet on disk back over what it read.
///
/// Through the container: these providers depend on [openVaultProvider],
/// and `ref.read` from here would report that as a circular dependency.
void _reloadPeriods(ProviderContainer container) =>
    reloadPeriods(container.invalidate);
