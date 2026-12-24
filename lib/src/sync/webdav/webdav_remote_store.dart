import 'dart:convert';

import '../../storage/vault_workspace.dart';
import '../remote_store.dart';
import 'webdav_api.dart';
import 'webdav_settings.dart';

/// A vault folder on a WebDAV server, synced file by file.
///
/// - Every listing must hold the vault's marker file, so an empty mount
///   point, a recreated folder or another account's folder is an error and
///   never an empty vault.
/// - Versions are ETags. A weak one is listed again after [settleDelay]; one
///   still weak keeps its `W/`, so it never equals the later strong tag.
/// - Only visible `.yaml` and `.md` files are synced; anything else in the
///   folder is left alone.
/// - Every write carries `If-Match` or `If-None-Match: *`, and a stale
///   batch sends nothing.
class WebDavRemoteStore implements RemoteStore {
  /// The largest file the store reads.
  static const maxFileBytes = 4 * 1024 * 1024;

  /// Listings after the first, while a synced file's tag is weak.
  static const _maxRelistings = 2;

  final WebDavApi api;
  final WebDavSettings settings;

  /// How long a weak tag is given to turn strong (Apache keeps one weak for
  /// the second after a change).
  final Duration settleDelay;

  WebDavRemoteStore({
    required this.api,
    required this.settings,
    this.settleDelay = const Duration(milliseconds: 1200),
  });

  /// Whether the store syncs a file of this name: visible, and of a kind
  /// FlatPlan writes (period `.yaml` files, `current_stats.md`, and their
  /// `.conflict-` copies).
  static bool isSyncedName(String name) =>
      !name.startsWith('.') && (name.endsWith('.yaml') || name.endsWith('.md'));

  @override
  Future<Map<String, String>> listTree() async => (await _settledListing()).tags;

  @override
  Future<RemoteFile> read(String name) async {
    final got = await api.get(settings.fileUri(name));
    if (got.bytes.length > maxFileBytes) {
      throw WebDavFileUnusable(name: name, reason: WebDavFileProblem.tooLarge);
    }
    final String content;
    try {
      content = utf8.decode(got.bytes);
    } on FormatException {
      throw WebDavFileUnusable(name: name, reason: WebDavFileProblem.notText);
    }
    final etag = got.etag;
    if (etag == null) throw WebDavVersionMissing(name: name);
    return RemoteFile(content: content, version: etag);
  }

  @override
  Future<Map<String, String>> writeBatch(List<RemoteChange> changes) async {
    final current = await _settledListing();

    final stale = <String>[];
    for (final change in changes) {
      if (!isSyncedName(change.name)) continue;
      final live = current.tags[change.name];
      final expected = change.expectedVersion;
      final isStale = switch (change) {
        RemotePut() => expected == null ? live != null : live != expected,
        RemoteDelete() => live != expected,
      };
      if (isStale) stale.add(change.name);
    }
    if (stale.isNotEmpty) throw RemoteConflict(stale);

    // An If-Match on a weak tag is refused on every round, which would end
    // as "kept changing" with no word on why.
    for (final change in changes) {
      if (change.expectedVersion != null && current.weak.contains(change.name)) {
        throw WebDavVersionsWeak(name: change.name);
      }
    }

    final versions = <String, String>{};
    final toVerify = <String, String>{};
    var created = false;
    for (final change in changes) {
      final name = change.name;
      // FlatPlan never makes such a name; it stays local.
      if (!isSyncedName(name)) continue;
      switch (change) {
        case RemotePut(:final content, :final expectedVersion):
          final etag = await _put(name, content, expectedVersion);
          if (expectedVersion == null) created = true;
          if (etag != null && !etag.startsWith('W/')) {
            versions[name] = etag;
          } else {
            toVerify[name] = content;
          }
        case RemoteDelete(:final expectedVersion?):
          await _delete(name, expectedVersion);
        case RemoteDelete():
          // A delete always carries the version it was based on.
          throw StateError('delete of $name without a version');
      }
    }

    // A create with If-None-Match: * is the one write that also succeeds in
    // a bare mount point: make sure the folder is still the vault's.
    if (created) await _checkMarker();

    versions.addAll(await _verify(toVerify));
    return versions;
  }

  Future<String?> _put(String name, String content, String? expectedVersion) async {
    try {
      return await api.put(
        settings.fileUri(name),
        utf8.encode(content),
        ifMatch: expectedVersion == null ? null : _strong(expectedVersion),
        ifNoneMatch: expectedVersion == null,
      );
    } on RemoteAuthRejected {
      // The listing just passed with the same credentials: a 401 here is
      // Apache refusing a read-only account.
      throw const WebDavWriteRefused(status: 401);
    } on RemoteRequestFailed catch (e) {
      throw switch (e.status) {
        412 => RemoteConflict([name]),
        // A PUT with a precondition on a missing file answers 412, so these
        // mean the folder.
        404 || 409 => WebDavFolderMissing(folder: settings.locationLine),
        403 || 405 => WebDavWriteRefused(status: e.status),
        _ => e,
      };
    }
  }

  Future<void> _delete(String name, String expectedVersion) async {
    try {
      await api.delete(settings.fileUri(name), ifMatch: _strong(expectedVersion));
    } on RemoteAuthRejected {
      throw const WebDavWriteRefused(status: 401);
    } on RemoteRequestFailed catch (e) {
      throw switch (e.status) {
        412 || 404 => RemoteConflict([name]),
        403 || 405 => WebDavWriteRefused(status: e.status),
        _ => e,
      };
    }
  }

  Future<void> _checkMarker() async {
    try {
      final entry = await api.stat(settings.fileUri(settings.marker));
      if (entry.isCollection) throw WebDavVaultMarkerMissing(marker: settings.marker);
    } on RemoteRequestFailed catch (e) {
      if (e.status == 404) throw WebDavVaultMarkerMissing(marker: settings.marker);
      rethrow;
    }
  }

  /// The version of each put the server gave no strong tag for: a GET of
  /// the same body with a strong tag, waiting [settleDelay] once for weak
  /// ones. Anything else gives no version, and the engine settles that file
  /// by content at its next pull; a failed GET never fails the batch.
  Future<Map<String, String>> _verify(Map<String, String> written) async {
    final versions = <String, String>{};
    var pending = written;
    for (var round = 0; round < 2 && pending.isNotEmpty; round++) {
      if (round > 0) await Future<void>.delayed(settleDelay);
      final weak = <String, String>{};
      for (final MapEntry(key: name, value: content) in pending.entries) {
        final DavGet got;
        try {
          got = await api.get(settings.fileUri(name));
        } on Exception {
          continue;
        }
        final etag = got.etag;
        if (etag == null || !_sameBytes(got.bytes, utf8.encode(content))) continue;
        if (etag.startsWith('W/')) {
          weak[name] = content;
        } else {
          versions[name] = etag;
        }
      }
      pending = weak;
    }
    return versions;
  }

  Future<_Listing> _settledListing() async {
    var listing = await _listing();
    for (var i = 0; i < _maxRelistings && listing.weak.isNotEmpty; i++) {
      await Future<void>.delayed(settleDelay);
      listing = await _listing();
    }
    return listing;
  }

  Future<_Listing> _listing() async {
    final DavListing listing;
    try {
      listing = await api.list(settings.folderUri);
    } on RemoteRequestFailed catch (e) {
      if (e.status == 404) throw WebDavFolderMissing(folder: settings.locationLine);
      rethrow;
    }
    if (!listing.folder.isCollection) throw RemoteNotAFolder(path: settings.locationLine);
    if (!listing.children.any((c) => !c.isCollection && c.name == settings.marker)) {
      throw WebDavVaultMarkerMissing(marker: settings.marker);
    }

    final tags = <String, String>{};
    final weak = <String>{};
    for (final entry in listing.children) {
      final name = entry.name;
      if (entry.isCollection || !isSyncedName(name)) continue;
      try {
        assertSafeName(name);
      } on ArgumentError {
        throw WebDavFileUnusable(name: name, reason: WebDavFileProblem.badName);
      }
      final etag = entry.etag;
      if (etag == null) throw WebDavVersionMissing(name: name);
      if ((entry.length ?? 0) > maxFileBytes) {
        throw WebDavFileUnusable(name: name, reason: WebDavFileProblem.tooLarge);
      }
      tags[name] = etag;
      if (entry.isWeak) weak.add(name);
    }
    return _Listing(tags, weak);
  }

  static String _strong(String version) => version.startsWith('W/') ? version.substring(2) : version;

  static bool _sameBytes(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

class _Listing {
  /// Synced name → tag as listed (`W/` kept).
  final Map<String, String> tags;

  /// The synced names whose tag is weak.
  final Set<String> weak;

  const _Listing(this.tags, this.weak);
}
