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
/// - Versions are ETags, trusted only once the file's last change is old
///   enough that no later write can share its second: Nextcloud keeps a
///   file's ETag when it is rewritten within the second of its last write.
///   A listed file changed less than [settledAge] before the listing's
///   `Date`, or with a weak tag, is listed again after [settleDelay]; one
///   still unsettled is handed out weak (`W/`), so it never equals the
///   settled tag. A put's version comes from reading the file back once the
///   write is [settleDelay] old.
/// - Only visible `.yaml` and `.md` files are synced; anything else in the
///   folder is left alone.
/// - Every write carries `If-Match` or `If-None-Match: *`, and a stale
///   batch sends nothing.
class WebDavRemoteStore implements RemoteStore {
  /// The largest file the store reads.
  static const maxFileBytes = 4 * 1024 * 1024;

  /// Listings after the first, while a synced file's tag is unsettled.
  static const _maxRelistings = 2;

  /// How long before the listing's `Date` a file must have changed for its
  /// tag to be taken as listed. Both dates are in whole seconds, so two of
  /// them leave a second for the server to answer in.
  static const settledAge = Duration(seconds: 2);

  final WebDavApi api;
  final WebDavSettings settings;

  /// How long a tag is given to settle: Apache keeps one weak for the
  /// second after a change, and Nextcloud may keep a file's tag for a
  /// rewrite within that second.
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
    // Capped while it is read: a listing may give no length, or a wrong one.
    final DavGet got;
    try {
      got = await api.get(settings.fileUri(name), maxBytes: maxFileBytes);
    } on DavAnswerTooLarge {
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

    final written = <String, _Written>{};
    var created = false;
    for (final change in changes) {
      final name = change.name;
      // FlatPlan never makes such a name; it stays local.
      if (!isSyncedName(name)) continue;
      switch (change) {
        case RemotePut(:final content, :final expectedVersion):
          await _put(name, content, expectedVersion);
          if (expectedVersion == null) created = true;
          written[name] = _Written(content, expectedVersion);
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

    return _verify(written);
  }

  Future<void> _put(String name, String content, String? expectedVersion) async {
    try {
      await api.put(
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

  /// The version of each put: the strong tag of a GET of the same body,
  /// sent once the writes are [settleDelay] old, so that any later write
  /// falls in a later second and changes the tag. A weak tag is read again
  /// once more after [settleDelay]. Another body (someone wrote in between,
  /// maybe under the same tag), a tag still weak, or the very tag the write
  /// replaced (the server kept it, so other devices would never see the
  /// change) gives no version: the file stays dirty and the engine settles
  /// it by content at its next pull. A failed GET never fails the batch.
  Future<Map<String, String>> _verify(Map<String, _Written> written) async {
    final versions = <String, String>{};
    var pending = written;
    for (var round = 0; round < 2 && pending.isNotEmpty; round++) {
      await Future<void>.delayed(settleDelay);
      final weak = <String, _Written>{};
      for (final MapEntry(key: name, value: write) in pending.entries) {
        final DavGet got;
        try {
          // Longer than the limit is not what was written: no version.
          got = await api.get(settings.fileUri(name), maxBytes: maxFileBytes);
        } on Exception {
          continue;
        }
        final etag = got.etag;
        if (etag == null || !_sameBytes(got.bytes, utf8.encode(write.content))) continue;
        if (etag.startsWith('W/')) {
          weak[name] = write;
        } else if (write.replaced == null || etag != _strong(write.replaced!)) {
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
      if (entry.isWeak) {
        tags[name] = etag;
        weak.add(name);
      } else if (_isFresh(entry.lastModified, listing.date)) {
        tags[name] = 'W/$etag';
        weak.add(name);
      } else {
        tags[name] = etag;
      }
    }
    return _Listing(tags, weak);
  }

  /// Whether a file changed at [lastModified] may still be rewritten under
  /// its tag, judged against the listing's [date]. A date in the server's
  /// future counts as fresh: the clocks disagree, and fresh is the side that
  /// waits rather than trusts. Without both dates nothing can be judged, and
  /// the tag is taken as listed.
  static bool _isFresh(DateTime? lastModified, DateTime? date) =>
      lastModified != null && date != null && date.difference(lastModified) < settledAge;

  static String _strong(String version) => version.startsWith('W/') ? version.substring(2) : version;

  static bool _sameBytes(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// A put of [content] over the version [replaced] (null for a create).
class _Written {
  final String content;
  final String? replaced;

  const _Written(this.content, this.replaced);
}

class _Listing {
  /// Synced name → tag as listed (`W/` kept).
  final Map<String, String> tags;

  /// The synced names whose tag is weak or fresh: handed out with `W/`.
  final Set<String> weak;

  const _Listing(this.tags, this.weak);
}
