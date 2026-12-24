import '../../l10n/app_localizations.dart';
import '../sync/sync_problem.dart';
import '../sync/sync_status.dart';

/// [problem] as one sentence in the language of [l10n].
///
/// A server's or the system's own words (a `detail`, a `Location` address)
/// are put into the sentence as they came; they are not translated.
String syncProblemText(AppLocalizations l10n, SyncProblem problem) {
  return switch (problem) {
    RemoteUnreachable() => _unreachableText(l10n, problem),
    // A WebDAV server is signed in to with a user name and a password, not
    // a token, and gives no reason.
    RemoteAuthRejected(provider: RemoteProvider.webdav) =>
      l10n.syncProblemWebDavAuthRejected,
    RemoteAuthRejected(:final provider, :final reason) =>
      reason == null || reason.isEmpty
          ? l10n.syncProblemAuthRejected(provider: provider.name)
          : l10n.syncProblemAuthRejectedReason(
              provider: provider.name,
              reason: reason,
            ),
    CertificateRejected(:final host) => l10n.syncProblemCertificate(host: host),
    RemoteRequestFailed(:final status, :final detail) =>
      detail == null || detail.isEmpty
          ? l10n.syncProblemRequestStatus(status: status)
          : detail,
    RemoteUnexpectedAnswer(:final provider, :final detail) =>
      l10n.syncProblemUnexpectedAnswer(provider: provider.name, detail: detail),
    RemoteBlobIdMissing(:final path) => l10n.syncProblemBlobIdMissing(
      path: path,
    ),
    RemoteRedirected(:final provider, :final status, :final location) =>
      location == null
          ? l10n.syncProblemRedirectedNoLocation(
              provider: provider.name,
              status: status,
            )
          : l10n.syncProblemRedirected(
              provider: provider.name,
              location: location,
            ),
    RemoteRepositoryChanged(
      :final provider,
      :final change,
      :final repository,
      :final newName,
    ) =>
      switch (change) {
        RepositoryChange.renamed => l10n.syncProblemRenamed(
          repository: repository,
          newName: newName ?? '',
        ),
        RepositoryChange.moved => l10n.syncProblemMoved(repository: repository),
        RepositoryChange.missing => l10n.syncProblemRepositoryMissing(
          provider: provider.name,
          repository: repository,
        ),
        RepositoryChange.replaced => l10n.syncProblemRepositoryReplaced(
          repository: repository,
        ),
      },
    RemoteRepositoryArchived(:final repository) =>
      l10n.syncProblemRepositoryArchived(repository: repository),
    RemoteBranchMissing(:final branch, :final repository) =>
      l10n.syncProblemBranchMissing(branch: branch, repository: repository),
    RemoteNotAFolder(:final path) => l10n.syncProblemNotAFolder(path: path),
    RemotePartialListing(:final folder) => l10n.syncProblemPartialListing(
      folder: folder,
    ),
    RemotePushRefused(:final provider, :final branch, :final detail) =>
      l10n.syncProblemPushRefused(
        provider: provider.name,
        branch: branch,
        detail: detail,
      ),
    SyncKeptChanging() => l10n.syncProblemKeptChanging,
    WebDavFolderMissing(:final folder) => l10n.syncProblemWebDavFolderMissing(
      folder: folder,
    ),
    WebDavVaultMarkerMissing(:final marker) =>
      l10n.syncProblemWebDavMarkerMissing(marker: marker),
    WebDavVersionMissing(:final name) => l10n.syncProblemWebDavVersionMissing(
      name: name,
    ),
    WebDavVersionsWeak(:final name) => l10n.syncProblemWebDavVersionsWeak(
      name: name,
    ),
    WebDavFileUnusable(:final name, :final reason) =>
      l10n.syncProblemWebDavFileUnusable(reason: reason.name, name: name),
    WebDavWriteRefused(:final status) => l10n.syncProblemWebDavWriteRefused(
      status: status,
    ),
    WebDavStorageFull() => l10n.syncProblemWebDavStorageFull,
    UnknownSyncProblem(:final hasNoText, :final detail) =>
      hasNoText ? l10n.syncProblemUnknown : detail!,
  };
}

String _unreachableText(AppLocalizations l10n, RemoteUnreachable problem) {
  final host = problem.host;
  return switch (problem.reason) {
    UnreachableReason.tls => l10n.syncProblemTls(
      host: host,
      detail: problem.detail ?? '',
    ),
    UnreachableReason.timeout => l10n.syncProblemTimeout(
      host: host,
      seconds: problem.seconds ?? 0,
    ),
    UnreachableReason.network => l10n.syncProblemNetwork(
      host: host,
      detail: problem.detail ?? '',
    ),
    UnreachableReason.busy => l10n.syncProblemBusy(
      host: host,
      status: problem.status ?? 0,
    ),
    UnreachableReason.rateLimited => l10n.syncProblemRateLimited,
  };
}

/// The one short line the vault switcher and the vault list show for a
/// remote vault.
String syncStatusText(AppLocalizations l10n, SyncStatus status, DateTime now) {
  String pending() => l10n.syncStatusPending(count: status.dirtyCount);
  switch (status.state) {
    case SyncState.syncing:
      return l10n.syncStatusSyncing;
    case SyncState.offline:
      return status.dirtyCount > 0
          ? '${l10n.syncStatusOffline} · ${pending()}'
          : l10n.syncStatusOffline;
    case SyncState.error:
      final problem = status.lastProblem;
      if (problem == null ||
          (problem is UnknownSyncProblem && problem.hasNoText)) {
        return l10n.syncStatusFailed;
      }
      return l10n.syncStatusFailedWith(problem: syncProblemText(l10n, problem));
    case SyncState.idle:
      if (status.dirtyCount > 0) return pending();
      final last = status.lastSyncAt;
      if (last == null) return l10n.syncStatusNever;
      return _syncedAgo(l10n, now.difference(last));
  }
}

String _syncedAgo(AppLocalizations l10n, Duration ago) {
  final minutes = ago.inMinutes;
  if (minutes < 1) return l10n.syncStatusSyncedNow;
  if (ago.inHours < 1) return l10n.syncStatusSyncedMinutes(minutes: minutes);
  if (ago.inDays < 1) return l10n.syncStatusSyncedHours(hours: ago.inHours);
  return l10n.syncStatusSyncedDays(days: ago.inDays);
}
