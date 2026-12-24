import 'dart:developer';
import 'dart:io';
import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../l10n/app_localizations.dart';
import '../../l10n/delegates.dart';
import '../models/models.dart';
import '../storage/secure_vault_secrets.dart';
import '../storage/vault_registry_service.dart';
import '../storage/vault_resolver.dart';
import '../storage/vault_secrets.dart';
import 'app_paths_provider.dart';
import 'locale_setting_provider.dart';
import 'open_vault_provider.dart';

part 'vaults_provider.g.dart';

@Riverpod(keepAlive: true)
Future<VaultRegistryService> vaultRegistryService(Ref ref) async {
  final paths = await ref.watch(appPathsProvider.future);
  return VaultRegistryService.withSharedPreferences(paths);
}

/// Secret storage for remote vaults: the platform keychain or keystore.
/// Tests override this with [MemoryVaultSecrets].
@Riverpod(keepAlive: true)
VaultSecrets vaultSecrets(Ref ref) => SecureVaultSecrets();

/// [Vaults.remove] refused: a registry always keeps one vault.
class LastVaultNotRemovable implements Exception {
  const LastVaultNotRemovable();

  /// A debug form, never shown to a person.
  @override
  String toString() => '$runtimeType()';
}

/// How long removing the open vault waits for its waiting edits to be
/// saved before the farewell push, as a switch waits for its flush.
const _removalFlushLimit = Duration(seconds: 2);

/// The vault registry: every known vault and which one is selected.
@Riverpod(keepAlive: true)
class Vaults extends _$Vaults {
  @override
  Future<VaultRegistry> build() async {
    final service = await ref.watch(vaultRegistryServiceProvider.future);
    return service.loadOrCreate(defaultVaultName: await _defaultVaultName());
  }

  /// The name of a first vault, in the language the app shows.
  ///
  /// Best effort and read once, never watched: the list of vaults must not
  /// fail, wait or rebuild over the language, and an existing vault keeps the
  /// name it was stored with. The stored choice is read through the language
  /// store rather than `localeSettingProvider`, whose `future` never settles
  /// while the provider retries a failing read.
  Future<String> _defaultVaultName() async {
    final chosen = await readInitialLocale(
      ref.read(localeSettingsServiceProvider),
    );
    final Locale locale =
        chosen ??
        resolveAppLocale(
          PlatformDispatcher.instance.locales,
          AppLocalizations.supportedLocales,
        );
    return lookupAppLocalizations(locale).vaultsDefaultName;
  }

  /// Makes [id] the open vault. Unknown ids are ignored.
  Future<void> select(String id) async {
    final registry = await future;
    if (registry.byId(id) == null || registry.selected?.id == id) return;
    await _save(registry.copyWith(lastSelectedVaultId: id));
  }

  /// Appends [vault] and selects it.
  Future<void> add(Vault vault) async {
    final registry = await future;
    await _save(
      registry.copyWith(
        vaults: [...registry.vaults, vault],
        lastSelectedVaultId: vault.id,
      ),
    );
  }

  /// Replaces the vault with the same id. Named `updateVault` because
  /// Riverpod's `AsyncNotifier.update` already owns the name `update`.
  Future<void> updateVault(Vault vault) async {
    final registry = await future;
    await _save(
      registry.copyWith(
        vaults: [
          for (final v in registry.vaults) v.id == vault.id ? vault : v,
        ],
      ),
    );
  }

  /// Forgets [id]. A remote vault also loses its secrets and its app-private
  /// area, which only mirrors the remote. A local vault loses nothing on
  /// disk, even when its folder lives inside that area: those files are the
  /// user's only copy. Unknown ids are ignored; throws
  /// [LastVaultNotRemovable] for the last vault.
  Future<void> remove(String id) async {
    final registry = await future;
    final vault = registry.byId(id);
    if (vault == null) return;
    if (registry.vaults.length <= 1) {
      throw const LastVaultNotRemovable();
    }

    // Order matters. The private area holds the mirror a remote vault syncs
    // from, so it must outlive the vault's last push: deleting it first would
    // make the farewell flush see an empty tree and delete the user's remote
    // files. Push here and dispose, which also makes the flush that
    // openVaultProvider runs when the selection changes a no-op.
    // Through the container, not `ref`: openVaultProvider watches this
    // provider, and `ref.read` would report that as a circular dependency.
    // `exists` keeps removal from opening a vault that was never opened.
    OpenVault? mine;
    if (ref.container.read(openVaultProvider.exists)) {
      final open = ref.container.read(openVaultProvider).value;
      mine = open?.vault.id == id ? open : null;
      // Edits not on disk yet go into the folder first, so the farewell
      // push carries them. Saved, not closed: the vault stays open, and its
      // screens keep reading it, until the registry no longer holds it.
      final repository = mine == null ? null : repositoryOf(mine);
      if (repository != null) {
        try {
          await repository.flushPending().timeout(_removalFlushLimit);
        } catch (e) {
          log('Saving before removal failed: $e', name: 'flatplan.vaults');
        }
      }
      final scheduler = mine?.scheduler;
      if (scheduler != null) {
        await scheduler.flushBeforeSwitch();
        scheduler.dispose();
        // The flush gives up after a few seconds, but a push it started
        // goes on reading the mirror: deleting the mirror under it would
        // read as deleted files and push those deletions.
        await scheduler.whenIdle();
      }
    }
    // A scheduler this vault left behind when it stopped being the open
    // one (a switch, a registry change) may still be pushing from the
    // mirror.
    await ref.read(retiringSchedulersProvider).whenIdle(id);

    final remaining = registry.vaults.where((v) => v.id != id).toList();
    final selectedId = registry.selected?.id == id
        ? remaining.first.id
        : registry.lastSelectedVaultId;
    await _save(
      registry.copyWith(vaults: remaining, lastSelectedVaultId: selectedId),
    );
    // The vault is closed now: its repository's last save (an edit made
    // during the push) lands before the private area it writes into goes.
    final repository = mine == null ? null : repositoryOf(mine);
    if (mine != null && repository != null) {
      await closeRepository(mine, repository);
    }
    await ref.read(retiringSchedulersProvider).whenIdle(id);

    // Only a remote vault's private area may be deleted: it is a mirror of
    // the remote, which is the source of truth. A local vault created
    // without picking a folder keeps its *only* copy of the period files
    // inside that same area, so removing it must touch nothing on disk.
    if (vault.location case RemoteVaultLocation(:final secretNames)) {
      await ref.read(vaultSecretsProvider).deleteAll(id, secretNames);
      final paths = await ref.read(appPathsProvider.future);
      final area = Directory(paths.privateAreaFor(id));
      if (await area.exists()) await area.delete(recursive: true);
    }
  }

  void dismissBrokenRegistryNotice() {
    final registry = state.value;
    if (registry == null) return;
    state = AsyncData(registry.copyWith(brokenRegistryFile: null));
  }

  Future<void> _save(VaultRegistry registry) async {
    final service = await ref.read(vaultRegistryServiceProvider.future);
    await service.save(registry);
    state = AsyncData(registry);
  }
}
