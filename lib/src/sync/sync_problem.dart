import 'dart:convert';

/// The service a remote vault lives on, which a problem came from. The
/// names equal the vault kind ids, and a view picks its wording by [name].
enum RemoteProvider { gitlab, gitea, github, s3, webdav }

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

/// A 3xx answer that was not followed. Gitea, GitHub, S3 and WebDAV follow
/// none: a GET would silently read a renamed repository and a POST would fail
/// with no explanation. GitLab, which addresses a project by its number,
/// follows a GET's on the server's own origin; the token goes nowhere else.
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

// --- S3 ---------------------------------------------------------------------

/// Why an S3 server refused the vault's access key.
enum S3KeyRejection {
  /// The server knows no key of that ID (`InvalidAccessKeyId`).
  unknownKey,

  /// The secret does not belong to the ID (`SignatureDoesNotMatch`).
  signatureMismatch,
}

/// What a request refused with [S3AccessDenied] was trying to do.
enum S3Operation { list, read, write, delete }

/// The S3 server does not accept the vault's access key or its secret.
final class S3KeyRejected extends SyncProblem implements RemoteNeedsAttention {
  final S3KeyRejection reason;
  final String accessKeyId;

  const S3KeyRejected({required this.reason, required this.accessKeyId});

  @override
  Map<String, Object?> toJson() => {
    'kind': 's3_key_rejected',
    'reason': reason.name,
    'access_key_id': accessKeyId,
  };
}

/// The key is valid but may not do [operation] on [key] (an object key, or
/// the folder's prefix for a listing) in [bucket].
final class S3AccessDenied extends SyncProblem implements RemoteNeedsAttention {
  final S3Operation operation;
  final String bucket;
  final String key;

  /// The server's own message, if any.
  final String? detail;

  const S3AccessDenied({
    required this.operation,
    required this.bucket,
    required this.key,
    this.detail,
  });

  @override
  Map<String, Object?> toJson() => {
    'kind': 's3_access_denied',
    'operation': operation.name,
    'bucket': bucket,
    'key': key,
    if (detail != null) 'detail': detail,
  };
}

/// The vault's bucket does not exist (any more) on the server.
final class S3BucketMissing extends SyncProblem
    implements RemoteNeedsAttention {
  final String bucket;

  const S3BucketMissing({required this.bucket});

  @override
  Map<String, Object?> toJson() => {
    'kind': 's3_bucket_missing',
    'bucket': bucket,
  };
}

/// The bucket is in another region than the vault signs for, or the server
/// redirected to another endpoint. [region] is the one the server named.
final class S3WrongRegion extends SyncProblem implements RemoteNeedsAttention {
  final String bucket;
  final String? region;

  const S3WrongRegion({required this.bucket, this.region});

  @override
  Map<String, Object?> toJson() => {
    'kind': 's3_wrong_region',
    'bucket': bucket,
    if (region != null) 'region': region,
  };
}

/// The server refused a request because this device's clock is too far
/// off (`RequestTimeTooSkewed`): every signature carries the time.
final class S3ClockSkewed extends SyncProblem implements RemoteNeedsAttention {
  final String host;

  const S3ClockSkewed({required this.host});

  @override
  Map<String, Object?> toJson() => {'kind': 's3_clock_skewed', 'host': host};
}

/// The server listed the folder only in part (a truncated page without a
/// continuation token, a token seen before, or more pages than any vault
/// has), so syncing it could delete files that exist.
final class S3PartialListing extends SyncProblem
    implements RemoteNeedsAttention {
  final String bucket;
  final String folder;

  const S3PartialListing({required this.bucket, required this.folder});

  @override
  Map<String, Object?> toJson() => {
    'kind': 's3_partial_listing',
    'bucket': bucket,
    'folder': folder,
  };
}

/// What happened to an S3 vault folder's `.flatplan-vault` marker.
enum S3FolderChange {
  /// The marker is gone: the folder was emptied, deleted or recreated, or
  /// the key now sees another bucket.
  markerMissing,

  /// The marker holds another vault's id.
  markerReplaced,
}

/// The vault's folder is no longer the one the vault was created on, so
/// syncing it could empty the mirror.
final class S3FolderChanged extends SyncProblem
    implements RemoteNeedsAttention {
  final String bucket;
  final String folder;
  final S3FolderChange change;

  const S3FolderChanged({
    required this.bucket,
    required this.folder,
    required this.change,
  });

  @override
  Map<String, Object?> toJson() => {
    'kind': 's3_folder_changed',
    'bucket': bucket,
    'folder': folder,
    'change': change.name,
  };
}

/// An object in the vault folder is larger than any file FlatPlan writes.
final class S3ObjectTooLarge extends SyncProblem
    implements RemoteNeedsAttention {
  final String bucket;
  final String key;

  /// In bytes.
  final int size;

  const S3ObjectTooLarge({
    required this.bucket,
    required this.key,
    required this.size,
  });

  @override
  Map<String, Object?> toJson() => {
    'kind': 's3_object_too_large',
    'bucket': bucket,
    'key': key,
    'size': size,
  };
}

/// An object in the vault folder is not UTF-8 text.
final class S3ObjectNotText extends SyncProblem
    implements RemoteNeedsAttention {
  final String bucket;
  final String key;

  const S3ObjectNotText({required this.bucket, required this.key});

  @override
  Map<String, Object?> toJson() => {
    'kind': 's3_object_not_text',
    'bucket': bucket,
    'key': key,
  };
}

/// What made an S3 answer unusable, beyond an answer that is not XML at
/// all (that one is a [RemoteUnexpectedAnswer] carrying the parser's own
/// message).
enum S3AnswerFault {
  /// The answer to a listing is another document; [S3UnexpectedAnswer.value]
  /// is its root element's name (`ListAllMyBucketsResult`, `html`, …).
  notAListing,

  /// The listing names another bucket, given as the value.
  otherBucket,

  /// The listing is for another prefix, given as the value (empty when it
  /// names none).
  otherPrefix,

  /// The listing does not say whether more pages follow.
  noTruncationFlag,

  /// A listed object has no key, ETag or size.
  entryIncomplete,

  /// A listed subfolder has no prefix.
  subfolderIncomplete,

  /// The listing holds a key outside the folder, given as the value.
  keyOutsideFolder,

  /// The connect probe's own object, a fresh random name, already existed:
  /// the server answers every `If-None-Match` as if the object were there.
  probeObjectExists,
}

/// The S3 server answered something FlatPlan cannot take for what it asked;
/// reading it anyway could make a folder look empty. Like
/// [RemoteUnexpectedAnswer] it is not [RemoteNeedsAttention]: a captive
/// portal's page answers the same way and goes away on its own.
final class S3UnexpectedAnswer extends SyncProblem {
  final S3AnswerFault fault;

  /// The server's own name, prefix or key the fault is about, where it has
  /// one.
  final String? value;

  const S3UnexpectedAnswer({required this.fault, this.value});

  @override
  Map<String, Object?> toJson() => {
    'kind': 's3_unexpected_answer',
    'fault': fault.name,
    if (value != null) 'value': value,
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
    case 's3_key_rejected':
      return S3KeyRejected(
        reason: _enum(json, 'reason', S3KeyRejection.values),
        accessKeyId: _string(json, 'access_key_id'),
      );
    case 's3_access_denied':
      return S3AccessDenied(
        operation: _enum(json, 'operation', S3Operation.values),
        bucket: _string(json, 'bucket'),
        key: _string(json, 'key'),
        detail: _optString(json, 'detail'),
      );
    case 's3_bucket_missing':
      return S3BucketMissing(bucket: _string(json, 'bucket'));
    case 's3_wrong_region':
      return S3WrongRegion(
        bucket: _string(json, 'bucket'),
        region: _optString(json, 'region'),
      );
    case 's3_clock_skewed':
      return S3ClockSkewed(host: _string(json, 'host'));
    case 's3_partial_listing':
      return S3PartialListing(
        bucket: _string(json, 'bucket'),
        folder: _string(json, 'folder'),
      );
    case 's3_folder_changed':
      return S3FolderChanged(
        bucket: _string(json, 'bucket'),
        folder: _string(json, 'folder'),
        change: _enum(json, 'change', S3FolderChange.values),
      );
    case 's3_object_too_large':
      return S3ObjectTooLarge(
        bucket: _string(json, 'bucket'),
        key: _string(json, 'key'),
        size: _int(json, 'size'),
      );
    case 's3_object_not_text':
      return S3ObjectNotText(
        bucket: _string(json, 'bucket'),
        key: _string(json, 'key'),
      );
    case 's3_unexpected_answer':
      return S3UnexpectedAnswer(
        fault: _enum(json, 'fault', S3AnswerFault.values),
        value: _optString(json, 'value'),
      );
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
