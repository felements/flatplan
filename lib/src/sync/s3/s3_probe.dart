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
        // A random name that already exists: not this folder's own object.
        throw const RemoteUnexpectedAnswer(
          provider: RemoteProvider.s3,
          detail: 'the write test object already exists',
        );
      }
      written = true;

      // P2: does If-None-Match: * stop a write over an existing object?
      if (putIfNoneMatch != S3Condition.refused) {
        putIfNoneMatch = await _finding(() async {
          etag = await _api.putObject(key, '', ifNoneMatch: '*') ?? etag;
        });
      }

      // P3: does a wrong If-Match stop a write?
      final putIfMatch = await _finding(() async {
        etag = await _api.putObject(key, '', ifMatch: bogusEtag) ?? etag;
      });

      // P4: does a wrong If-Match stop a delete?
      final deleteIfMatch = await _finding(() async {
        await _api.deleteObject(key, ifMatch: bogusEtag);
        gone = true;
      });

      // P5: may the key delete?
      if (!gone) {
        try {
          await _deleteProbe(
            deleteIfMatch == S3Condition.honoured ? etag : null,
          );
          gone = true;
        } on S3AccessDenied catch (e) {
          return S3ProbeCannotDelete(e.detail);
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

  Future<void> _deleteProbe(String? ifMatch) async {
    try {
      await _api.deleteObject(key, ifMatch: ifMatch);
    } on S3PreconditionFailed {
      // The ETag the server gave does not match the one it checks: delete
      // without the condition, which the probe's own object allows.
      await _api.deleteObject(key);
    } on S3NoSuchKey {
      // Already gone.
    }
  }

  /// One condition's finding: a 412 means the server checked it, a success
  /// that it ignored it, a refusal (501, 400, 405 or 403) that it refused
  /// it.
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
