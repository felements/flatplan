import 'dart:convert';

/// The server a problem came from. The names equal the vault kind ids, and
/// a view picks its wording by [name].
enum RemoteProvider { gitlab, gitea, github, webdav }

/// Why a server could not be reached.
enum UnreachableReason {
  /// The TLS handshake failed (and no certificate was offered for trust).
  tls,

  /// The server did not answer within the deadline.
  timeout,

  /// A refused or dropped connection, an unknown host.
  network,

  /// The server asked to come back later (502, 503, 504, and 429 outside
  /// GitHub).
  busy,

  /// GitHub's rate limit: 429, or 403 with the limit spent.
  rateLimited,
}

/// What happened to the repository a vault was created with.
enum RepositoryChange { renamed, moved, missing, replaced }

/// A failure the next retry cannot fix on its own: the user has to act in
/// the vault's settings (replace the token, trust a certificate, create a
/// new vault). The UI shows these prominently instead of as a quiet "Sync
/// failed".
abstract interface class RemoteNeedsAttention implements Exception {}

/// What went wrong while syncing a remote vault, as a typed value. The
/// providers throw these, `SyncFailure` carries them, `sync.json` stores them
/// and the views name them in the language of the app (`syncProblemText`).
///
/// Server and OS text (a server's error message, a socket message, a
/// `Location` URL) travels untranslated as a `detail` or a named field; the
/// view puts it into the translated sentence.
sealed class SyncProblem implements Exception {
  const SyncProblem();

  /// True when only the user can fix it (see [RemoteNeedsAttention]).
  bool get needsAttention => this is RemoteNeedsAttention;

  /// `{"kind": <kind>, …fields}`: snake_case field names, enums by name,
  /// absent optional fields left out.
  Map<String, Object?> toJson();

  /// Reads the stored form. Never throws:
  /// - null is no problem;
  /// - a string (the `last_error` of a journal written before problems were
  ///   typed) is an [UnknownSyncProblem] carrying it as its detail;
  /// - anything else that is not a known, well-formed problem (a `kind` from
  ///   a newer build, a missing field) is an [UnknownSyncProblem] without
  ///   detail. A field counts as missing when the problem's sentence cannot
  ///   do without it: the `new_name` of a renamed repository, the `detail`
  ///   of a TLS or network failure, the `seconds` of a timeout, the `status`
  ///   of a busy server.
  static SyncProblem? fromJson(Object? json) {
    if (json == null) return null;
    if (json is String) return UnknownSyncProblem(detail: json);
    if (json is! Map) return const UnknownSyncProblem();
    try {
      return _fromMap(json) ?? const UnknownSyncProblem();
    } on FormatException {
      return const UnknownSyncProblem();
    }
  }

  /// [error] as a problem: a [SyncProblem] is itself, anything else (a
  /// `FileSystemException` in the mirror, a `TypeError` in a provider) an
  /// [UnknownSyncProblem] carrying the error's own text.
  static SyncProblem of(Object error) {
    if (error is SyncProblem) return error;
    return UnknownSyncProblem(detail: error.toString());
  }

  @override
  bool operator ==(Object other) =>
      other is SyncProblem &&
      other.runtimeType == runtimeType &&
      jsonEncode(other.toJson()) == jsonEncode(toJson());

  @override
  int get hashCode => Object.hash(runtimeType, jsonEncode(toJson()));

  /// A debug form, never shown to a person.
  @override
  String toString() => '$runtimeType(${jsonEncode(toJson())})';
}

/// The server could not be reached: no network, a timeout, a handshake
/// failure, or the server asking to come back later. The engine shows this
/// as "Offline" and retries on the next trigger.
final class RemoteUnreachable extends SyncProblem {
  final UnreachableReason reason;
  final String host;

  /// The HTTP status, for [UnreachableReason.busy].
  final int? status;

  /// The deadline in seconds, for [UnreachableReason.timeout].
  final int? seconds;

  /// The TLS or socket message, for [UnreachableReason.tls] and
  /// [UnreachableReason.network].
  final String? detail;

  const RemoteUnreachable({
    required this.reason,
    required this.host,
    this.status,
    this.seconds,
    this.detail,
  });

  @override
  Map<String, Object?> toJson() => {
    'kind': 'unreachable',
    'reason': reason.name,
    'host': host,
    if (status != null) 'status': status,
    if (seconds != null) 'seconds': seconds,
    if (detail != null) 'detail': detail,
  };
}

/// The provider refused the stored credentials (HTTP 401).
final class RemoteAuthRejected extends SyncProblem
    implements RemoteNeedsAttention {
  final RemoteProvider provider;

  /// The reason the server gave (GitLab's "Token is expired"), if any.
  final String? reason;

  const RemoteAuthRejected({required this.provider, this.reason});

  @override
  Map<String, Object?> toJson() => {
    'kind': 'auth_rejected',
    'provider': provider.name,
    if (reason != null) 'reason': reason,
  };
}

/// The server presented a certificate the system does not trust and that
/// does not match the vault's pinned fingerprint. Carries what the user
/// needs to decide whether to trust it.
final class CertificateRejected extends SyncProblem
    implements RemoteNeedsAttention {
  final String host;
  final String subject;
  final String fingerprint;

  const CertificateRejected({
    required this.host,
    required this.subject,
    required this.fingerprint,
  });

  @override
  Map<String, Object?> toJson() => {
    'kind': 'certificate_rejected',
    'host': host,
    'subject': subject,
    'fingerprint': fingerprint,
  };
}

/// A non-2xx answer the other problems do not cover.
final class RemoteRequestFailed extends SyncProblem {
  final RemoteProvider provider;
  final int status;

  /// The server's own message; without one the view shows the status.
  final String? detail;

  const RemoteRequestFailed({
    required this.provider,
    required this.status,
    this.detail,
  });

  @override
  Map<String, Object?> toJson() => {
    'kind': 'request_failed',
    'provider': provider.name,
    'status': status,
    if (detail != null) 'detail': detail,
  };
}

/// The server answered with something that could not be read.
final class RemoteUnexpectedAnswer extends SyncProblem {
  final RemoteProvider provider;

  /// What the parser reported.
  final String detail;

  const RemoteUnexpectedAnswer({required this.provider, required this.detail});

  @override
  Map<String, Object?> toJson() => {
    'kind': 'unexpected_answer',
    'provider': provider.name,
    'detail': detail,
  };
}

/// GitLab accepted a file but did not say which blob it stored.
final class RemoteBlobIdMissing extends SyncProblem {
  final String path;

  const RemoteBlobIdMissing({required this.path});

  @override
  Map<String, Object?> toJson() => {'kind': 'blob_id_missing', 'path': path};
}

/// A 3xx answer. Redirects are never followed: a GET would silently read a
/// renamed repository and a POST would fail with no explanation.
final class RemoteRedirected extends SyncProblem {
  final RemoteProvider provider;
  final int status;

  /// The `Location` header resolved against the request's URL; null when
  /// absent.
  final String? location;

  const RemoteRedirected({
    required this.provider,
    required this.status,
    this.location,
  });

  @override
  Map<String, Object?> toJson() => {
    'kind': 'redirected',
    'provider': provider.name,
    'status': status,
    if (location != null) 'location': location,
  };
}

/// The vault's repository is no longer the one it was created with. Only a
/// new vault fixes this, so it needs the user's attention.
final class RemoteRepositoryChanged extends SyncProblem
    implements RemoteNeedsAttention {
  final RemoteProvider provider;
  final RepositoryChange change;
  final String repository;

  /// The repository's new name, for [RepositoryChange.renamed].
  final String? newName;

  const RemoteRepositoryChanged({
    required this.provider,
    required this.change,
    required this.repository,
    this.newName,
  });

  @override
  Map<String, Object?> toJson() => {
    'kind': 'repository_changed',
    'provider': provider.name,
    'change': change.name,
    'repository': repository,
    if (newName != null) 'new_name': newName,
  };
}

/// The vault's repository is archived: readable, but GitHub answers every
/// write with 404, which would otherwise read as a lost repository.
final class RemoteRepositoryArchived extends SyncProblem
    implements RemoteNeedsAttention {
  final String repository;

  const RemoteRepositoryArchived({required this.repository});

  @override
  Map<String, Object?> toJson() => {
    'kind': 'repository_archived',
    'repository': repository,
  };
}

/// The vault's branch does not exist in the repository.
final class RemoteBranchMissing extends SyncProblem {
  final String branch;
  final String repository;

  const RemoteBranchMissing({required this.branch, required this.repository});

  @override
  Map<String, Object?> toJson() => {
    'kind': 'branch_missing',
    'branch': branch,
    'repository': repository,
  };
}

/// The vault's folder is a file on the remote.
final class RemoteNotAFolder extends SyncProblem {
  final String path;

  const RemoteNotAFolder({required this.path});

  @override
  Map<String, Object?> toJson() => {'kind': 'not_a_folder', 'path': path};
}

/// GitHub listed the folder only in part, so syncing it could delete files.
final class RemotePartialListing extends SyncProblem {
  final String folder;

  const RemotePartialListing({required this.folder});

  @override
  Map<String, Object?> toJson() => {
    'kind': 'partial_listing',
    'folder': folder,
  };
}

/// The server refused a push to the branch (a protected branch, a token
/// without the right to write).
final class RemotePushRefused extends SyncProblem {
  final RemoteProvider provider;
  final String branch;

  /// The server's own reason.
  final String detail;

  const RemotePushRefused({
    required this.provider,
    required this.branch,
    required this.detail,
  });

  @override
  Map<String, Object?> toJson() => {
    'kind': 'push_refused',
    'provider': provider.name,
    'branch': branch,
    'detail': detail,
  };
}

/// The remote moved on every one of the engine's rounds.
final class SyncKeptChanging extends SyncProblem {
  const SyncKeptChanging();

  @override
  Map<String, Object?> toJson() => {'kind': 'kept_changing'};
}

// --- WebDAV ----------------------------------------------------------------

/// Why a file in a WebDAV vault folder cannot be synced.
enum WebDavFileProblem {
  /// Its bytes are not UTF-8 text.
  notText,

  /// It is larger than the store reads.
  tooLarge,

  /// Its name is not one the mirror can hold (a backslash, for one).
  badName,
}

/// The vault's WebDAV folder is not on the server. A disk that is not
/// mounted can cause it, so a retry may fix it.
final class WebDavFolderMissing extends SyncProblem {
  /// The folder as the vault list names it.
  final String folder;

  const WebDavFolderMissing({required this.folder});

  @override
  Map<String, Object?> toJson() => {
    'kind': 'webdav_folder_missing',
    'folder': folder,
  };
}

/// The vault's WebDAV folder answers, but without the marker file the vault
/// was created with: an empty mount point, a recreated folder, or another
/// account's folder. Never read as an empty folder.
final class WebDavVaultMarkerMissing extends SyncProblem
    implements RemoteNeedsAttention {
  final String marker;

  const WebDavVaultMarkerMissing({required this.marker});

  @override
  Map<String, Object?> toJson() => {
    'kind': 'webdav_vault_marker_missing',
    'marker': marker,
  };
}

/// The server listed a file without an ETag, so neither a remote change nor a
/// stale write could be seen.
final class WebDavVersionMissing extends SyncProblem
    implements RemoteNeedsAttention {
  final String name;

  const WebDavVersionMissing({required this.name});

  @override
  Map<String, Object?> toJson() => {
    'kind': 'webdav_version_missing',
    'name': name,
  };
}

/// The server keeps a file's ETag weak after the settle wait, so a write
/// based on it would be refused on every round. A server clock behind its
/// file times causes it; it may pass on its own.
final class WebDavVersionsWeak extends SyncProblem {
  final String name;

  const WebDavVersionsWeak({required this.name});

  @override
  Map<String, Object?> toJson() => {
    'kind': 'webdav_versions_weak',
    'name': name,
  };
}

/// A synced file in the vault folder that the vault cannot hold. Sync stops
/// in both directions until it is moved or renamed on the server.
final class WebDavFileUnusable extends SyncProblem
    implements RemoteNeedsAttention {
  final String name;
  final WebDavFileProblem reason;

  const WebDavFileUnusable({required this.name, required this.reason});

  @override
  Map<String, Object?> toJson() => {
    'kind': 'webdav_file_unusable',
    'name': name,
    'reason': reason.name,
  };
}

/// The server refused to write or delete a file (401, 403 or 405 on a PUT or
/// DELETE): the account may read the folder but not change it.
final class WebDavWriteRefused extends SyncProblem
    implements RemoteNeedsAttention {
  final int status;

  const WebDavWriteRefused({required this.status});

  @override
  Map<String, Object?> toJson() => {
    'kind': 'webdav_write_refused',
    'status': status,
  };
}

/// The server answered 507 Insufficient Storage.
final class WebDavStorageFull extends SyncProblem {
  const WebDavStorageFull();

  @override
  Map<String, Object?> toJson() => {'kind': 'webdav_storage_full'};
}

/// Anything else: an exception from the file system or a provider that has no
/// problem of its own, or a problem a newer build stored. The text, when
/// there is one, is shown as it came.
final class UnknownSyncProblem extends SyncProblem {
  final String? detail;

  const UnknownSyncProblem({this.detail});

  /// True when there is nothing to show of its own: no [detail], or an empty
  /// one.
  bool get hasNoText => detail == null || detail!.isEmpty;

  @override
  Map<String, Object?> toJson() => {
    'kind': 'unknown',
    if (detail != null) 'detail': detail,
  };
}

// --- Reading the stored form ------------------------------------------------

SyncProblem? _fromMap(Map json) {
  switch (json['kind']) {
    case 'unreachable':
      final reason = _enum(json, 'reason', UnreachableReason.values);
      // The sentence of each reason needs its own field.
      return RemoteUnreachable(
        reason: reason,
        host: _string(json, 'host'),
        status: reason == UnreachableReason.busy
            ? _int(json, 'status')
            : _optInt(json, 'status'),
        seconds: reason == UnreachableReason.timeout
            ? _int(json, 'seconds')
            : _optInt(json, 'seconds'),
        detail:
            reason == UnreachableReason.tls ||
                reason == UnreachableReason.network
            ? _string(json, 'detail')
            : _optString(json, 'detail'),
      );
    case 'auth_rejected':
      return RemoteAuthRejected(
        provider: _enum(json, 'provider', RemoteProvider.values),
        reason: _optString(json, 'reason'),
      );
    case 'certificate_rejected':
      return CertificateRejected(
        host: _string(json, 'host'),
        subject: _string(json, 'subject'),
        fingerprint: _string(json, 'fingerprint'),
      );
    case 'request_failed':
      return RemoteRequestFailed(
        provider: _enum(json, 'provider', RemoteProvider.values),
        status: _int(json, 'status'),
        detail: _optString(json, 'detail'),
      );
    case 'unexpected_answer':
      return RemoteUnexpectedAnswer(
        provider: _enum(json, 'provider', RemoteProvider.values),
        detail: _string(json, 'detail'),
      );
    case 'blob_id_missing':
      return RemoteBlobIdMissing(path: _string(json, 'path'));
    case 'redirected':
      return RemoteRedirected(
        provider: _enum(json, 'provider', RemoteProvider.values),
        status: _int(json, 'status'),
        location: _optString(json, 'location'),
      );
    case 'repository_changed':
      final change = _enum(json, 'change', RepositoryChange.values);
      return RemoteRepositoryChanged(
        provider: _enum(json, 'provider', RemoteProvider.values),
        change: change,
        repository: _string(json, 'repository'),
        newName: change == RepositoryChange.renamed
            ? _string(json, 'new_name')
            : _optString(json, 'new_name'),
      );
    case 'repository_archived':
      return RemoteRepositoryArchived(repository: _string(json, 'repository'));
    case 'branch_missing':
      return RemoteBranchMissing(
        branch: _string(json, 'branch'),
        repository: _string(json, 'repository'),
      );
    case 'not_a_folder':
      return RemoteNotAFolder(path: _string(json, 'path'));
    case 'partial_listing':
      return RemotePartialListing(folder: _string(json, 'folder'));
    case 'push_refused':
      return RemotePushRefused(
        provider: _enum(json, 'provider', RemoteProvider.values),
        branch: _string(json, 'branch'),
        detail: _string(json, 'detail'),
      );
    case 'kept_changing':
      return const SyncKeptChanging();
    case 'webdav_folder_missing':
      return WebDavFolderMissing(folder: _string(json, 'folder'));
    case 'webdav_vault_marker_missing':
      return WebDavVaultMarkerMissing(marker: _string(json, 'marker'));
    case 'webdav_version_missing':
      return WebDavVersionMissing(name: _string(json, 'name'));
    case 'webdav_versions_weak':
      return WebDavVersionsWeak(name: _string(json, 'name'));
    case 'webdav_file_unusable':
      return WebDavFileUnusable(
        name: _string(json, 'name'),
        reason: _enum(json, 'reason', WebDavFileProblem.values),
      );
    case 'webdav_write_refused':
      return WebDavWriteRefused(status: _int(json, 'status'));
    case 'webdav_storage_full':
      return const WebDavStorageFull();
    case 'unknown':
      return UnknownSyncProblem(detail: _optString(json, 'detail'));
  }
  return null;
}

String _string(Map json, String key) {
  final value = json[key];
  if (value is String) return value;
  throw FormatException(key);
}

String? _optString(Map json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is String) return value;
  throw FormatException(key);
}

int _int(Map json, String key) {
  final value = json[key];
  if (value is int) return value;
  throw FormatException(key);
}

int? _optInt(Map json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is int) return value;
  throw FormatException(key);
}

T _enum<T extends Enum>(Map json, String key, List<T> values) {
  final value = json[key];
  for (final candidate in values) {
    if (candidate.name == value) return candidate;
  }
  throw FormatException(key);
}
