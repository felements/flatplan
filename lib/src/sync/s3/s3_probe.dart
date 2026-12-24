import '../sync_problem.dart';
import 's3_api.dart';
import 's3_marker.dart';
import 's3_settings.dart';

/// What the write probe found.
sealed class S3ProbeOutcome {
  const S3ProbeOutcome();
}

/// The key may write and delete; how the server treats each condition.
final class S3ProbePassed extends S3ProbeOutcome {
  final S3Condition putIfNoneMatch;
  final S3Condition putIfMatch;
  final S3Condition deleteIfMatch;

  const S3ProbePassed({
    required this.putIfNoneMatch,
    required this.putIfMatch,
    required this.deleteIfMatch,
  });
}

/// The key may not write to the folder. Nothing was left behind.
final class S3ProbeReadOnly extends S3ProbeOutcome {
  final String? detail;

  const S3ProbeReadOnly(this.detail);
}

/// The key may write but not delete. The probe object stays; its name
/// starts with a dot, so no device ever syncs it.
final class S3ProbeCannotDelete extends S3ProbeOutcome {
  final String? detail;

  const S3ProbeCannotDelete(this.detail);
}

/// Settles, on one empty object of its own, whether a key may write and
/// delete in a folder and how the server treats `If-None-Match` and
/// `If-Match` (the design's section 6, steps P1 to P5).
///
/// A condition counts as honoured only when the server both refuses it
/// with a wrong value and accepts it with the right one: a server that
/// answers 412 to every `If-Match` would otherwise make every later update
/// fail.
class S3WriteProbe {
  /// An ETag no object has: 32 zeros, the shape of an MD5 ETag.
  static const bogusEtag = '00000000000000000000000000000000';

  final S3Api _api;
  final String key;

  /// [api] is read as the probe reads it (400 and 405 to a conditional
  /// request mean the condition is refused); [objectName] is for tests,
  /// which need a known key.
  S3WriteProbe(S3Api api, {String? objectName})
    : _api = api.forProbe(),
      key = api.settings.keyOf(objectName ?? '.flatplan-probe-${randomHex(8)}');

  Future<S3ProbeOutcome> run() async {
    var written = false;
    var gone = false;
    String? etag;
    try {
      // P1: may the key write at all?
      var putIfNoneMatch = S3Condition.ignored;
      try {
        etag = await _api.putObject(key, '', ifNoneMatch: '*');
      } on S3ConditionsNotImplemented {
        putIfNoneMatch = S3Condition.refused;
        try {
          etag = await _api.putObject(key, '');
        } on S3AccessDenied catch (e) {
          return S3ProbeReadOnly(e.detail);
        }
      } on S3AccessDenied catch (e) {
        return S3ProbeReadOnly(e.detail);
      } on S3PreconditionFailed {
        // A fresh random name that "already exists".
        throw const S3UnexpectedAnswer(fault: S3AnswerFault.probeObjectExists);
      }
      written = true;

      // P2: does If-None-Match: * stop a write over an existing object?
      if (putIfNoneMatch != S3Condition.refused) {
        putIfNoneMatch = await _finding(() async {
          etag = await _api.putObject(key, '', ifNoneMatch: '*') ?? etag;
        });
      }

      // P3: does a wrong If-Match stop a write, and does the right one,
      // the ETag a listing shows as the store sends it, let it through?
      var putIfMatch = await _finding(() async {
        etag = await _api.putObject(key, '', ifMatch: bogusEtag) ?? etag;
      });
      if (putIfMatch == S3Condition.honoured) {
        final current = await _listedEtag() ?? etag;
        putIfMatch = current == null
            ? S3Condition.refused
            : await _accepted(() async {
                etag = await _api.putObject(key, '', ifMatch: current) ?? etag;
              });
      }

      // P4: does a wrong If-Match stop a delete?
      var deleteIfMatch = await _finding(() async {
        await _api.deleteObject(key, ifMatch: bogusEtag);
        gone = true;
      });

      // P5: may the key delete, and does the right If-Match let a delete
      // through?
      if (!gone) {
        try {
          if (deleteIfMatch == S3Condition.honoured) {
            final current = await _listedEtag() ?? etag;
            deleteIfMatch = current == null
                ? S3Condition.refused
                : await _accepted(() async {
                    await _api.deleteObject(key, ifMatch: current);
                    gone = true;
                  });
          }
          if (!gone) {
            await _api.deleteObject(key);
            gone = true;
          }
        } on S3AccessDenied catch (e) {
          return S3ProbeCannotDelete(e.detail);
        } on S3NoSuchKey {
          gone = true;
        }
      }
      return S3ProbePassed(
        putIfNoneMatch: putIfNoneMatch,
        putIfMatch: putIfMatch,
        deleteIfMatch: deleteIfMatch,
      );
    } catch (_) {
      if (written && !gone) {
        try {
          await _api.deleteObject(key);
        } catch (_) {
          // It stays; its dot keeps it out of every sync.
        }
      }
      rethrow;
    }
  }

  /// The probe object's ETag as the folder's listing shows it, which is the
  /// value the store sends in `If-Match`; null when the listing lacks it.
  Future<String?> _listedEtag() async {
    final listing = await _api.listFolder(_api.settings.prefix);
    for (final object in listing.objects) {
      if (object.key == key) return object.etag;
    }
    return null;
  }

  /// A condition with the right value: let through means honoured, a 412
  /// or a refusal means the server cannot be sent it (refused). A missing
  /// permission is not this step's question and is rethrown.
  static Future<S3Condition> _accepted(Future<void> Function() request) async {
    try {
      await request();
      return S3Condition.honoured;
    } on S3PreconditionFailed {
      return S3Condition.refused;
    } on S3ConditionsNotImplemented {
      return S3Condition.refused;
    }
  }

  /// One condition with a wrong value: a 412 means the server checked it, a
  /// success that it ignored it, a refusal (501, 400, 405 or 403) that it
  /// refused it.
  static Future<S3Condition> _finding(Future<void> Function() request) async {
    try {
      await request();
      return S3Condition.ignored;
    } on S3PreconditionFailed {
      return S3Condition.honoured;
    } on S3ConditionsNotImplemented {
      return S3Condition.refused;
    } on S3AccessDenied {
      return S3Condition.refused;
    }
  }
}
