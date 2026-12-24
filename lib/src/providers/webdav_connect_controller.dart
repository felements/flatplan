import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../sync/remote_store.dart';
import '../sync/webdav/webdav_api.dart';
import '../sync/webdav/webdav_probe.dart';
import '../sync/webdav/webdav_provider.dart';
import '../sync/webdav/webdav_remote_store.dart';
import '../sync/webdav/webdav_settings.dart';
import 'connect_problem.dart';
import 'remote_connect.dart';

part 'webdav_connect_controller.g.dart';

typedef WebDavApiFactory = WebDavApi Function({required WebDavSettings settings, required String password});

/// How the connect flow builds an API client. Tests override this with a
/// factory over a `MockClient`.
@Riverpod(keepAlive: true)
WebDavApiFactory webDavApiFactory(Ref ref) =>
    ({required settings, required password}) => webDavApiFor(settings: settings, password: password);

enum WebDavFolderKind {
  /// Nothing at the address yet; the wizard offers to create the folder.
  missing,

  /// A folder without any file FlatPlan syncs.
  empty,

  /// A folder holding files FlatPlan syncs.
  files,
}

/// What the wizard found in the folder. The shared `FolderCheck` says a
/// missing folder "will be created on first sync", the opposite of this
/// provider's rule, so WebDAV has its own.
@immutable
class WebDavFolderState {
  final WebDavFolderKind kind;

  /// Period files: `.yaml` files that are no conflict copy.
  final int periodCount;

  /// Other synced files: `current_stats.md` and conflict copies.
  final int otherCount;

  /// The first and last period file names (without `.yaml`), sorted.
  final String? first;
  final String? last;

  const WebDavFolderState.missing()
    : kind = WebDavFolderKind.missing,
      periodCount = 0,
      otherCount = 0,
      first = null,
      last = null;

  const WebDavFolderState._(this.kind, this.periodCount, this.otherCount, this.first, this.last);

  /// The state for a folder holding [names], each one a name the store
  /// syncs.
  factory WebDavFolderState.fromNames(Iterable<String> names) {
    final all = names.toList();
    final periods = all
        .where((n) => n.endsWith('.yaml') && !n.contains('.conflict-'))
        .map((n) => n.substring(0, n.length - '.yaml'.length))
        .toList()
      ..sort();
    final others = all.length - periods.length;
    if (all.isEmpty) return const WebDavFolderState._(WebDavFolderKind.empty, 0, 0, null, null);
    return WebDavFolderState._(
      WebDavFolderKind.files,
      periods.length,
      others,
      periods.firstOrNull,
      periods.lastOrNull,
    );
  }

  /// "first … last" for found period files, the one name when there is a
  /// single file, null otherwise.
  String? get detail {
    final a = first;
    final b = last;
    if (a == null || b == null) return null;
    return a == b ? a : '$a … $b';
  }
}

enum _Reached { folder, missing }

/// Ends an action with [problem] as the form's error, unless the action
/// went stale.
class _Stop implements Exception {
  final ConnectProblem problem;

  const _Stop(this.problem);
}

/// The text of a vault's marker file, for whoever finds it on the server.
const _markerText =
    'This folder is a FlatPlan vault. FlatPlan looks for this file before every sync,\n'
    'so an empty or unmounted folder is never taken for an empty vault. Do not delete it.\n';

/// Drives the WebDAV connect wizard (design, section 4 "Controller"): sign
/// in, prove the server's preconditions, find or make the vault's marker,
/// and check the folder with the store's own rules. In the edit form it
/// checks a replacement password, a changed certificate and the marker.
class WebDavConnectController extends ChangeNotifier {
  final WebDavApiFactory apiFactory;

  /// Hex digits for probe file and marker names; random unless a test
  /// fixes them.
  final String Function(int digits) randomHex;

  /// Passed to the probe and the store: how long a weak tag is given.
  final Duration settleDelay;

  /// The folder, normalised; empty while the field holds no valid address.
  String url = '';

  /// The user name the vault will be saved with: the one last verified.
  String username = '';

  /// The verified password, kept only until the form stores it.
  String? password;

  /// The vault's marker: the stored one in the edit form, the one adopted
  /// or made by [connect] in the wizard.
  String? marker;

  /// A marker made by [useFolder], saved in place of [marker].
  String? newMarker;

  /// Edit form: whether the folder holds [marker], once checked.
  bool? markerFound;

  String? certFingerprint;
  ConnectStep step = ConnectStep.token;
  WebDavFolderState? folder;
  ConnectProblem? connectError;
  CertificateRejected? pendingCertificate;
  String? suggestedName;

  /// The probe files FlatPlan could not delete, for a warning.
  List<String> probeLeftovers = const [];

  final bool _editing;
  String? _pendingUser;
  String? _pendingPassword;
  Future<void> Function()? _retry;

  /// Bumped by every action, by an address change and by Back, so an
  /// answer for anything else never moves the form.
  int _attempt = 0;
  int _inFlight = 0;
  bool _disposed = false;

  bool get busy => _inFlight > 0;

  WebDavConnectController({
    required this.apiFactory,
    WebDavSettings? existing,
    String Function(int digits)? randomHex,
    this.settleDelay = const Duration(milliseconds: 1200),
  }) : randomHex = randomHex ?? _secureHex,
       _editing = existing != null {
    if (existing != null) {
      url = existing.url;
      username = existing.username;
      marker = existing.marker;
      certFingerprint = existing.certFingerprint;
      step = ConnectStep.target;
    }
  }

  static String _secureHex(int digits) {
    final random = Random.secure();
    return [for (var i = 0; i < digits; i++) random.nextInt(16).toRadixString(16)].join();
  }

  /// What [error] is to the user of this wizard. A 401 means the user name
  /// or the app password on every step; the shared `connectProblemOf`
  /// would say "token".
  static ConnectProblem webDavConnectProblemOf(Object error) => switch (error) {
    RemoteAuthRejected() => const ConnectWebDavCredentialsRejected(),
    final SyncProblem problem => ConnectRemoteFailed(problem),
    _ => ConnectUnexpected('$error'),
  };

  /// The wizard's address field changed. The address is fixed once the
  /// vault exists, so the edit form never calls this.
  void setUrl(String raw) {
    if (_editing) return;
    final address = _normalized(raw) ?? '';
    if (address == url) return;
    url = address;
    _addressChanged();
    _notify();
  }

  /// A pinned fingerprint, an open trust offer and a verified sign-in all
  /// belong to one address.
  void _addressChanged() {
    _attempt++;
    certFingerprint = null;
    pendingCertificate = null;
    connectError = null;
    _dropConnection();
  }

  void _dropConnection() {
    password = null;
    marker = null;
    folder = null;
    probeLeftovers = const [];
    suggestedName = null;
    step = ConnectStep.token;
  }

  static String? _normalized(String raw) {
    if (raw.trim().isEmpty) return null;
    try {
      return WebDavSettings.normalizeUrl(raw);
    } on FormatException {
      return null;
    }
  }

  /// The settings an action works with, taken when it starts: every
  /// request of the action goes to this address with this pin, whatever the
  /// form says by the time an answer comes back.
  WebDavSettings _settingsFor(String user) =>
      WebDavSettings(url: url, username: user, marker: marker ?? '', certFingerprint: certFingerprint);

  /// Signs in, probes the server, finds or makes the marker and checks the
  /// folder; a missing folder stops at the vault step with an offer to
  /// create it. New vaults only: an edited vault keeps its address and its
  /// marker, and checks its credentials with [verifyReplacementCredentials].
  Future<void> connect(String rawUrl, String user, String password) {
    if (_editing) return Future.value();
    final address = _normalized(rawUrl);
    if (address != null && address != url) {
      url = address;
      _addressChanged();
    }
    final attempt = ++_attempt;
    bool stale() => attempt != _attempt;
    return _run(() async {
      _retry = () => connect(rawUrl, user, password);
      pendingCertificate = null;
      _dropConnection();
      final name = user.trim();
      if (rawUrl.trim().isEmpty) throw const _Stop(ConnectWebDavFieldMissing(WebDavField.address));
      if (address == null) throw const _Stop(ConnectWebDavAddressInvalid());
      if (name.isEmpty) throw const _Stop(ConnectWebDavFieldMissing(WebDavField.user));
      if (password.isEmpty) throw const _Stop(ConnectWebDavFieldMissing(WebDavField.password));
      _pendingUser = name;
      _pendingPassword = password;
      final at = _settingsFor(name);
      final api = apiFactory(settings: at, password: password);
      final reached = await _stat(api, at);
      if (stale()) return;
      if (reached == _Reached.missing) {
        folder = const WebDavFolderState.missing();
        suggestedName = at.suggestedName;
        step = ConnectStep.target;
        return;
      }
      await _prepare(api, at, password, stale);
    }, stale: stale);
  }

  /// Creates the missing folder, one level, then goes on as [connect].
  Future<void> createFolder() {
    final user = _pendingUser;
    final password = _pendingPassword;
    if (_editing || folder?.kind != WebDavFolderKind.missing || user == null || password == null) {
      return Future.value();
    }
    final attempt = ++_attempt;
    bool stale() => attempt != _attempt;
    return _run(() async {
      _retry = createFolder;
      final at = _settingsFor(user);
      final api = apiFactory(settings: at, password: password);
      try {
        await api.mkcol(at.folderUri);
      } on RemoteAuthRejected {
        // The sign-in has just been accepted: Apache refuses a read-only
        // account with 401.
        throw const _Stop(ConnectWebDavReadOnly());
      } on RemoteRequestFailed catch (e) {
        if (stale()) return;
        switch (e.status) {
          case 405:
            // Someone made it meanwhile: check it as connect would.
            final reached = await _stat(api, at);
            if (stale()) return;
            if (reached == _Reached.missing) throw _Stop(ConnectRemoteFailed(e));
          case 409:
            final parent = WebDavSettings.parentUrl(at.url);
            throw _Stop(ConnectWebDavParentMissing(WebDavSettings.locationLineOf(parent ?? at.url)));
          case 403:
            throw const _Stop(ConnectWebDavReadOnly());
          default:
            rethrow;
        }
      }
      if (stale()) return;
      folder = null;
      await _prepare(api, at, password, stale);
    }, stale: stale);
  }

  /// Reconnects at the address a redirect named, when it is on the same
  /// host and not a step down from https to http, so one click never sends
  /// the password elsewhere. The address was normalised when it was judged,
  /// so the one judged is the one used. New vaults only, as [connect].
  Future<void> useRedirectedAddress() {
    final problem = connectError;
    final user = _pendingUser;
    final password = _pendingPassword;
    if (_editing ||
        problem is! ConnectWebDavRedirects ||
        !problem.sameHost ||
        user == null ||
        password == null) {
      return Future.value();
    }
    return connect(problem.location, user, password);
  }

  Future<void> trustCertificate() async {
    final offer = pendingCertificate;
    final retry = _retry;
    if (offer == null || retry == null) return;
    if (offer.host != Uri.tryParse(url)?.host) {
      pendingCertificate = null;
      _notify();
      return;
    }
    certFingerprint = offer.fingerprint;
    pendingCertificate = null;
    _notify();
    await retry();
  }

  void dismissCertificate() {
    pendingCertificate = null;
    _notify();
  }

  /// From the vault step back to sign-in; the connection is dropped. A
  /// no-op in the edit form and at sign-in.
  void back() {
    if (_editing || step != ConnectStep.target) return;
    _attempt++;
    connectError = null;
    _dropConnection();
    _notify();
  }

  /// Edit form: proves the replacement [user] and [password] reach this
  /// vault's folder (it must hold the stored marker before anything is
  /// written) and that the server still passes the probe.
  Future<void> verifyReplacementCredentials(String user, String password) {
    final attempt = ++_attempt;
    bool stale() => attempt != _attempt;
    return _run(() async {
      _retry = () => verifyReplacementCredentials(user, password);
      pendingCertificate = null;
      this.password = null;
      markerFound = null;
      newMarker = null;
      probeLeftovers = const [];
      final name = user.trim();
      if (name.isEmpty) throw const _Stop(ConnectWebDavFieldMissing(WebDavField.user));
      if (password.isEmpty) throw const _Stop(ConnectWebDavFieldMissing(WebDavField.password));
      final at = _settingsFor(name);
      final api = apiFactory(settings: at, password: password);
      await _reachExisting(api, at);
      if (stale()) return;
      final listing = await api.list(at.folderUri);
      if (stale()) return;
      _pendingUser = name;
      _pendingPassword = password;
      final found = _holdsMarker(listing, at.marker);
      markerFound = found;
      if (!found) {
        folder = WebDavFolderState.fromNames(_syncedNames(listing));
        throw const _Stop(ConnectWebDavMarkerMissing());
      }
      if (!await _probe(api, at, stale)) return;
      final state = await _folderState(api, at);
      if (stale()) return;
      folder = state;
      username = name;
      this.password = password;
    }, stale: stale);
  }

  /// Edit form: reaches the folder with the stored password so a changed
  /// certificate is offered again. The pin changes only on
  /// [trustCertificate].
  Future<void> fetchCurrentCertificate(String storedPassword) {
    final attempt = ++_attempt;
    bool stale() => attempt != _attempt;
    return _run(() async {
      _retry = () => fetchCurrentCertificate(storedPassword);
      pendingCertificate = null;
      password = null;
      final at = _settingsFor(username);
      await _stat(apiFactory(settings: at, password: storedPassword), at);
      if (stale()) return;
      _pendingUser = at.username;
      _pendingPassword = storedPassword;
      password = storedPassword;
    }, stale: stale);
  }

  /// Edit form: whether the folder holds this vault's marker, and what it
  /// holds. Writes nothing.
  Future<void> checkFolder(String storedPassword) {
    final attempt = ++_attempt;
    bool stale() => attempt != _attempt;
    return _run(() async {
      _retry = () => checkFolder(storedPassword);
      markerFound = null;
      newMarker = null;
      folder = null;
      final at = _settingsFor(username);
      final api = apiFactory(settings: at, password: storedPassword);
      await _reachExisting(api, at);
      if (stale()) return;
      final listing = await api.list(at.folderUri);
      if (stale()) return;
      _pendingUser = at.username;
      _pendingPassword = storedPassword;
      password = storedPassword;
      final found = _holdsMarker(listing, at.marker);
      markerFound = found;
      if (!found) {
        folder = WebDavFolderState.fromNames(_syncedNames(listing));
        return;
      }
      final state = await _folderState(api, at);
      if (stale()) return;
      folder = state;
    }, stale: stale);
  }

  /// Edit form, offered while the folder lacks the marker: probes the
  /// server, then adopts or makes a marker as the wizard does. Saving then
  /// resets the vault's sync before it stores [newMarker].
  Future<void> useFolder() {
    final user = _pendingUser;
    final password = _pendingPassword;
    if (!_editing || markerFound != false || user == null || password == null) return Future.value();
    final attempt = ++_attempt;
    bool stale() => attempt != _attempt;
    return _run(() async {
      _retry = useFolder;
      probeLeftovers = const [];
      final at = _settingsFor(user);
      final api = apiFactory(settings: at, password: password);
      if (!await _probe(api, at, stale)) return;
      final chosen = await _settleMarker(api, at, stale);
      if (chosen == null) return;
      final state = await _folderState(api, at.copyWith(marker: chosen));
      if (stale()) return;
      newMarker = chosen;
      markerFound = true;
      folder = state;
      username = user;
      this.password = password;
    }, stale: stale);
  }

  bool get canSave =>
      password != null &&
      (newMarker ?? marker) != null &&
      step == ConnectStep.target &&
      folder?.kind != WebDavFolderKind.missing;

  WebDavSettings toSettings() => WebDavSettings(
    url: url,
    username: username,
    marker: newMarker ?? marker!,
    certFingerprint: certFingerprint,
  );

  /// Whether the folder at [at] is there; throws a [_Stop] saying why the
  /// address cannot be used.
  Future<_Reached> _stat(WebDavApi api, WebDavSettings at) async {
    try {
      final entry = await api.stat(at.folderUri);
      if (!entry.isCollection) throw _Stop(ConnectRemoteFailed(RemoteNotAFolder(path: at.locationLine)));
      return _Reached.folder;
    } on RemoteRedirected catch (e) {
      final location = e.location;
      if (location == null) throw _Stop(ConnectWebDavNotWebDav(at.url));
      final address = _normalized(location);
      throw _Stop(
        ConnectWebDavRedirects(
          address ?? location,
          sameHost: address != null && _isSafeRedirect(from: at.url, to: address),
        ),
      );
    } on RemoteRequestFailed catch (e) {
      return switch (e.status) {
        404 => _Reached.missing,
        400 || 405 || 501 => throw _Stop(ConnectWebDavNotWebDav(at.url)),
        _ => throw e,
      };
    } on RemoteUnexpectedAnswer {
      throw _Stop(ConnectWebDavNotWebDav(at.url));
    }
  }

  /// [_stat] for the edit form, where a missing folder is an error.
  Future<void> _reachExisting(WebDavApi api, WebDavSettings at) async {
    if (await _stat(api, at) == _Reached.missing) {
      throw _Stop(ConnectRemoteFailed(WebDavFolderMissing(folder: at.locationLine)));
    }
  }

  /// The same host, and the same scheme and port or a step up from http to
  /// https. Both addresses are normalised.
  static bool _isSafeRedirect({required String from, required String to}) {
    final here = Uri.parse(from);
    final target = Uri.parse(to);
    if (target.host != here.host) return false;
    if (target.scheme == here.scheme) return target.port == here.port;
    return here.scheme == 'http' && target.scheme == 'https';
  }

  /// The probe; false when the server fails it or the action went stale.
  Future<bool> _probe(WebDavApi api, WebDavSettings at, bool Function() stale) async {
    final result = await probeWebDavWrites(api, at.folderUri, id: randomHex(8), settleDelay: settleDelay);
    if (stale()) return false;
    probeLeftovers = List.unmodifiable(result.leftovers);
    return switch (result) {
      WebDavProbePassed() => true,
      WebDavProbeReadOnly() => throw const _Stop(ConnectWebDavReadOnly()),
      WebDavProbeUnsafe(:final reason) => throw _Stop(ConnectWebDavUnsafe(reason)),
    };
  }

  /// The first marker in the folder by name, or a new one made with
  /// `If-None-Match: *`; null once the action went stale. Two devices
  /// connecting at once may both make one: each lists again and keeps the
  /// first by name, deleting its own if that is not it.
  Future<String?> _settleMarker(WebDavApi api, WebDavSettings at, bool Function() stale) async {
    final found = _markersIn(await api.list(at.folderUri));
    if (stale()) return null;
    if (found.isNotEmpty) return found.first;
    final mine = WebDavSettings.markerFor(randomHex(16));
    final mineUri = at.fileUri(mine);
    await api.put(mineUri, utf8.encode(_markerText), ifNoneMatch: true);
    if (stale()) return null;
    final after = _markersIn(await api.list(at.folderUri));
    if (stale()) return null;
    if (!after.contains(mine)) {
      await _deleteQuietly(api, mineUri);
      throw const _Stop(ConnectWebDavUnsafe(WebDavUnsafeReason.hidesDotFiles));
    }
    if (after.first != mine) await _deleteQuietly(api, mineUri);
    return after.first;
  }

  static Future<void> _deleteQuietly(WebDavApi api, Uri file) async {
    try {
      await api.delete(file);
    } on Exception {
      // A marker left behind harms nothing: the first by name is used.
    }
  }

  /// What the folder holds, by the store's own rules, so the wizard cannot
  /// save a vault whose first listing fails. A file that is not UTF-8 is
  /// found only when it is read, at the first sync.
  Future<WebDavFolderState> _folderState(WebDavApi api, WebDavSettings at) async {
    final store = WebDavRemoteStore(api: api, settings: at, settleDelay: settleDelay);
    return WebDavFolderState.fromNames((await store.listTree()).keys);
  }

  /// Steps 3 to 6 of the wizard: probe, marker, folder, vault step.
  Future<void> _prepare(WebDavApi api, WebDavSettings at, String password, bool Function() stale) async {
    if (!await _probe(api, at, stale)) return;
    final chosen = await _settleMarker(api, at, stale);
    if (chosen == null) return;
    final state = await _folderState(api, at.copyWith(marker: chosen));
    if (stale()) return;
    marker = chosen;
    folder = state;
    username = at.username;
    this.password = password;
    suggestedName = at.suggestedName;
    step = ConnectStep.target;
  }

  static bool _holdsMarker(DavListing listing, String marker) =>
      listing.children.any((c) => !c.isCollection && c.name == marker);

  static List<String> _markersIn(DavListing listing) => [
    for (final c in listing.children)
      if (!c.isCollection && WebDavSettings.isMarkerName(c.name)) c.name,
  ]..sort();

  static Iterable<String> _syncedNames(DavListing listing) => [
    for (final c in listing.children)
      if (!c.isCollection && WebDavRemoteStore.isSyncedName(c.name)) c.name,
  ];

  /// Runs one action: clears the previous error, tracks [busy], maps every
  /// failure (a [_Stop] the action threw included) to [connectError] or
  /// [pendingCertificate], and notifies. A failure that arrives once
  /// [stale] says another action, an address change or Back took over is
  /// dropped, so an offer to trust one server's certificate is never pinned
  /// for another, and no error shows for an address nobody looks at.
  Future<void> _run(Future<void> Function() action, {required bool Function() stale}) async {
    if (_disposed) return;
    connectError = null;
    _inFlight++;
    _notify();
    try {
      try {
        await action();
      } catch (_) {
        if (!stale()) rethrow;
      }
    } on _Stop catch (stop) {
      connectError = stop.problem;
    } on CertificateRejected catch (e) {
      pendingCertificate = e;
    } catch (e) {
      connectError = webDavConnectProblemOf(e);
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
