import 'dart:convert';

import '../../storage/vault_workspace.dart';
import '../remote_store.dart';
import 's3_api.dart';
import 's3_settings.dart';

/// Whether [name], a key's part after the vault prefix, is a file the store
/// syncs: a plain file name the vault workspace accepts, not starting with
/// `.`. FlatPlan never writes such a name, so skipping it can never drop a
/// file a device synced (the marker, probe objects, `.DS_Store`).
bool isS3SyncedName(String name) {
  if (name.startsWith('.')) return false;
  try {
    assertSafeName(name);
    return true;
  } on ArgumentError {
    return false;
  }
}

/// The files of [listing] a vault on [settings] syncs, by name with their
/// ETags. An object too large to be a period file stops sync and is named,
/// so a folder holding a backup or a photo is caught rather than read.
Map<String, String> s3SyncedFiles(S3Listing listing, S3Settings settings) {
  final files = <String, String>{};
  for (final object in listing.objects) {
    final name = object.key.substring(settings.prefix.length);
    if (!isS3SyncedName(name)) continue;
    if (object.size > s3MaxObjectBytes) {
      throw S3ObjectTooLarge(
        bucket: settings.bucket,
        key: object.key,
        size: object.size,
      );
    }
    files[name] = object.etag;
  }
  return files;
}

/// A vault folder in an S3 bucket. S3 writes object by object, so a batch
/// can stop halfway; the engine's recovery after a partial push covers
/// that.
class S3RemoteStore implements RemoteStore {
  final S3Api api;

  /// The marker's ETag this store last saw with the right content.
  String? _markerEtag;

  /// Each condition is sent unless the probe found it refused or the
  /// server answered 501 to it during this store's life.
  bool _putIfMatch;
  bool _putIfNoneMatch;
  bool _deleteIfMatch;

  S3RemoteStore({required this.api})
    : _markerEtag = api.settings.markerEtag,
      _putIfMatch = api.settings.putIfMatch != S3Condition.refused,
      _putIfNoneMatch = api.settings.putIfNoneMatch != S3Condition.refused,
      _deleteIfMatch = api.settings.deleteIfMatch != S3Condition.refused;

  S3Settings get settings => api.settings;

  @override
  Future<Map<String, String>> listTree() async {
    final listing = await api.listFolder(settings.prefix);
    await _checkMarker(listing);

    return s3SyncedFiles(listing, settings);
  }

  /// Refuses a folder whose marker is gone or holds another vault's id: an
  /// emptied, replaced or different folder would otherwise empty the
  /// mirror.
  Future<void> _checkMarker(S3Listing listing) async {
    final marker = listing.objects
        .where((o) => o.key == settings.markerKey)
        .firstOrNull;
    final id = settings.markerId;
    if (marker == null || id == null) {
      throw _folderChanged(S3FolderChange.markerMissing);
    }
    if (marker.etag == _markerEtag) return;

    // Another ETag over the same content (a copied bucket, a server that
    // makes its own ETags) is the same vault; read it to know.
    final S3File file;
    try {
      file = await api.getObject(
        settings.markerKey,
        maxBytes: s3MaxMarkerBytes,
      );
    } on S3NoSuchKey {
      throw _folderChanged(S3FolderChange.markerMissing);
    } on S3ObjectTooLarge {
      throw _folderChanged(S3FolderChange.markerReplaced);
    }
    final content = utf8.decode(file.bytes, allowMalformed: true).trim();
    if (content != id) throw _folderChanged(S3FolderChange.markerReplaced);
    _markerEtag = marker.etag;
  }

  S3FolderChanged _folderChanged(S3FolderChange change) => S3FolderChanged(
    bucket: settings.bucket,
    folder: settings.folder,
    change: change,
  );

  @override
  Future<RemoteFile> read(String name) async {
    final key = settings.keyOf(name);
    final S3File file;
    try {
      file = await api.getObject(key);
    } on S3NoSuchKey {
      // Deleted by another device since the listing; the next sync's
      // listing no longer has it.
      throw const SyncKeptChanging();
    }
    final String content;
    try {
      content = utf8.decode(file.bytes);
    } on FormatException {
      throw S3ObjectNotText(bucket: settings.bucket, key: key);
    }
    // The engine records the listing's version, never the read's.
    return RemoteFile(content: content, version: file.etag ?? '');
  }

  @override
  Future<Map<String, String>> writeBatch(List<RemoteChange> all) async {
    // Only names a listing shows: a name [listTree] hides (a dot-file the
    // mirror picked up, or `.flatplan-vault` itself) would be written,
    // then read as deleted on the next pull, and on a server that ignores
    // conditions it could replace the marker. Left out, it gets no
    // version, so the engine keeps it dirty and the local file stays.
    final changes = [
      for (final change in all)
        if (isS3SyncedName(change.name)) change,
    ];
    if (changes.isEmpty) return {};

    // A fresh, complete listing (and the marker check): the only check a
    // server that ignores conditions gets.
    final current = await listTree();

    final stale = <String>[];
    for (final change in changes) {
      final live = current[change.name];
      switch (change) {
        case RemotePut(:final expectedVersion):
          if (expectedVersion == null
              ? live != null
              : live != expectedVersion) {
            stale.add(change.name);
          }
        case RemoteDelete(:final expectedVersion):
          if (live != expectedVersion) stale.add(change.name);
      }
    }
    if (stale.isNotEmpty) throw RemoteConflict(stale);

    // Puts before deletes, so a batch that stops halfway leaves a duplicate
    // rather than a gap; period files last among the puts, so a stopped
    // batch of a period and the stats is less likely to leave a conflict
    // copy (the design's section 5).
    final puts = changes.whereType<RemotePut>().toList();
    final ordered = [
      ...puts.where((p) => !p.name.endsWith('.yaml')),
      ...puts.where((p) => p.name.endsWith('.yaml')),
    ];
    final versions = <String, String>{};
    for (final put in ordered) {
      final etag = await _put(put);
      if (etag != null) versions[put.name] = etag;
    }
    for (final delete in changes.whereType<RemoteDelete>()) {
      await _delete(delete);
    }
    return versions;
  }

  Future<String?> _put(RemotePut put) async {
    final key = settings.keyOf(put.name);
    final expected = put.expectedVersion;
    final isNew = expected == null;
    final conditional = isNew ? _putIfNoneMatch : _putIfMatch;
    try {
      return await api.putObject(
        key,
        put.content,
        ifMatch: !isNew && conditional ? expected : null,
        ifNoneMatch: isNew && conditional ? '*' : null,
      );
    } on S3PreconditionFailed {
      throw RemoteConflict([put.name]);
    } on S3ConditionsNotImplemented {
      if (isNew) {
        _putIfNoneMatch = false;
      } else {
        _putIfMatch = false;
      }
      return api.putObject(key, put.content);
    }
  }

  Future<void> _delete(RemoteDelete delete) async {
    final key = settings.keyOf(delete.name);
    try {
      await api.deleteObject(
        key,
        ifMatch: _deleteIfMatch ? delete.expectedVersion : null,
      );
    } on S3PreconditionFailed {
      throw RemoteConflict([delete.name]);
    } on S3ConditionsNotImplemented {
      // Only the DELETE condition: PUTs keep theirs.
      _deleteIfMatch = false;
      await _deletePlain(key);
    } on S3NoSuchKey {
      // Already gone.
    }
  }

  Future<void> _deletePlain(String key) async {
    try {
      await api.deleteObject(key);
    } on S3NoSuchKey {
      // Already gone.
    }
  }
}
