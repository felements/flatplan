import '../../l10n/app_localizations.dart';
import '../providers/connect_problem.dart';
import '../providers/remote_connect.dart';
import '../sync/sync_problem.dart';
import 'sync_texts.dart';

/// [problem] as one sentence in the language of [l10n].
///
/// What a server or the system said (an address, a version, a server's own
/// message) is put into the sentence as it came; it is not translated.
String connectProblemText(AppLocalizations l10n, ConnectProblem problem) {
  return switch (problem) {
    ConnectAddressMissing() => l10n.connectAddressMissing,
    ConnectTokenMissing() => l10n.connectTokenMissing,
    ConnectTokenRejected(:final provider) => l10n.connectTokenRejected(
      provider: provider.name,
    ),
    ConnectCannotPush() => l10n.connectCannotPush,
    ConnectRepositoryArchived() => l10n.connectRepositoryArchived,
    ConnectTokenReadOnly(:final provider) => l10n.connectTokenReadOnly(
      provider: provider.name,
    ),
    ConnectClassicTokenWithoutRepo() => l10n.connectClassicTokenWithoutRepo,
    ConnectLegacyTokenWithoutApi() => l10n.connectLegacyTokenWithoutApi,
    ConnectNoGiteaApi(:final address) => l10n.connectNoGiteaApi(
      address: address,
    ),
    ConnectServerRedirects(:final server) => l10n.connectServerRedirects(
      server: server,
    ),
    ConnectServerTooOld(:final version, :final minimumMinor) =>
      l10n.connectServerTooOld(version: version, minimumMinor: minimumMinor),
    ConnectRemoteFailed(
      problem: RemoteUnreachable(
        reason: UnreachableReason.busy,
        :final host,
        :final status,
      ),
    ) =>
      l10n.connectRemoteBusy(host: host, status: status ?? 0),
    ConnectRemoteFailed(
      problem: RemoteUnreachable(reason: UnreachableReason.rateLimited),
    ) =>
      l10n.connectRemoteRateLimited,
    ConnectRemoteFailed(:final problem) => syncProblemText(l10n, problem),
    ConnectUnexpected(:final detail) => l10n.connectUnexpected(detail: detail),
    ConnectS3FieldMissing(:final field) => l10n.connectS3FieldMissing(
      field: field.name,
    ),
    ConnectS3FieldInvalid(:final field) => l10n.connectS3FieldInvalid(
      field: field.name,
    ),
    ConnectS3VirtualHostUnsuitable(:final reason) =>
      l10n.connectS3VirtualHostUnsuitable(reason: reason.name),
    ConnectS3KeyRejected(:final reason, :final accessKeyId) =>
      l10n.connectS3KeyRejected(reason: reason.name, accessKeyId: accessKeyId),
    ConnectS3TlsTryHttp(:final host, :final detail) => l10n.connectS3TlsTryHttp(
      host: host,
      detail: detail,
    ),
    ConnectS3KeyReadOnly(:final detail) =>
      detail == null || detail.trim().isEmpty
          ? l10n.connectS3KeyReadOnly
          : l10n.connectS3KeyReadOnlyDetail(detail: inParentheses(detail)),
    ConnectS3KeyCannotDelete(:final detail) =>
      detail == null || detail.trim().isEmpty
          ? l10n.connectS3KeyCannotDelete
          : l10n.connectS3KeyCannotDeleteDetail(detail: inParentheses(detail)),
    ConnectS3MarkerUnreadable(:final detail) => l10n.connectS3MarkerUnreadable(
      detail: detail,
    ),
    ConnectS3OtherVault() => l10n.connectS3OtherVault,
    ConnectS3WrongRegion(:final bucket, :final region) =>
      region == null || region.isEmpty
          ? l10n.connectS3WrongRegionUnnamed(bucket: bucket)
          : l10n.connectS3WrongRegion(bucket: bucket, region: region),
    ConnectWebDavFieldMissing(:final field) => switch (field) {
      WebDavField.address => l10n.connectWebDavAddressMissing,
      WebDavField.user => l10n.connectWebDavUserMissing,
      WebDavField.password => l10n.connectWebDavPasswordMissing,
    },
    ConnectWebDavAddressInvalid() => l10n.connectWebDavAddressInvalid,
    ConnectWebDavCredentialsRejected() => l10n.connectWebDavCredentialsRejected,
    ConnectWebDavNotWebDav(:final address) => l10n.connectWebDavNotWebDav(
      address: address,
    ),
    ConnectWebDavRedirects(:final location) => l10n.connectWebDavRedirects(
      location: location,
    ),
    ConnectWebDavReadOnly() => l10n.connectWebDavReadOnly,
    ConnectWebDavUnsafe(:final reason) => l10n.connectWebDavUnsafe(
      reason: reason.name,
    ),
    ConnectWebDavParentMissing(:final parent) =>
      l10n.connectWebDavParentMissing(parent: parent),
    ConnectWebDavMarkerMissing() => l10n.connectWebDavMarkerMissing,
  };
}

/// What [check] says under the Folder field, in the language of [l10n].
String folderCheckText(AppLocalizations l10n, FolderCheck check) {
  return switch (check.kind) {
    FolderCheckKind.checking => l10n.connectFolderChecking,
    FolderCheckKind.periodFiles => l10n.connectFolderPeriodFiles(
      count: check.count,
    ),
    FolderCheckKind.empty => l10n.connectFolderEmpty,
    FolderCheckKind.missing => l10n.connectFolderMissing,
    FolderCheckKind.newRepository => l10n.connectFolderNewRepository,
    FolderCheckKind.error => switch (check.problem) {
      final problem? => connectProblemText(l10n, problem),
      null => l10n.connectFolderUnreadable,
    },
  };
}

/// The line under GitHub's repository field.
String gitHubListHintText(AppLocalizations l10n, GitHubListHint hint) {
  return switch (hint) {
    GitHubListHint.publicRepository => l10n.connectListHintPublicRepository,
    GitHubListHint.noPrivateRepositories =>
      l10n.connectListHintNoPrivateRepositories,
  };
}
