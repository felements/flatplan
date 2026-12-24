import 'dart:convert';

import '../remote_store.dart';
import 'webdav_api.dart';

/// What the connect probe found that would put data at risk.
enum WebDavUnsafeReason {
  /// A create with `If-None-Match: *` overwrote an existing file.
  ignoresIfNoneMatch,

  /// A write with a wrong `If-Match` went through.
  ignoresIfMatch,

  /// A file whose name starts with `.` was stored but not listed.
  hidesDotFiles,

  /// A listing gave a file no ETag.
  noVersions,

  /// Tags stayed weak after the settle wait.
  weakVersions,

  /// A PUT answer, a GET and a listing gave the same file different tags.
  tagsDiffer,

  /// A write with the file's current tag was refused.
  refusesCurrentVersion,
}

/// What [probeWebDavWrites] found. [leftovers] names the probe files it
/// could not delete; they harm nothing, and the form says so.
sealed class WebDavProbeResult {
  final List<String> leftovers;

  const WebDavProbeResult(this.leftovers);
}

/// The server honours both preconditions, in refusing and in accepting.
final class WebDavProbePassed extends WebDavProbeResult {
  const WebDavProbePassed(super.leftovers);
}

/// The account may not write in the folder.
final class WebDavProbeReadOnly extends WebDavProbeResult {
  const WebDavProbeReadOnly(super.leftovers);
}

final class WebDavProbeUnsafe extends WebDavProbeResult {
  final WebDavUnsafeReason reason;

  const WebDavProbeUnsafe(this.reason, super.leftovers);
}

/// A probe outcome, thrown inside the probe and caught at its end.
class _Outcome implements Exception {
  final WebDavUnsafeReason? unsafe;

  const _Outcome.readOnly() : unsafe = null;
  const _Outcome.unsafe(WebDavUnsafeReason this.unsafe);
}

/// The text of the probe files; it says what they are to whoever finds one.
const _probeText =
    'FlatPlan checks with this file that the server keeps files safe from '
    'being overwritten. It is deleted right away.\n';

/// Proves that the server in [folder] refuses stale writes and accepts
/// current ones, with two hidden files, `.flatplan-check-<id>-a` and `-b`,
/// that it always deletes again. [id] is 8 hex digits, fresh for each run.
///
/// The steps (design, section 4 "Probe"): two creates; a create over an
/// existing file must be refused; a listing, settled while a tag is weak,
/// must show both files with strong tags; then, judged by those tags, a
/// write and a delete with a wrong `If-Match` must be refused; a GET must
/// give the listed tag; a write and a delete with the current tag must go
/// through.
///
/// Throws what [WebDavApi] throws for anything that is not a probe outcome
/// (an unreachable server, a certificate to trust).
Future<WebDavProbeResult> probeWebDavWrites(
  WebDavApi api,
  Uri folder, {
  required String id,
  Duration settleDelay = const Duration(milliseconds: 1200),
}) async {
  final nameA = '.flatplan-check-$id-a';
  final nameB = '.flatplan-check-$id-b';
  final uriA = folder.resolve(Uri.encodeComponent(nameA));
  final uriB = folder.resolve(Uri.encodeComponent(nameB));
  final body = utf8.encode(_probeText);

  try {
    // 1. Two creates.
    final putTag = await _write(() => api.put(uriA, body, ifNoneMatch: true));
    await _write(() => api.put(uriB, body, ifNoneMatch: true));

    // 2. A create over an existing file must be refused.
    if (await _refused(() => api.put(uriA, body, ifNoneMatch: true)) == false) {
      throw const _Outcome.unsafe(WebDavUnsafeReason.ignoresIfNoneMatch);
    }

    // 3. Both files listed, with strong tags once settled.
    var tags = await _listedTags(api, folder, nameA, nameB);
    for (var i = 0; i < 2 && tags.any(_isWeak); i++) {
      await Future<void>.delayed(settleDelay);
      tags = await _listedTags(api, folder, nameA, nameB);
    }
    if (tags.any(_isWeak)) throw const _Outcome.unsafe(WebDavUnsafeReason.weakVersions);
    final [tagA, tagB] = tags;
    if (putTag != null && !_isWeak(putTag) && putTag != tagA) {
      throw const _Outcome.unsafe(WebDavUnsafeReason.tagsDiffer);
    }

    // 4. Judged by strong tags: a wrong If-Match must be refused.
    const never = '"flatplan-never"';
    if (await _refused(() => api.put(uriA, body, ifMatch: never)) == false ||
        await _refused(() => api.delete(uriB, ifMatch: never)) == false) {
      throw const _Outcome.unsafe(WebDavUnsafeReason.ignoresIfMatch);
    }

    // 5. A GET gives the listed tag.
    if ((await api.get(uriA)).etag != tagA) {
      throw const _Outcome.unsafe(WebDavUnsafeReason.tagsDiffer);
    }

    // 6. The current tag must be accepted.
    if (await _refused(() => api.put(uriA, body, ifMatch: tagA)) != false ||
        await _refused(() => api.delete(uriB, ifMatch: tagB)) != false) {
      throw const _Outcome.unsafe(WebDavUnsafeReason.refusesCurrentVersion);
    }
    return WebDavProbePassed(await _cleanUp(api, {nameA: uriA, nameB: uriB}));
  } on _Outcome catch (outcome) {
    final leftovers = await _cleanUp(api, {nameA: uriA, nameB: uriB});
    final unsafe = outcome.unsafe;
    return unsafe == null ? WebDavProbeReadOnly(leftovers) : WebDavProbeUnsafe(unsafe, leftovers);
  } catch (_) {
    await _cleanUp(api, {nameA: uriA, nameB: uriB});
    rethrow;
  }
}

bool _isWeak(String tag) => tag.startsWith('W/');

/// A write the account must be allowed: a refusal of it is read-only. A 401
/// counts too: the credentials have just been accepted for reading, and
/// Apache answers 401 to an account that may only read.
Future<T> _write<T>(Future<T> Function() request) async {
  try {
    return await request();
  } on RemoteAuthRejected {
    throw const _Outcome.readOnly();
  } on RemoteRequestFailed catch (e) {
    if (e.status == 403 || e.status == 405) throw const _Outcome.readOnly();
    rethrow;
  }
}

/// True when the server refused [request] with 412, false when it went
/// through; anything else is thrown.
Future<bool> _refused(Future<void> Function() request) async {
  try {
    await request();
    return false;
  } on RemoteRequestFailed catch (e) {
    if (e.status == 412) return true;
    rethrow;
  }
}

/// The listed tags of the two probe files, in order.
Future<List<String>> _listedTags(WebDavApi api, Uri folder, String nameA, String nameB) async {
  final listing = await api.list(folder);
  final byName = {for (final c in listing.children) c.name: c};
  final a = byName[nameA];
  final b = byName[nameB];
  if (a == null || b == null) throw const _Outcome.unsafe(WebDavUnsafeReason.hidesDotFiles);
  final tagA = a.etag;
  final tagB = b.etag;
  if (tagA == null || tagB == null) throw const _Outcome.unsafe(WebDavUnsafeReason.noVersions);
  return [tagA, tagB];
}

/// Deletes [files] without a precondition; a file already gone counts as
/// deleted. Returns the names that stayed.
Future<List<String>> _cleanUp(WebDavApi api, Map<String, Uri> files) async {
  final leftovers = <String>[];
  for (final MapEntry(key: name, value: uri) in files.entries) {
    try {
      await api.delete(uri);
    } on RemoteRequestFailed catch (e) {
      if (e.status != 404) leftovers.add(name);
    } on Exception {
      leftovers.add(name);
    }
  }
  return leftovers;
}
