import 'dart:io';

import 'package:path/path.dart' as p;

import '../models/models.dart';
import '../sync/conflict_policy.dart';
import '../sync/lock.dart';
import '../sync/remote_store.dart';
import '../sync/sync_engine.dart';
import '../sync/sync_journal.dart';
import '../sync/sync_scheduler.dart';
import '../sync/sync_status.dart';
import 'app_paths.dart';
import 'security_scoped_bookmarks.dart';
import 'vault_access_problem.dart';
import 'vault_notes.dart';
import 'vault_secrets.dart';
import 'vault_workspace.dart';

/// A vault the app can work in, or the reason it cannot.
class OpenVault {
  final Vault vault;

  /// Null when [accessError] is set.
  final VaultWorkspace? workspace;

  /// Present for remote vaults only.
  final SyncScheduler? scheduler;

  /// Why the vault could not be opened. The vault stays selected; the UI
  /// names the problem and points at the vault's settings.
  final VaultAccessProblem? accessError;

  /// What the app remembers about the vault between sessions, kept in its
  /// private area. Null when there is nowhere to keep it.
  final VaultNotes? notes;

  const OpenVault({
    required this.vault,
    this.workspace,
    this.scheduler,
    this.accessError,
    this.notes,
  });

  bool get isUsable => workspace != null;

  bool get isRemote => vault.location is RemoteVaultLocation;

  void dispose() => scheduler?.dispose();
}

/// Turns a [Vault] into an [OpenVault]. Every platform quirk lives here:
/// macOS bookmarks, folders that may not exist yet, provider lookup.
class VaultResolver {
  final AppPaths paths;
  final RemoteStoreRegistry remoteStores;
  final VaultSecrets secrets;
  final ConflictPolicy policy;
  final Duration idleDelay;
  final Duration switchTimeout;

  /// Null on platforms without sandbox bookmarks.
  final SecurityScopedBookmarks? _bookmarks;

  VaultResolver({
    required this.paths,
    required this.remoteStores,
    required this.secrets,
    SecurityScopedBookmarks? bookmarks,
    bool? useBookmarks,
    ConflictPolicy? policy,
    this.idleDelay = const Duration(seconds: 15),
    this.switchTimeout = const Duration(seconds: 5),
  }) : _bookmarks = (useBookmarks ?? Platform.isMacOS)
           ? (bookmarks ?? MacosSecurityScopedBookmarks())
           : null,
       policy = policy ?? periodConflictPolicy;

  /// A bookmark for a just-picked folder, or null where bookmarks are not
  /// needed. Called by the local-folder form when the user picks a folder.
  Future<String?> bookmarkFor(String path) =>
      _bookmarks?.bookmarkForPath(path) ?? Future.value(null);

  /// [onMirrorChanged] fires after a pull wrote or deleted files in a
  /// remote vault's mirror, with their names; local vaults never call it.
  Future<OpenVault> open(
    Vault vault, {
    void Function(SyncStatus)? onStatus,
    void Function(Set<String> names)? onMirrorChanged,
  }) async {
    final opened = switch (vault.location) {
      LocalVaultLocation(:final path, :final bookmark) => await _openLocal(
        vault,
        path,
        bookmark,
      ),
      final RemoteVaultLocation location => await _openRemote(
        vault,
        location,
        onStatus,
        onMirrorChanged,
      ),
    };
    // Also for a vault that could not be opened: the edits kept from an
    // earlier session are shown while they wait for it.
    return OpenVault(
      vault: opened.vault,
      workspace: opened.workspace,
      scheduler: opened.scheduler,
      accessError: opened.accessError,
      notes: VaultNotes.forArea(paths.privateAreaFor(vault.id)),
    );
  }

  Future<OpenVault> _openLocal(
    Vault vault,
    String path,
    String? bookmark,
  ) async {
    var resolvedPath = path;
    final bookmarks = _bookmarks;
    if (bookmarks != null && bookmark != null) {
      final bool granted;
      try {
        resolvedPath = await bookmarks.resolvePath(bookmark);
        granted = await bookmarks.startAccessing(resolvedPath);
      } catch (e) {
        return OpenVault(
          vault: vault,
          accessError: VaultFolderDenied(path, detail: '$e'),
        );
      }
      if (!granted) {
        return OpenVault(vault: vault, accessError: VaultFolderDenied(path));
      }
    }

    // Folders inside the app's own area are created on first write. A
    // user-picked folder that is gone is a problem the user must fix.
    final insideApp = p.isWithin(paths.appSupportDir, resolvedPath);
    if (!insideApp && !await Directory(resolvedPath).exists()) {
      return OpenVault(vault: vault, accessError: VaultFolderMissing(path));
    }
    return OpenVault(
      vault: vault,
      // A user-picked folder is never created again: an unplugged disk or
      // an unmounted share must show as missing, not as an empty vault.
      workspace: DirectoryWorkspace(resolvedPath, createFolder: insideApp),
    );
  }

  Future<OpenVault> _openRemote(
    Vault vault,
    RemoteVaultLocation location,
    void Function(SyncStatus)? onStatus,
    void Function(Set<String> names)? onMirrorChanged,
  ) async {
    final factory = remoteStores.factoryFor(location.kind);
    if (factory == null) {
      return OpenVault(
        vault: vault,
        accessError: VaultKindUnsupported(location.kind),
      );
    }

    final secretValues = <String, String>{};
    for (final name in location.secretNames) {
      final value = await secrets.read(vault.id, name);
      if (value == null) {
        return OpenVault(vault: vault, accessError: const VaultSecretMissing());
      }
      secretValues[name] = value;
    }

    final RemoteStore store;
    try {
      store = await factory(location, secretValues);
    } catch (e) {
      // A provider that cannot build its store (bad settings, rejected
      // credentials) is an access error, not a crash in the app.
      return OpenVault(
        vault: vault,
        accessError: VaultOpenFailed(detail: '$e'),
      );
    }
    final journal = await SyncJournal.load(paths.journalFor(vault.id));
    final mirrorPath = paths.mirrorFor(vault.id);
    // One lock per vault: the app-facing workspace and the engine share it.
    // The engine's own mirror workspace does not take it, because the engine
    // already holds it when it writes and the lock is not reentrant.
    final lock = Lock();
    final engine = SyncEngine(
      mirror: DirectoryWorkspace(mirrorPath),
      remote: store,
      journal: journal,
      policy: policy,
      lock: lock,
    )..onMirrorChanged = onMirrorChanged;
    final scheduler = SyncScheduler(
      engine: engine,
      onStatus: onStatus ?? (_) {},
      idleDelay: idleDelay,
      switchTimeout: switchTimeout,
    );
    journal.onDirty = scheduler.noteChange;

    return OpenVault(
      vault: vault,
      workspace: DirectoryWorkspace(mirrorPath, changeListener: journal, lock: lock),
      scheduler: scheduler,
    );
  }
}
