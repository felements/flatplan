import 'dart:convert';
import 'dart:math';

import 'package:flatplan/src/sync/git_host/git_blob.dart';
import 'package:flatplan/src/sync/github/github_api.dart';
import 'package:flatplan/src/sync/github/github_provider.dart';
import 'package:flatplan/src/sync/github/github_remote_store.dart';
import 'package:flatplan/src/sync/github/github_settings.dart';
import 'package:http/http.dart' as http;

import 'github.dart';

/// Acts on github.com for the integration tests: makes and deletes the
/// `it-…` branches of the probe repository each test runs on, and changes
/// them behind the store's back the way the web UI or another client would.
/// With the admin token, it also makes, renames and deletes `it-…`
/// repositories of the token's user.
///
/// It never writes to the probe repository's `main`: every write there goes
/// to an `it-…` branch, and anything else is refused before a request goes
/// out. It changes no repository but the ones [createRepo] made (a name that
/// merely starts with `it-` is not enough). Nothing it throws carries a
/// token.
class GitHubAdmin {
  static const _prefix = 'it-';
  static const _timeout = Duration(seconds: 30);
  static final _random = Random();

  final GitHubIntegration it;
  final http.Client _client;

  /// The probe repository, read by [createEmptyBranch]: [store] needs its id.
  GitHubRepo? _probe;

  /// Whose repositories [createRepo] makes: the admin token's user.
  String? _repoOwner;

  /// The names of the repositories [createRepo] made, a renamed one under its
  /// new name: the only ones this admin changes.
  final Set<String> _createdRepos = {};

  /// [client] is for the harness's own test; the integration tests use the
  /// default, a real connection to github.com.
  GitHubAdmin(this.it, {http.Client? client}) : _client = client ?? http.Client();

  /// A new branch `it-<random>` of the probe repository, on a parentless
  /// commit of git's empty tree: it starts with no files and shares no history
  /// with `main`.
  Future<String> createEmptyBranch() async {
    _probe ??= GitHubRepo.fromJson(await _send('GET', _probePath) as Map<String, dynamic>);
    final commit = await _send(
      'POST',
      '$_probePath/git/commits',
      body: {'message': 'FlatPlan integration test branch', 'tree': gitEmptyTreeSha, 'parents': <String>[]},
    );
    final branch = _uniqueName();
    await _send(
      'POST',
      '$_probePath/git/refs',
      body: {'ref': 'refs/heads/$branch', 'sha': (commit as Map<String, dynamic>)['sha']},
    );
    return branch;
  }

  /// Deletes an `it-…` branch of the probe repository.
  Future<void> deleteBranch(String branch) async {
    _checkTestBranch(branch);
    await _send('DELETE', '$_probePath/git/refs/heads/${_encodePath(branch)}');
  }

  /// Creates or replaces [path] on [branch] in one commit, through the
  /// contents API. [branch] is an `it-…` branch of the probe repository, or
  /// any branch of the `it-…` [repo], one [createRepo] made, written with the
  /// admin token. On an empty [repo] this creates the branch.
  Future<void> putFile(String branch, String path, String content, {GitHubRepo? repo}) async {
    if (repo == null) {
      _checkTestBranch(branch);
    } else {
      _checkTestRepo(repo.name);
    }
    final file = '${_repoPath(repo)}/contents/${_encodePath(path)}';
    final token = _tokenFor(repo);
    final existing = await _send('GET', file, query: {'ref': branch}, token: token, nullFor: const {404});
    await _send(
      'PUT',
      file,
      token: token,
      body: {
        'message': 'Change $path outside FlatPlan',
        'content': base64.encode(utf8.encode(content)),
        'branch': branch,
        if (existing is Map<String, dynamic>) 'sha': existing['sha'],
      },
    );
  }

  /// The commit [branch] of the probe repository, or of [repo], points at;
  /// null when the branch is missing or the repository has no commit yet.
  Future<String?> headCommit(String branch, {GitHubRepo? repo}) async {
    final json = await _send(
      'GET',
      '${_repoPath(repo)}/git/ref/heads/${_encodePath(branch)}',
      token: _tokenFor(repo),
      nullFor: const {404, 409},
    );
    if (json == null) return null;
    return ((json as Map<String, dynamic>)['object'] as Map<String, dynamic>)['sha'] as String;
  }

  /// The tree and the parents of [commit] of the probe repository, or of
  /// [repo], to check what a push committed.
  Future<({String tree, List<String> parents})> commitInfo(String commit, {GitHubRepo? repo}) async {
    final json =
        await _send('GET', '${_repoPath(repo)}/git/commits/${Uri.encodeComponent(commit)}', token: _tokenFor(repo))
            as Map<String, dynamic>;
    return (
      tree: (json['tree'] as Map<String, dynamic>)['sha'] as String,
      parents: [for (final p in json['parents'] as List) (p as Map<String, dynamic>)['sha'] as String],
    );
  }

  /// The messages of the commits reachable from [branch] of [repo], oldest
  /// first (at most 100, which no test comes near).
  Future<List<String>> commitMessages(String branch, {required GitHubRepo repo}) async {
    final json =
        await _send(
              'GET',
              '${_repoPath(repo)}/commits',
              query: {'sha': branch, 'per_page': '100'},
              token: _tokenFor(repo),
            )
            as List;
    return [
      for (final c in json.reversed)
        ((c as Map<String, dynamic>)['commit'] as Map<String, dynamic>)['message'] as String,
    ];
  }

  /// The store a vault on [folder] of [branch] in the probe repository syncs
  /// through, with [token] ([GitHubIntegration.token] by default). Needs
  /// [createEmptyBranch] first, for the repository id, and refuses `main`.
  /// Shares this admin's connection, so [close] closes it too.
  GitHubRemoteStore store({required String branch, String folder = 'budget', String? token}) {
    final probe = _probe;
    if (probe == null) throw StateError('Call createEmptyBranch first: the store needs the repository id.');
    if (branch == 'main' || branch == probe.defaultBranch) {
      throw ArgumentError.value(branch, 'branch', 'the integration tests never write to the probe repository\'s main');
    }
    return GitHubRemoteStore(
      api: gitHubApiFor(token: token ?? it.token, client: _client),
      settings: GitHubSettings(owner: it.owner, repo: it.repo, repoId: probe.id, branch: branch, folder: folder),
    );
  }

  /// A new private, empty repository `it-<random>` of the admin token's user.
  Future<GitHubRepo> createRepo() async {
    final json = await _send(
      'POST',
      '/user/repos',
      token: _adminToken,
      body: {'name': _uniqueName(), 'private': true, 'auto_init': false},
    );
    final repo = GitHubRepo.fromJson(json as Map<String, dynamic>);
    _repoOwner = repo.owner;
    _createdRepos.add(repo.name);
    return repo;
  }

  /// Deletes the `it-…` repository [name] that [createRepo] made.
  Future<void> deleteRepo(String name) async {
    _checkTestRepo(name);
    await _send(
      'DELETE',
      '/repos/${Uri.encodeComponent(_createdOwner)}/${Uri.encodeComponent(name)}',
      token: _adminToken,
    );
  }

  /// Renames the `it-…` repository [name] that [createRepo] made to the
  /// `it-…` name [newName].
  Future<void> renameRepo(String name, String newName) async {
    _checkTestRepo(name);
    _checkTestName(newName);
    await _send(
      'PATCH',
      '/repos/${Uri.encodeComponent(_createdOwner)}/${Uri.encodeComponent(name)}',
      token: _adminToken,
      body: {'name': newName},
    );
    _createdRepos
      ..remove(name)
      ..add(newName);
  }

  /// The store a vault on [folder] of [branch] in [repo], one [createRepo]
  /// made, syncs through, with the admin token: a fine-grained token limited
  /// to the probe repository cannot see new repositories. Shares this admin's
  /// connection, so [close] closes it too.
  GitHubRemoteStore storeOn(GitHubRepo repo, {String folder = 'budget', String branch = 'main'}) {
    _checkTestRepo(repo.name);
    return GitHubRemoteStore(
      api: gitHubApiFor(token: _adminToken, client: _client),
      settings: GitHubSettings(owner: repo.owner, repo: repo.name, repoId: repo.id, branch: branch, folder: folder),
    );
  }

  void close() => _client.close();

  String get _adminToken =>
      it.adminToken ??
      (throw StateError('Needs FLATPLAN_GITHUB_ADMIN_TOKEN, a classic token with repo and delete_repo.'));

  String get _createdOwner =>
      _repoOwner ?? (throw StateError('Only a repository createRepo made is renamed or deleted.'));

  /// The probe repository's token, or the admin token for [repo].
  String _tokenFor(GitHubRepo? repo) => repo == null ? it.token : _adminToken;

  String get _probePath => '/repos/${Uri.encodeComponent(it.owner)}/${Uri.encodeComponent(it.repo)}';

  /// `/repos/<owner>/<name>` of [repo], or of the probe repository when null.
  String _repoPath(GitHubRepo? repo) =>
      repo == null ? _probePath : '/repos/${Uri.encodeComponent(repo.owner)}/${Uri.encodeComponent(repo.name)}';

  static void _checkTestBranch(String branch) {
    if (!branch.startsWith(_prefix)) {
      throw ArgumentError.value(branch, 'branch', 'only $_prefix… branches of the probe repository are written');
    }
  }

  static void _checkTestName(String name) {
    if (!name.startsWith(_prefix)) {
      throw ArgumentError.value(name, 'name', 'only $_prefix… repositories are changed');
    }
  }

  /// Refuses a repository [createRepo] did not make, whatever its name: the
  /// admin token may delete any repository of its user.
  void _checkTestRepo(String name) {
    _checkTestName(name);
    if (!_createdRepos.contains(name)) {
      throw ArgumentError.value(name, 'name', 'only repositories createRepo made are changed');
    }
  }

  static String _encodePath(String path) => path.split('/').map(Uri.encodeComponent).join('/');

  static String _uniqueName() =>
      '$_prefix${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}-${_random.nextInt(1 << 32).toRadixString(36)}';

  /// The decoded JSON answer, with [token] ([GitHubIntegration.token] by
  /// default); null for an empty body or a status in [nullFor]. Any other
  /// non-2xx answer throws, naming the request and GitHub's answer, never
  /// the token.
  Future<Object?> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, Object?>? body,
    String? token,
    Set<int> nullFor = const {},
  }) async {
    var uri = Uri.parse('${GitHubApi.apiRoot}$path');
    if (query != null) uri = uri.replace(queryParameters: query);
    final request = http.Request(method, uri)
      ..followRedirects = false
      ..headers['Authorization'] = 'Bearer ${token ?? it.token}'
      ..headers['Accept'] = 'application/vnd.github+json'
      ..headers['X-GitHub-Api-Version'] = '2022-11-28'
      ..headers['User-Agent'] = 'FlatPlan integration tests';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    final response = await Future(() async => http.Response.fromStream(await _client.send(request))).timeout(_timeout);
    if (nullFor.contains(response.statusCode)) return null;
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError('GitHub: $method $path answered ${response.statusCode}: ${response.body}');
    }
    return response.body.isEmpty ? null : jsonDecode(response.body);
  }
}
