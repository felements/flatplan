import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../sync/gitea/gitea_api.dart';
import '../sync/gitea/gitea_provider.dart';
import '../sync/gitea/gitea_settings.dart';
import '../sync/remote_store.dart';
import 'remote_connect.dart';

part 'gitea_connect_controller.g.dart';

typedef GiteaApiFactory =
    GiteaApi Function({required GiteaSettings settings, required String token});

/// How the connect flow builds an API client. Tests override this with a
/// factory over a `MockClient`.
@Riverpod(keepAlive: true)
GiteaApiFactory giteaApiFactory(Ref ref) =>
    ({required settings, required token}) =>
        giteaApiFor(settings: settings, token: token);

/// Drives the Gitea / Forgejo connect wizard: server and token, repository,
/// branch and folder. Owns the API client during setup so the form only
/// renders.
class GiteaConnectController extends ChangeNotifier {
  static const searchDebounce = Duration(milliseconds: 300);

  /// Oldest supported `1.N` release: 1.20 brought the multi-file commit
  /// endpoint every push uses.
  static const minimumMinor = 20;

  static const _noAddress = 'Enter the server address first.';
  static const _noToken = 'Enter an access token first.';
  static const _tokenRejected = 'The server rejected this token. Check it and try again.';
  static const _noPush = 'You can read this repository but not push to it.';
  static const _archived = 'This repository is archived, so nothing can be pushed to it.';
  static const _readOnlyToken =
      'This token can read but not write. Create a token with Repository: Read and Write.';

  /// `Forgejo <v>` or `Gitea <v>`. Forgejo 7 and later report
  /// `<v>+gitea-<compat>`, Forgejo 1.x `<gitea version>-<build number>` or
  /// `<gitea version>+<build number>` (1.20.6 reports `1.20.6+1`); a Gitea
  /// pre-release such as `1.21.0-rc1` ends in letters and digits.
  static String describeServer(String version) {
    final compat = version.indexOf('+gitea-');
    if (compat != -1) return 'Forgejo ${version.substring(0, compat)}';
    if (RegExp(r'[-+]\d+$').hasMatch(version)) return 'Forgejo $version';
    return 'Gitea $version';
  }

  /// False only for a `1.N…` version with N below [minimumMinor]; every
  /// other version string is accepted.
  static bool isSupportedVersion(String version) {
    final match = RegExp(r'^1\.(\d+)').firstMatch(version);
    if (match == null) return true;
    final minor = int.tryParse(match.group(1)!);
    return minor == null || minor >= minimumMinor;
  }

  final GiteaApiFactory apiFactory;

  String baseUrl = '';
  String? certFingerprint;
  ConnectStep step = ConnectStep.token;
  String? connectError;
  CertificateRejected? pendingCertificate;

  /// Verified token, kept only until the form saves it to secure storage.
  String? token;

  /// "Gitea 28.4.0" or "Forgejo 16.0.7", once the server has answered.
  String? serverLabel;

  List<RepoSummary> repos = const [];
  RepoSummary? repo;
  List<String> branches = const [];
  String? branch;

  /// True when [branch] does not exist yet: the repository is empty and
  /// the first sync creates it.
  bool branchIsNew = false;
  String folder = 'budget';
  FolderCheck? folderCheck;
  String? suggestedName;

  GiteaApi? _api;
  Timer? _searchTimer;
  Completer<void>? _searchCompleter;
  int _searchSeq = 0;

  /// Bumped whenever the form points at another server, so an answer from
  /// the previous one never becomes the connection.
  int _serverSeq = 0;

  /// Bumped by every repository pick, by Back and by a server change, so
  /// only the latest pick's answers reach the location step.
  int _selectSeq = 0;

  /// Bumped by every folder check, so a slow answer about a folder, branch
  /// or repository no longer chosen never replaces the current one.
  int _folderSeq = 0;
  String? _pendingToken;
  int _inFlight = 0;
  bool _disposed = false;

  /// True while any `_run`-driven action is in flight, even when several
  /// overlap (e.g. a debounced search finishing while a slower selection
  /// is still awaiting the network).
  bool get busy => _inFlight > 0;

  GiteaConnectController({required this.apiFactory, GiteaSettings? existing}) {
    if (existing != null) {
      baseUrl = existing.baseUrl;
      certFingerprint = existing.certFingerprint;
      repo = RepoSummary(
        id: existing.repoId,
        name: existing.repo,
        fullName: existing.fullName,
        defaultBranch: existing.branch,
        empty: false,
        canPush: true,
        archived: false,
      );
      branch = existing.branch;
      branches = [existing.branch];
      folder = existing.folder;
      step = ConnectStep.target;
    }
  }

  /// A blank field stays blank rather than normalising to `https://`, so
  /// [connect] can ask for an address.
  void setBaseUrl(String raw) {
    baseUrl = raw.trim().isEmpty ? '' : GiteaSettings.normalizeBaseUrl(raw);
    _serverChanged();
    _notify();
  }

  /// A pinned fingerprint, an open trust offer and the server's name all
  /// belong to one host, so pointing the form at another server drops them
  /// unconditionally -- even before anything was verified, where
  /// [_resetConnectionIfAdvanced] returns early. Otherwise a vault could be
  /// saved with the fingerprint of a host it never talked to.
  void _serverChanged() {
    _serverSeq++;
    certFingerprint = null;
    pendingCertificate = null;
    serverLabel = null;
    _resetConnectionIfAdvanced();
  }

  /// Changing which server the form points at must never leave `repo`,
  /// `branch` or `token` verified against the *previous* server: without
  /// this, `canSave` would stay true and a save could combine the new
  /// `baseUrl` with the old host's repository and token. A no-op while
  /// still at the token step with nothing verified yet, so typing the url
  /// before the first connect stays quiet.
  void _resetConnectionIfAdvanced() {
    if (step == ConnectStep.token && token == null) return;
    token = null;
    _api = null;
    // A search or a pick still in flight belongs to the dropped connection.
    _searchSeq++;
    _selectSeq++;
    serverLabel = null;
    repos = const [];
    repo = null;
    branches = const [];
    branch = null;
    branchIsNew = false;
    folderCheck = null;
    suggestedName = null;
    connectError = null;
    pendingCertificate = null;
    step = ConnectStep.token;
  }

  bool get _hasAddress => (Uri.tryParse(baseUrl)?.host ?? '').isNotEmpty;

  GiteaSettings _probeSettings() => GiteaSettings(
    baseUrl: baseUrl,
    owner: repo?.owner ?? '',
    repo: repo?.name ?? '',
    repoId: repo?.id ?? 0,
    branch: branch ?? 'main',
    folder: folder,
    certFingerprint: certFingerprint,
  );

  Future<void> connect(String candidate) => _run(() async {
    _pendingToken = candidate;
    pendingCertificate = null;
    token = null;
    serverLabel = null;
    if (!_hasAddress) {
      connectError = _noAddress;
      return;
    }
    if (candidate.trim().isEmpty) {
      connectError = _noToken;
      return;
    }
    final server = _serverSeq;
    final api = apiFactory(settings: _probeSettings(), token: candidate);
    final version = await _supportedVersion(api);
    if (version == null || server != _serverSeq) return;
    serverLabel = describeServer(version);
    final found = await api.searchRepos('');
    if (server != _serverSeq) return;
    repos = found;
    _api = api;
    token = candidate;
    step = ConnectStep.project;
  });

  /// The server's version, or null with [connectError] saying why this
  /// address cannot be used: it redirects, it has no Gitea / Forgejo API,
  /// or it is older than [minimumMinor].
  Future<String?> _supportedVersion(GiteaApi api) async {
    final String version;
    try {
      version = await api.version();
    } on RemoteRedirected catch (e) {
      // Without a Location there is no address to suggest, and an answer
      // that is not the version is no Gitea / Forgejo API.
      final location = e.location;
      connectError = location == null
          ? _noApi
          : 'The server redirects to ${_serverOf(location)}. Use that address instead.';
      return null;
    } on RemoteRequestFailed {
      connectError = _noApi;
      return null;
    } on RemoteUnexpectedAnswer {
      connectError = _noApi;
      return null;
    }
    if (!isSupportedVersion(version)) {
      connectError =
          'This server runs version $version; FlatPlan needs Gitea or Forgejo 1.$minimumMinor or newer.';
      return null;
    }
    return version;
  }

  String get _noApi => 'No Gitea or Forgejo API found at $baseUrl. Check the address.';

  /// The address to type instead: a redirect's target without the
  /// endpoint that was asked for.
  static String _serverOf(String location) {
    const endpoint = '/api/v1/version';
    return location.endsWith(endpoint) ? location.substring(0, location.length - endpoint.length) : location;
  }

  Future<void> trustCertificate() async {
    final offer = pendingCertificate;
    final candidate = _pendingToken;
    if (offer == null || candidate == null) return;
    if (offer.host != Uri.tryParse(baseUrl)?.host) {
      // The form moved to another server while the offer was in flight:
      // that fingerprint says nothing about the host now configured.
      pendingCertificate = null;
      _notify();
      return;
    }
    certFingerprint = offer.fingerprint;
    pendingCertificate = null;
    _notify();
    if (step == ConnectStep.target) {
      await verifyReplacementToken(candidate);
    } else {
      await connect(candidate);
    }
  }

  void dismissCertificate() {
    pendingCertificate = null;
    _notify();
  }

  /// Debounced by [searchDebounce]. A call superseded before its timer
  /// fires completes immediately (with no request sent) so its caller
  /// never hangs waiting on a query that was replaced. A call superseded
  /// *after* its timer fired but while its network call is still in
  /// flight is left to finish, but [_searchSeq] stops its stale answer
  /// from overwriting [repos] once a newer search has taken over.
  ///
  /// When a typed `owner/repo` finds nothing, the repository is read by
  /// that name, so one the search misses can still be picked.
  Future<void> search(String query) {
    _searchTimer?.cancel();
    final previous = _searchCompleter;
    if (previous != null && !previous.isCompleted) previous.complete();
    final completer = Completer<void>();
    _searchCompleter = completer;
    final seq = ++_searchSeq;
    _searchTimer = Timer(searchDebounce, () async {
      await _run(() async {
        final api = _api;
        if (api == null) return;
        final typed = query.trim();
        final found = await api.searchRepos(typed);
        if (seq != _searchSeq) return;
        repos = found;
        final parts = typed.split('/');
        if (repos.isEmpty && parts.length == 2 && parts.every((p) => p.isNotEmpty)) {
          try {
            final byName = await api.repo(parts[0], parts[1]);
            if (seq != _searchSeq) return;
            repos = [byName];
          } on RemoteRequestFailed catch (e) {
            if (e.status != 404) rethrow;
          }
        }
      }, stale: () => seq != _searchSeq);
      if (!completer.isCompleted) completer.complete();
    });
    return completer.future;
  }

  /// Reads the repository again for fresh permissions, proves the token
  /// may write with a probe that never commits, then lists the branches.
  /// An empty repository has none: its default branch is offered as new.
  Future<void> selectRepo(RepoSummary chosen) {
    // A later pick, Back, or another server supersedes this pick while a
    // request is out; its answers then belong to nobody, however late
    // they arrive.
    final seq = ++_selectSeq;
    bool superseded() => seq != _selectSeq;
    return _run(() async {
      final api = _api!;
      bool dropped() => superseded() || !identical(_api, api);
      final fresh = await api.repo(chosen.owner, chosen.name);
      if (dropped()) return;
      final refusal = await _checkWritable(api, fresh, fresh.defaultBranch);
      if (dropped()) return;
      if (refusal != null) {
        connectError = refusal;
        return;
      }
      final names = await api.branches(fresh.owner, fresh.name);
      if (dropped()) return;
      repo = fresh;
      suggestedName = fresh.name;
      branchIsNew = names.isEmpty;
      branches = names.isEmpty ? [fresh.defaultBranch] : names;
      branch = branches.contains(fresh.defaultBranch) ? fresh.defaultBranch : branches.first;
      step = ConnectStep.target;
      await _checkFolder(api);
    }, stale: superseded);
  }

  /// Why the token cannot push to [fresh], or null when it can. An
  /// archived repository refuses every push, which the write probe would
  /// not catch, so it is checked first; then the push permission; then the
  /// probe on [branch].
  Future<String?> _checkWritable(GiteaApi api, RepoSummary fresh, String branch) async {
    if (fresh.archived) return _archived;
    if (!fresh.canPush) return _noPush;
    final access = await api.probeWriteAccess(fresh.owner, fresh.name, branch);
    return access == WriteAccess.denied ? _readOnlyToken : null;
  }

  /// One step back. From the location step the repository stays chosen
  /// and the list reappears; from the repository step the connection is
  /// dropped so the token step ends with Connect again, which keeps every
  /// step ending in one explicit action. A no-op on the token step.
  void back() {
    switch (step) {
      case ConnectStep.target:
        step = ConnectStep.project;
        folderCheck = null;
        connectError = null;
      case ConnectStep.project:
        _resetConnectionIfAdvanced();
      case ConnectStep.server || ConnectStep.token:
        return;
    }
    // A pick still in flight must not carry the form forward again.
    _selectSeq++;
    _notify();
  }

  void selectBranch(String name) {
    branch = name;
    _notify();
    final api = _api;
    if (api != null) unawaited(_run(() => _checkFolder(api)));
  }

  /// Keeps [folder] in step with the field on every keystroke, so a save
  /// can never carry a value the user has already replaced. No request and
  /// no notification: the remote check waits for [setFolder].
  void updateFolder(String raw) {
    folder = GiteaSettings.normalizeFolder(raw);
  }

  /// Commits the field and checks the folder on the remote.
  Future<void> setFolder(String raw) => _run(() async {
    updateFolder(raw);
    final api = _api;
    if (api != null) await _checkFolder(api);
  });

  /// Ends in a folder status, never a spinner: a failure to read the
  /// folder (unreachable, a rejected token, the server's refusal) is shown
  /// there rather than in [connectError], and the next check replaces it.
  /// Only a rejected certificate goes on to [_run], which offers it.
  Future<void> _checkFolder(GiteaApi api) async {
    final seq = ++_folderSeq;
    final chosen = repo;
    final ref = branch;
    if (chosen == null || ref == null) return;
    if (chosen.empty) {
      // Gitea 28 answers 404 for any listing of an empty repository,
      // Forgejo and Gitea 1.20 an empty list; the repository read by
      // [selectRepo] tells all of them.
      folderCheck = const FolderCheck.newRepository();
      return;
    }
    folderCheck = const FolderCheck.checking();
    _notify();
    // A newer check has taken over, or Back has left the location step;
    // this answer would then describe a folder nobody is looking at.
    bool stale() => seq != _folderSeq || step != ConnectStep.target;
    try {
      final entries = await api.list(chosen.owner, chosen.name, ref, folder);
      if (stale()) return;
      folderCheck = FolderCheck.fromFileNames([
        for (final e in entries)
          if (e.isFile) e.name,
      ]);
    } on CertificateRejected {
      if (!stale()) folderCheck = null;
      rethrow;
    } catch (e) {
      if (stale()) return;
      folderCheck = e is RemoteRequestFailed && e.status == 404
          ? const FolderCheck.missing()
          : FolderCheck.error(_describe(e));
    }
  }

  /// Edit form: proves [candidate] reaches the stored repository -- the
  /// same one, by id -- and may push to it.
  Future<void> verifyReplacementToken(String candidate) => _run(() async {
    _pendingToken = candidate;
    pendingCertificate = null;
    token = null;
    if (candidate.trim().isEmpty) {
      connectError = _noToken;
      return;
    }
    final stored = repo!;
    final api = apiFactory(settings: _probeSettings(), token: candidate);
    final version = await _supportedVersion(api);
    if (version == null) return;
    serverLabel = describeServer(version);
    final fresh = await api.repo(stored.owner, stored.name);
    if (fresh.id != stored.id) {
      connectError =
          '${stored.fullName} is no longer the repository this vault was created with. Create a new vault.';
      return;
    }
    final refusal = await _checkWritable(api, fresh, branch ?? fresh.defaultBranch);
    if (refusal != null) {
      connectError = refusal;
      return;
    }
    _api = api;
    token = candidate;
  });

  /// Edit form: reaches the server with the stored token so a changed
  /// certificate is offered again. The pin changes only on
  /// [trustCertificate].
  Future<void> fetchCurrentCertificate(String storedToken) {
    _pendingToken = storedToken;
    return _run(() async {
      final api = apiFactory(settings: _probeSettings(), token: storedToken);
      final version = await _supportedVersion(api);
      if (version == null) return;
      serverLabel = describeServer(version);
      _api = api;
      token = storedToken;
    });
  }

  bool get canSave => token != null && repo != null && branch != null && step == ConnectStep.target;

  GiteaSettings toSettings() => GiteaSettings(
    baseUrl: baseUrl,
    owner: repo!.owner,
    repo: repo!.name,
    repoId: repo!.id,
    branch: branch!,
    folder: folder,
    certFingerprint: certFingerprint,
  );

  /// Runs one wizard action: clears the previous action's error, tracks
  /// [busy] (reentrant-safe via a counter, since a debounced search may
  /// finish while a slower action is still in flight), maps every failure
  /// to [connectError] or [pendingCertificate], and notifies. A failure
  /// that arrives after the form moved to another server, or once [stale]
  /// says a newer action of the same kind took over, is dropped: it is
  /// about something nobody is looking at any more, and an offer to trust
  /// the old server's certificate must never be pinned for the new one.
  /// Never touches the widget tree once disposed; an action already in
  /// flight when disposal happens is left to finish (its state mutations
  /// are harmless once nothing is listening), but no new one starts once
  /// [_disposed].
  Future<void> _run(Future<void> Function() action, {bool Function()? stale}) async {
    if (_disposed) return;
    final server = _serverSeq;
    connectError = null;
    _inFlight++;
    _notify();
    try {
      try {
        await action();
      } catch (_) {
        if (server == _serverSeq && !(stale?.call() ?? false)) rethrow;
      }
    } on CertificateRejected catch (e) {
      pendingCertificate = e;
    } catch (e) {
      // Fire-and-forget callers (a debounced search, a branch selection)
      // never await this future, so an untyped failure would otherwise
      // vanish and leave the form looking idle and fine.
      connectError = _describe(e);
    } finally {
      _inFlight--;
      // A plain call is fine in `finally` (only return/break/continue trip
      // the control_flow_in_finally lint); this guarantees every listener
      // sees `busy` fall back to false.
      _notify();
    }
  }

  /// What a failure says to the user. Real servers answer a bad token with
  /// 401 on every endpoint, `/version` included, so the token wording
  /// covers every step.
  String _describe(Object error) => switch (error) {
    RemoteAuthRejected() => _tokenRejected,
    final RemoteUnreachable e => 'Could not reach $baseUrl. ${_unreachableMessage(e)}',
    final RemoteRequestFailed e => _requestFailedMessage(e),
    final RemoteRedirected e => _redirectedMessage(e),
    final RemoteUnexpectedAnswer e => _unexpectedAnswerMessage(e),
    final RemoteNotAFolder e => _notAFolderMessage(e),
    _ => 'Unexpected error: $error',
  };

  /// [notifyListeners] guarded against firing once disposed: a debounced
  /// search's timer callback, or an action it started, can still resolve
  /// after the widget that owns this controller has torn it down.
  void _notify() {
    if (_disposed) return;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _searchTimer?.cancel();
    // The cancelled timer will never fire, so nothing else would ever
    // complete a search awaited by the caller that started it.
    final pending = _searchCompleter;
    if (pending != null && !pending.isCompleted) pending.complete();
    _searchCompleter = null;
    super.dispose();
  }
}

/// Interim, until the wizard names problems through the view (Task 6): the
/// English sentence a [RemoteUnreachable] used to carry, rebuilt from its
/// fields so the wizard's text stays as it was.
String _unreachableMessage(RemoteUnreachable e) => switch (e.reason) {
  UnreachableReason.tls => 'Secure connection to ${e.host} failed: ${e.detail}',
  UnreachableReason.timeout => '${e.host} did not answer within ${e.seconds} s.',
  UnreachableReason.network => 'Could not reach ${e.host}: ${e.detail}',
  UnreachableReason.busy => '${e.host} answered ${e.status}; will retry later.',
  UnreachableReason.rateLimited => 'GitHub asked FlatPlan to slow down; will retry later.',
};

/// Interim, until the wizard names problems through the view (Task 6): the
/// English the Gitea client's own exceptions used to carry, rebuilt from the
/// typed failures so the wizard's text stays as it was.
String _requestFailedMessage(RemoteRequestFailed e) => e.detail ?? 'HTTP ${e.status}';

String _redirectedMessage(RemoteRedirected e) => e.location == null
    ? 'The server answered HTTP ${e.status} without saying where to.'
    : 'The server redirects to ${e.location}.';

String _unexpectedAnswerMessage(RemoteUnexpectedAnswer e) => 'Unexpected answer from the server: ${e.detail}';

String _notAFolderMessage(RemoteNotAFolder e) => "'${e.path}' is a file, not a folder.";
