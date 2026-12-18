import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../sync/github/github_api.dart';
import '../sync/github/github_provider.dart';
import '../sync/github/github_settings.dart';
import '../sync/remote_store.dart';
import 'remote_connect.dart';

part 'github_connect_controller.g.dart';

typedef GitHubApiFactory = GitHubApi Function({required String token});

/// How the connect flow builds an API client. Tests override this with a
/// factory over a `MockClient`.
@Riverpod(keepAlive: true)
GitHubApiFactory gitHubApiFactory(Ref ref) =>
    ({required token}) => gitHubApiFor(token: token);

/// Drives the GitHub connect wizard: token, repository, branch and folder.
/// Owns the API client during setup so the form only renders. github.com is
/// the only host, so there is no server step: the steps are
/// [ConnectStep.token], [ConnectStep.project] and [ConnectStep.target].
class GitHubConnectController extends ChangeNotifier {
  static const searchDebounce = Duration(milliseconds: 300);

  static const _noToken = 'Enter an access token first.';
  static const _tokenRejected = 'GitHub rejected this token. Check it and try again.';
  static const _unreachable = 'Could not reach GitHub.';
  static const _classicWithoutRepo =
      'This classic token cannot reach private repositories. '
      'Create a fine-grained token with the button below.';
  static const _noPush = 'You can read this repository but not push to it.';
  static const _archived = 'This repository is archived, so nothing can be pushed to it.';
  static const _readOnlyToken =
      'This token can read but not write. '
      'Create a token with Contents: Read and write.';
  static const _publicHint = 'Public repository? Paste owner/repo.';
  static const _emptyListHint =
      'This token has no private repositories. Pick one under Repository '
      'access when creating the token, or paste owner/repo.';

  /// `owner/repo`: an owner is letters, digits and hyphens, a repository
  /// also allows `_` and `.`. `.` and `..` are no repository names, and
  /// would be resolved as path segments rather than sent as one.
  static final _ownerRepo = RegExp(r'^([A-Za-z0-9-]+)/((?!\.{1,2}$)[\w.-]+)$');

  final GitHubApiFactory apiFactory;

  ConnectStep step = ConnectStep.token;
  String? connectError;

  /// Verified, trimmed token, kept only until the form saves it to secure
  /// storage.
  String? token;

  /// When [token] expires, as a local date; null for a token that never does.
  DateTime? tokenExpiresAt;

  /// The private repositories the token was given, most recently pushed
  /// first.
  List<GitHubRepo> repos = const [];

  /// [repos] as narrowed by [filter], or the one repository a pasted
  /// `owner/repo` resolved to.
  List<GitHubRepo> visibleRepos = const [];

  /// The hint under the repository field: how to reach a public repository,
  /// or why the list is empty.
  String? listHint;
  GitHubRepo? repo;
  List<String> branches = const [];
  String? branch;

  /// True when [branch] does not exist yet: the repository is empty and the
  /// first sync creates it.
  bool branchIsNew = false;
  String folder = 'budget';
  FolderCheck? folderCheck;
  String? suggestedName;

  GitHubApi? _api;
  Timer? _lookupTimer;
  Completer<void>? _lookupCompleter;

  /// Bumped by every [filter] call and whenever the connection is dropped,
  /// so only the latest query's lookup reaches [visibleRepos].
  int _filterSeq = 0;

  /// Bumped by every [connect] and whenever the connection is dropped, so an
  /// answer to a token no longer in the field never becomes the connection.
  int _connectSeq = 0;

  /// Bumped by every repository pick and by Back, so only the latest pick's
  /// answers reach the location step.
  int _selectSeq = 0;

  /// Bumped by every folder check, so a slow answer about a folder, branch or
  /// repository no longer chosen never replaces the current one.
  int _folderSeq = 0;
  int _inFlight = 0;
  bool _disposed = false;

  /// True while any `_run`-driven action is in flight, even when several
  /// overlap (e.g. a debounced lookup finishing while a slower selection is
  /// still awaiting the network).
  bool get busy => _inFlight > 0;

  GitHubConnectController({required this.apiFactory, GitHubSettings? existing}) {
    if (existing != null) {
      repo = GitHubRepo(
        id: existing.repoId,
        name: existing.repo,
        fullName: existing.fullName,
        defaultBranch: existing.branch,
        isPrivate: true,
        archived: false,
        canPush: true,
      );
      branch = existing.branch;
      branches = [existing.branch];
      folder = existing.folder;
      step = ConnectStep.target;
    }
  }

  /// Lists the repositories [candidate] can reach. The token is trimmed
  /// first: copying it from GitHub's page often brings spaces or a line
  /// break along.
  Future<void> connect(String candidate) {
    final seq = ++_connectSeq;
    return _run(() async {
      token = null;
      tokenExpiresAt = null;
      final trimmed = candidate.trim();
      if (trimmed.isEmpty) {
        connectError = _noToken;
        return;
      }
      final api = apiFactory(token: trimmed);
      final found = await _listRepos(api);
      if (found == null || seq != _connectSeq) return;
      _cancelLookup();
      repos = found;
      visibleRepos = found;
      listHint = found.isEmpty ? _emptyListHint : _publicHint;
      _api = api;
      token = trimmed;
      tokenExpiresAt = api.tokenExpiresAt;
      step = ConnectStep.project;
    }, stale: () => seq != _connectSeq);
  }

  /// The private repositories [api]'s token can reach, or null with
  /// [connectError] saying why that token cannot be used: it is a classic
  /// token without the `repo` scope, which lists no private repository.
  /// A fine-grained token sends no scopes at all.
  Future<List<GitHubRepo>?> _listRepos(GitHubApi api) async {
    final found = await api.listRepos();
    final scopes = api.oauthScopes;
    if (scopes != null && !scopes.contains('repo')) {
      connectError = _classicWithoutRepo;
      return null;
    }
    return found;
  }

  /// Narrows [repos] to what [query] matches in a repository's name or full
  /// name, ignoring case; the answer is immediate and sends no request. A
  /// pasted GitHub address or clone address counts as the `owner/repo` it
  /// names.
  ///
  /// When nothing matches and the text is an `owner/repo`, that repository
  /// is read by name (debounced by [searchDebounce]), which is how a public
  /// one is chosen. A call superseded before its timer fires completes
  /// immediately with no request sent. A lookup superseded *after* its timer
  /// fired but while its network call is still in flight is left to finish,
  /// but [_filterSeq] stops its stale answer from replacing the newer one.
  Future<void> filter(String query) {
    _cancelLookup();
    final seq = _filterSeq;
    final reduced = _reduceQuery(query);
    final needle = reduced.toLowerCase();
    visibleRepos = [
      for (final r in repos)
        if (needle.isEmpty || r.name.toLowerCase().contains(needle) || r.fullName.toLowerCase().contains(needle)) r,
    ];
    connectError = null;
    _notify();

    final api = _api;
    final named = _ownerRepo.firstMatch(reduced);
    if (api == null || named == null || visibleRepos.isNotEmpty) {
      return Future.value();
    }
    final completer = _lookupCompleter = Completer<void>();
    _lookupTimer = Timer(searchDebounce, () async {
      await _run(() async {
        try {
          final found = await api.repo(named[1]!, named[2]!);
          if (seq != _filterSeq || !identical(_api, api)) return;
          visibleRepos = [found];
        } on RemoteRequestFailed catch (e) {
          if (e.status != 404) rethrow;
        }
      }, stale: () => seq != _filterSeq);
      if (!completer.isCompleted) completer.complete();
    });
    return completer.future;
  }

  /// What the user typed, reduced to `owner/repo` when it is a GitHub
  /// address (`https://github.com/alice/budget`), a clone address
  /// (`alice/budget.git`) or one with a trailing slash.
  static String _reduceQuery(String query) => query
      .trim()
      .replaceFirst(RegExp(r'^https?://', caseSensitive: false), '')
      .replaceFirst(RegExp(r'^github\.com/', caseSensitive: false), '')
      .replaceFirst(RegExp(r'/$'), '')
      .replaceFirst(RegExp(r'\.git$', caseSensitive: false), '');

  void _cancelLookup() {
    _filterSeq++;
    _lookupTimer?.cancel();
    // The cancelled timer will never fire, so nothing else would ever
    // complete a lookup awaited by the caller that started it.
    final pending = _lookupCompleter;
    if (pending != null && !pending.isCompleted) pending.complete();
    _lookupCompleter = null;
  }

  /// Reads the repository again for fresh flags, proves the token may write
  /// with a probe that never commits, then lists the branches. An empty
  /// repository has none: its default branch is offered as new.
  Future<void> selectRepo(GitHubRepo chosen) {
    // A later pick or Back supersedes this pick while a request is out; its
    // answers then belong to nobody, however late they arrive.
    final seq = ++_selectSeq;
    bool superseded() => seq != _selectSeq;
    return _run(() async {
      final api = _api;
      if (api == null) return;
      bool dropped() => superseded() || !identical(_api, api);
      final fresh = await api.repo(chosen.owner, chosen.name);
      if (dropped()) return;
      // An archived repository refuses every push, and the push flag
      // describes the account, not the token: the probe below is what
      // catches a token that may only read.
      if (fresh.archived) {
        connectError = _archived;
        return;
      }
      if (!fresh.canPush) {
        connectError = _noPush;
        return;
      }
      final denied = await _writeDenied(api, fresh);
      if (dropped()) return;
      if (denied) {
        connectError = _readOnlyToken;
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

  /// True when the token is known to be unable to write to [target]. An
  /// inconclusive probe (an empty repository answers 409 to it) continues:
  /// a missing write permission there shows at the first push.
  Future<bool> _writeDenied(GitHubApi api, GitHubRepo target) async =>
      await api.probeWriteAccess(target.owner, target.name) == WriteAccess.denied;

  /// One step back. From the location step the repository stays chosen and
  /// the list reappears; from the repository step the connection is dropped
  /// so the token step ends with Connect again, which keeps every step ending
  /// in one explicit action. A no-op on the token step.
  void back() {
    switch (step) {
      case ConnectStep.target:
        step = ConnectStep.project;
        folderCheck = null;
        connectError = null;
      case ConnectStep.project:
        _dropConnection();
      case ConnectStep.server || ConnectStep.token:
        return;
    }
    // A pick still in flight must not carry the form forward again.
    _selectSeq++;
    _notify();
  }

  void _dropConnection() {
    token = null;
    tokenExpiresAt = null;
    _api = null;
    // A connect, a lookup or a pick still in flight belongs to the dropped
    // connection.
    _connectSeq++;
    _selectSeq++;
    _cancelLookup();
    repos = const [];
    visibleRepos = const [];
    listHint = null;
    repo = null;
    branches = const [];
    branch = null;
    branchIsNew = false;
    folderCheck = null;
    suggestedName = null;
    connectError = null;
    step = ConnectStep.token;
  }

  void selectBranch(String name) {
    branch = name;
    _notify();
    final api = _api;
    if (api != null) unawaited(_run(() => _checkFolder(api)));
  }

  /// Keeps [folder] in step with the field on every keystroke, so a save can
  /// never carry a value the user has already replaced. No request and no
  /// notification: the remote check waits for [setFolder].
  void updateFolder(String raw) {
    folder = GitHubSettings.normalizeFolder(raw);
  }

  /// Commits the field and checks the folder on the remote.
  Future<void> setFolder(String raw) => _run(() async {
    updateFolder(raw);
    final api = _api;
    if (api != null) await _checkFolder(api);
  });

  /// Ends in a folder status, never a spinner: a failure to read the folder
  /// (unreachable, a rejected token, GitHub's refusal) is shown there rather
  /// than in [connectError], and the next check replaces it.
  Future<void> _checkFolder(GitHubApi api) async {
    final seq = ++_folderSeq;
    final chosen = repo;
    final ref = branch;
    if (chosen == null || ref == null) return;
    final path = folder;
    folderCheck = const FolderCheck.checking();
    _notify();
    // A newer check has taken over, or Back has left the location step; this
    // answer would then describe a folder nobody is looking at.
    bool stale() => seq != _folderSeq || step != ConnectStep.target;
    try {
      final result = await _readFolder(api, chosen, ref, path);
      if (!stale()) folderCheck = result;
    } catch (e) {
      if (!stale()) folderCheck = FolderCheck.error(_describe(e));
    }
  }

  /// What [path] holds on [ref], read at the commit [ref] points at now.
  Future<FolderCheck> _readFolder(GitHubApi api, GitHubRepo chosen, String ref, String path) async {
    final String? head;
    try {
      head = await api.head(chosen.owner, chosen.name, ref);
    } on RemoteRequestFailed catch (e) {
      if (e.status != 404) rethrow;
      // An empty repository answers 409, so the branch is really missing.
      return FolderCheck.error("Branch '$ref' was not found in ${chosen.fullName}.");
    }
    // No commit at all: the first sync creates the branch.
    if (head == null) return const FolderCheck.newRepository();

    final FolderTree tree;
    try {
      tree = await api.folderTree(chosen.owner, chosen.name, head, path);
    } on RemoteRequestFailed catch (e) {
      if (e.status != 404) rethrow;
      return const FolderCheck.missing();
    }
    // Entries left out of a listing would not be counted, and the engine
    // would take them for deleted.
    if (tree.truncated) {
      final listed = path.isEmpty ? chosen.fullName : path;
      return FolderCheck.error("GitHub listed '$listed' only in part, so FlatPlan will not sync it.");
    }
    return FolderCheck.fromFileNames([
      for (final e in tree.entries)
        if (e.isFile) e.name,
    ]);
  }

  /// Edit form: proves [candidate] reaches the stored repository -- the same
  /// one, by id -- and may write to it. The expiry of the new token replaces
  /// the stored one.
  Future<void> verifyReplacementToken(String candidate) => _run(() async {
    token = null;
    tokenExpiresAt = null;
    final trimmed = candidate.trim();
    if (trimmed.isEmpty) {
      connectError = _noToken;
      return;
    }
    final stored = repo!;
    final api = apiFactory(token: trimmed);
    if (await _listRepos(api) == null) return;
    // Read here, as `connect` does: a later answer without the header (the
    // write probe's 201) would make the API forget the date.
    final expiresAt = api.tokenExpiresAt;
    final GitHubRepo fresh;
    try {
      fresh = await api.repo(stored.owner, stored.name);
    } on RemoteRequestFailed catch (e) {
      if (e.status != 404) rethrow;
      // GitHub answers 404 both for a missing repository and for one the
      // token was not given, and a fine-grained token made for another
      // repository is the likely mistake here.
      connectError =
          'Repository ${stored.fullName} was not found, or the token cannot '
          'see it. It may have been renamed or deleted.';
      return;
    }
    if (fresh.id != stored.id) {
      connectError =
          '${stored.fullName} is no longer the repository this vault was '
          'created with. Create a new vault.';
      return;
    }
    if (await _writeDenied(api, fresh)) {
      connectError = _readOnlyToken;
      return;
    }
    _api = api;
    token = trimmed;
    tokenExpiresAt = expiresAt;
  });

  bool get canSave => token != null && repo != null && branch != null && step == ConnectStep.target;

  GitHubSettings toSettings() => GitHubSettings(
    owner: repo!.owner,
    repo: repo!.name,
    repoId: repo!.id,
    branch: branch!,
    folder: folder,
    tokenExpiresAt: tokenExpiresAt,
  );

  /// Runs one wizard action: clears the previous action's error, tracks
  /// [busy] (reentrant-safe via a counter, since a debounced lookup may
  /// finish while a slower action is still in flight), maps every failure to
  /// [connectError], and notifies. A failure that arrives once [stale] says a
  /// newer action of the same kind took over is dropped: it is about
  /// something nobody is looking at any more. Never touches the widget tree
  /// once disposed; an action already in flight when disposal happens is left
  /// to finish (its state mutations are harmless once nothing is listening),
  /// but no new one starts once [_disposed].
  Future<void> _run(Future<void> Function() action, {bool Function()? stale}) async {
    if (_disposed) return;
    connectError = null;
    _inFlight++;
    _notify();
    try {
      await action();
    } catch (e) {
      // Fire-and-forget callers (a debounced lookup, a branch selection)
      // never await this future, so an untyped failure would otherwise
      // vanish and leave the form looking idle and fine.
      if (!(stale?.call() ?? false)) connectError = _describe(e);
    } finally {
      _inFlight--;
      // A plain call is fine in `finally` (only return/break/continue trip
      // the control_flow_in_finally lint); this guarantees every listener
      // sees `busy` fall back to false.
      _notify();
    }
  }

  /// What a failure says to the user. A bad token answers 401 on every
  /// endpoint, so the token wording covers every step.
  String _describe(Object error) => switch (error) {
    RemoteAuthRejected() => _tokenRejected,
    RemoteUnreachable() => _unreachable,
    final RemoteRequestFailed e => _requestFailedMessage(e),
    final RemoteRedirected e => _redirectedMessage(e),
    final RemoteUnexpectedAnswer e => _unexpectedAnswerMessage(e),
    final RemoteNotAFolder e => _notAFolderMessage(e),
    _ => 'Unexpected error: $error',
  };

  /// [notifyListeners] guarded against firing once disposed: a debounced
  /// lookup's timer callback, or an action it started, can still resolve
  /// after the widget that owns this controller has torn it down.
  void _notify() {
    if (_disposed) return;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _cancelLookup();
    super.dispose();
  }
}

/// Interim, until the wizard names problems through the view (Task 6): the
/// English the GitHub client's own exceptions used to carry, rebuilt from the
/// typed failures so the wizard's text stays as it was.
String _requestFailedMessage(RemoteRequestFailed e) => e.detail ?? 'HTTP ${e.status}';

String _redirectedMessage(RemoteRedirected e) => e.location == null
    ? 'GitHub answered HTTP ${e.status} without saying where to.'
    : 'GitHub redirects to ${e.location}.';

String _unexpectedAnswerMessage(RemoteUnexpectedAnswer e) => 'Unexpected answer from GitHub: ${e.detail}';

String _notAFolderMessage(RemoteNotAFolder e) => "'${e.path}' is a file, not a folder.";
