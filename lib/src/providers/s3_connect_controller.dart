import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../sync/remote_store.dart';
import '../sync/s3/s3_api.dart';
import '../sync/s3/s3_marker.dart';
import '../sync/s3/s3_probe.dart';
import '../sync/s3/s3_provider.dart';
import '../sync/s3/s3_remote_store.dart';
import '../sync/s3/s3_settings.dart';
import 'connect_problem.dart';
import 'remote_connect.dart';

part 's3_connect_controller.g.dart';

typedef S3ApiFactory =
    S3Api Function({required S3Settings settings, required String secret});

/// How the connect flow builds an API client. Tests override this with a
/// factory over a `MockClient`.
@Riverpod(keepAlive: true)
S3ApiFactory s3ApiFactory(Ref ref) =>
    ({required settings, required secret}) =>
        s3ApiFor(settings: settings, secret: secret);

/// What the S3 form's last network action was, so a trusted certificate
/// reruns it.
enum _Action { connect, replaceKey, fetchCertificate }

/// Stops an action with a problem for the form to show.
class _Stop implements Exception {
  final ConnectProblem problem;

  const _Stop(this.problem);
}

/// Drives the S3 vault form: the connection fields, the listing, the
/// folder's marker and the write probe. There is no picker, so there are no
/// steps: one Connect proves everything, and any change to a connection
/// field drops the connection.
class S3ConnectController extends ChangeNotifier {
  final S3ApiFactory apiFactory;

  /// The vault being edited, or null on the create form.
  final S3Settings? stored;

  String endpoint = '';
  String region = '';
  S3Addressing addressing = S3Addressing.path;
  String bucket = '';
  String folder = 'budget';
  String accessKeyId = '';
  String? certFingerprint;

  ConnectProblem? connectError;
  CertificateRejected? pendingCertificate;
  FolderCheck? folderCheck;

  /// Files the vault will sync that are not period files.
  int otherFileCount = 0;

  /// The folder's last path segment, or the bucket, once connected.
  String? suggestedName;

  /// The secret key that passed the last Connect or Verify, kept only until
  /// the form saves it to secure storage.
  String? secret;

  S3ProbePassed? _findings;

  /// Set when a replacement key passed Verify on the edit form; cleared
  /// with the connection, never by "Trust again".
  bool _keyVerified = false;
  S3Api? _api;
  _Action _lastAction = _Action.connect;
  String? _pendingSecret;

  /// Whether the endpoint was typed with a scheme; without one `https://`
  /// is assumed, and a TLS failure suggests `http://`.
  bool _schemeTyped = false;

  /// Whether the user picked the addressing; until then it follows the
  /// endpoint.
  bool _addressingChosen = false;

  /// Bumped by every field change, so an answer about the old fields never
  /// becomes the connection.
  int _fieldsSeq = 0;
  int _inFlight = 0;
  bool _disposed = false;

  S3ConnectController({required this.apiFactory, S3Settings? existing})
    : stored = existing {
    if (existing != null) {
      endpoint = existing.endpoint;
      region = existing.region;
      addressing = existing.addressing;
      bucket = existing.bucket;
      folder = existing.folder;
      accessKeyId = existing.accessKeyId;
      certFingerprint = existing.certFingerprint;
      _schemeTyped = true;
      _addressingChosen = true;
    }
  }

  bool get busy => _inFlight > 0;

  bool get connected => secret != null;

  /// False once the probe found a condition the server does not check: the
  /// form then says what that leaves open.
  bool get conditionsHonoured {
    final f = _findings;
    return f == null ||
        (f.putIfMatch == S3Condition.honoured &&
            f.putIfNoneMatch == S3Condition.honoured &&
            f.deleteIfMatch == S3Condition.honoured);
  }

  /// The create form may save once connected; Create still writes or adopts
  /// the marker first ([prepareCreate]).
  bool get canSave => stored == null && connected && _findings != null;

  /// True on the edit form once a replacement key passed Verify.
  bool get keyReplaced => stored != null && _keyVerified && connected;

  void setEndpoint(String raw) {
    final host = _requestHost;
    endpoint = raw.trim().isEmpty ? '' : S3Settings.normalizeEndpoint(raw);
    _schemeTyped = raw.contains('://');
    if (!_addressingChosen) {
      addressing = S3Settings.defaultAddressingFor(endpoint);
    }
    _fieldsChanged(host);
  }

  /// On leaving the endpoint field: the region the endpoint names, when the
  /// region is still empty. Returns whether it filled it, so the form can
  /// show it.
  bool prefillRegion() {
    if (region.trim().isNotEmpty) return false;
    final named = S3Settings.regionFor(endpoint);
    if (named == null) return false;
    region = named;
    _fieldsChanged(_requestHost);
    return true;
  }

  void setRegion(String raw) {
    region = raw;
    _fieldsChanged(_requestHost);
  }

  void setAddressing(S3Addressing value) {
    final host = _requestHost;
    addressing = value;
    _addressingChosen = true;
    _fieldsChanged(host);
  }

  void setBucket(String raw) {
    final host = _requestHost;
    bucket = raw.trim();
    _fieldsChanged(host);
  }

  void setFolder(String raw) {
    folder = S3Settings.normalizeFolder(raw);
    _fieldsChanged(_requestHost);
  }

  void setAccessKeyId(String raw) {
    accessKeyId = raw.trim();
    _fieldsChanged(_requestHost);
  }

  /// The host the typed fields send requests to, or null while they name
  /// none.
  String? get _requestHost {
    final host = Uri.tryParse(endpoint)?.host ?? '';
    if (host.isEmpty) return null;
    return addressing == S3Addressing.virtualHost ? '$bucket.$host' : host;
  }

  /// A pin and an offer belong to one host, so pointing the form at another
  /// host drops them: a vault is never saved with the fingerprint of a host
  /// it did not talk to. Any change drops the connection.
  void _fieldsChanged(String? previousHost) {
    _fieldsSeq++;
    if (_requestHost != previousHost) {
      certFingerprint = null;
      pendingCertificate = null;
    }
    _dropConnection();
    _notify();
  }

  void _dropConnection() {
    secret = null;
    _keyVerified = false;
    _api = null;
    _findings = null;
    folderCheck = null;
    otherFileCount = 0;
    suggestedName = null;
    connectError = null;
  }

  S3Settings _typedSettings() => S3Settings(
    endpoint: endpoint,
    region: region.trim(),
    bucket: bucket,
    folder: folder,
    addressing: addressing,
    accessKeyId: accessKeyId,
    certFingerprint: certFingerprint,
  );

  ConnectProblem? _fieldProblem(String candidate) {
    if (endpoint.isEmpty) return const ConnectS3FieldMissing(S3Field.endpoint);
    if (!S3Settings.isValidEndpoint(endpoint)) {
      return const ConnectS3FieldInvalid(S3Field.endpoint);
    }
    if (region.trim().isEmpty) {
      return const ConnectS3FieldMissing(S3Field.region);
    }
    if (!S3Settings.isValidRegion(region.trim())) {
      return const ConnectS3FieldInvalid(S3Field.region);
    }
    if (bucket.isEmpty) return const ConnectS3FieldMissing(S3Field.bucket);
    if (!S3Settings.isValidBucket(bucket)) {
      return const ConnectS3FieldInvalid(S3Field.bucket);
    }
    if (!S3Settings.isValidFolder(folder)) {
      return const ConnectS3FieldInvalid(S3Field.folder);
    }
    if (accessKeyId.isEmpty) {
      return const ConnectS3FieldMissing(S3Field.accessKeyId);
    }
    if (!S3Settings.isValidAccessKeyId(accessKeyId)) {
      return const ConnectS3FieldInvalid(S3Field.accessKeyId);
    }
    if (candidate.isEmpty) {
      return const ConnectS3FieldMissing(S3Field.secretAccessKey);
    }
    if (addressing == S3Addressing.virtualHost) {
      final problem = S3Settings.virtualHostProblem(endpoint, bucket);
      if (problem != null) return ConnectS3VirtualHostUnsuitable(problem);
    }
    return null;
  }

  /// Create form: lists the folder, reads its marker and probes the key.
  /// Does nothing while another check runs (Enter in the secret field
  /// starts one too).
  Future<void> connect(String candidate) async {
    if (busy) return;
    _lastAction = _Action.connect;
    // Before the run: a prefilled region is a field change, which would
    // make the run drop its own result as stale.
    prefillRegion();
    return _verify(candidate);
  }

  /// Edit form: proves [candidate], with [accessKeyId], reaches the stored
  /// folder (the same vault, by its marker) and may write and delete there.
  Future<void> verifyReplacementKey(String candidate) async {
    if (busy) return;
    _lastAction = _Action.replaceKey;
    return _verify(candidate);
  }

  Future<void> _verify(String candidate) => _run(() async {
    _pendingSecret = candidate;
    pendingCertificate = null;
    _dropConnection();
    final invalid = _fieldProblem(candidate);
    if (invalid != null) throw _Stop(invalid);

    final seq = _fieldsSeq;
    final settings = _typedSettings();
    final api = apiFactory(settings: settings, secret: candidate);
    final listing = await api.listFolder(settings.prefix);
    if (seq != _fieldsSeq) return;
    final files = s3SyncedFiles(listing, settings);
    final marker = await _readMarker(api, settings, listing);
    if (seq != _fieldsSeq) return;
    final expected = stored?.markerId;
    if (stored != null && (marker == null || marker.id != expected)) {
      throw const _Stop(ConnectS3OtherVault());
    }

    final outcome = await S3WriteProbe(api).run();
    if (seq != _fieldsSeq) return;
    switch (outcome) {
      case S3ProbeReadOnly(:final detail):
        throw _Stop(ConnectS3KeyReadOnly(detail));
      case S3ProbeCannotDelete(:final detail):
        throw _Stop(ConnectS3KeyCannotDelete(detail));
      case S3ProbePassed():
        _findings = outcome;
    }

    _api = api;
    secret = candidate;
    _keyVerified = _lastAction == _Action.replaceKey;
    final empty = listing.objects.isEmpty && listing.commonPrefixes.isEmpty;
    folderCheck = empty
        ? const FolderCheck.missing()
        : FolderCheck.fromFileNames(files.keys);
    otherFileCount = files.keys.where((n) => !_isPeriodFile(n)).length;
    suggestedName = folder.isEmpty ? bucket : folder.split('/').last;
  });

  static bool _isPeriodFile(String name) =>
      name.endsWith('.yaml') && !name.contains('.conflict-');

  /// The folder's marker, or null when it has none. A `.flatplan-vault`
  /// that is not one FlatPlan wrote stops the connection.
  Future<({String id, String etag})?> _readMarker(
    S3Api api,
    S3Settings settings,
    S3Listing listing,
  ) async {
    final listed = listing.objects
        .where((o) => o.key == settings.markerKey)
        .firstOrNull;
    if (listed == null) return null;
    final S3File file;
    try {
      file = await api.getObject(
        settings.markerKey,
        maxBytes: s3MaxMarkerBytes,
      );
    } on S3NoSuchKey {
      return null;
    } on S3ObjectTooLarge {
      // Nothing of it was kept to quote.
      throw const _Stop(ConnectS3MarkerUnreadable('…'));
    }
    final text = utf8.decode(file.bytes, allowMalformed: true);
    final id = markerIdIn(text);
    if (id == null) throw _Stop(ConnectS3MarkerUnreadable(_snippet(text)));
    return (id: id, etag: listed.etag);
  }

  /// The start of [text] on one line, for a problem to quote.
  static String _snippet(String text) {
    final line = text.replaceAll(RegExp(r'[\x00-\x1f\x7f]+'), ' ').trim();
    return line.length <= 40 ? line : '${line.substring(0, 40)}…';
  }

  /// Create: adopts the folder's marker, or writes a new one, and returns
  /// the settings to save; null with [connectError] set when that failed.
  /// The stored ETag is the one the folder's listing shows, which is what
  /// every later listing compares with.
  ///
  /// The folder is listed again first, not taken from Connect, which may be
  /// minutes old: another device may have created the vault since, and on
  /// a server that ignores `If-None-Match` a marker written on the strength
  /// of the old listing would replace that device's, stopping its sync for
  /// good. A marker found is adopted, never written over.
  Future<S3Settings?> prepareCreate() async {
    S3Settings? prepared;
    await _run(() async {
      final api = _api;
      final findings = _findings;
      if (api == null || findings == null) return;
      final seq = _fieldsSeq;
      final base = _typedSettings().copyWith(
        putIfMatch: findings.putIfMatch,
        putIfNoneMatch: findings.putIfNoneMatch,
        deleteIfMatch: findings.deleteIfMatch,
      );
      var marker = await _readMarker(
        api,
        base,
        await api.listFolder(base.prefix),
      );
      if (marker == null) {
        final content = markerContent(newMarkerId());
        try {
          await api.putObject(
            base.markerKey,
            content,
            ifNoneMatch: findings.putIfNoneMatch == S3Condition.refused
                ? null
                : '*',
          );
        } on S3PreconditionFailed {
          // Another device made the marker a moment ago: adopt it below.
        } on S3ConditionsNotImplemented {
          // Refused after all, unlike in the probe: the listing a moment
          // ago is the check.
          await api.putObject(base.markerKey, content);
        }
        final listing = await api.listFolder(base.prefix);
        // Read after the listing: a marker written in between shows as a
        // changed ETag at the first sync, which reads it again.
        marker = await _readMarker(api, base, listing);
        if (marker == null) {
          throw S3FolderChanged(
            bucket: base.bucket,
            folder: base.folder,
            change: S3FolderChange.markerMissing,
          );
        }
      }
      if (seq != _fieldsSeq) return;
      prepared = base.copyWith(markerId: marker.id, markerEtag: marker.etag);
    });
    return prepared;
  }

  /// Edit form: what to save. A replaced key brings its ID and its
  /// findings; a trusted certificate its fingerprint.
  S3Settings editedSettings() {
    final base = stored!.copyWith(
      certFingerprint: certFingerprint,
      clearCertFingerprint: certFingerprint == null,
    );
    final findings = _findings;
    if (!keyReplaced || findings == null) return base;
    return base.copyWith(
      accessKeyId: accessKeyId,
      putIfMatch: findings.putIfMatch,
      putIfNoneMatch: findings.putIfNoneMatch,
      deleteIfMatch: findings.deleteIfMatch,
    );
  }

  /// Edit form: lists the folder with the stored key so a changed
  /// certificate is offered again. The pin changes only on
  /// [trustCertificate].
  Future<void> fetchCurrentCertificate(String storedSecret) {
    _lastAction = _Action.fetchCertificate;
    _pendingSecret = storedSecret;
    return _run(() async {
      pendingCertificate = null;
      final settings = _typedSettings().copyWith(
        accessKeyId: stored?.accessKeyId,
      );
      final api = apiFactory(settings: settings, secret: storedSecret);
      await api.listFolder(settings.prefix);
    });
  }

  Future<void> trustCertificate() async {
    final offer = pendingCertificate;
    final candidate = _pendingSecret;
    if (offer == null || candidate == null) return;
    if (offer.host != _requestHost) {
      // The form moved to another host while the offer was out: that
      // fingerprint says nothing about the host now configured.
      pendingCertificate = null;
      _notify();
      return;
    }
    certFingerprint = offer.fingerprint;
    pendingCertificate = null;
    _notify();
    switch (_lastAction) {
      case _Action.connect:
        await connect(candidate);
      case _Action.replaceKey:
        await verifyReplacementKey(candidate);
      case _Action.fetchCertificate:
        await fetchCurrentCertificate(candidate);
    }
  }

  void dismissCertificate() {
    pendingCertificate = null;
    _notify();
  }

  ConnectProblem _problemOf(Object error) => switch (error) {
    _Stop(:final problem) => problem,
    S3KeyRejected(:final reason, :final accessKeyId) => ConnectS3KeyRejected(
      reason,
      accessKeyId,
    ),
    RemoteUnreachable(reason: UnreachableReason.tls, :final host, :final detail)
        when !_schemeTyped =>
      ConnectS3TlsTryHttp(host, detail ?? ''),
    // The create form can still take another region; the edit form cannot.
    S3WrongRegion(:final bucket, :final region) when stored == null =>
      ConnectS3WrongRegion(bucket, region),
    _ => connectProblemOf(error, RemoteProvider.s3),
  };

  /// Runs one action: clears the previous error, tracks [busy], turns a
  /// rejected certificate into an offer and every other failure into
  /// [connectError], and notifies. A failure that arrives after a field
  /// changed is about fields nobody is looking at any more and is dropped.
  Future<void> _run(Future<void> Function() action) async {
    if (_disposed) return;
    final seq = _fieldsSeq;
    connectError = null;
    _inFlight++;
    _notify();
    try {
      await action();
    } on CertificateRejected catch (e) {
      if (seq == _fieldsSeq) pendingCertificate = e;
    } catch (e) {
      if (seq == _fieldsSeq) connectError = _problemOf(e);
    } finally {
      _inFlight--;
      _notify();
    }
  }

  void _notify() {
    if (_disposed) return;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
