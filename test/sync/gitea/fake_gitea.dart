import 'dart:async';
import 'dart:convert';

import 'package:flatplan/src/sync/git_host/git_blob.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Which server [FakeGitea] imitates where Gitea and Forgejo differ.
enum GiteaFlavor { gitea, forgejo }

/// A scripted Gitea or Forgejo: the part of the REST API FlatPlan uses, in
/// memory, answering the way the live servers were seen to answer (see the
/// appendix of the Gitea / Forgejo provider design). The flavors imitate the
/// newest pinned releases, Gitea 28.4.0 and Forgejo 16.0.7; the 1.20
/// releases differ in places the appendix lists, and
/// `test/integration/` runs against all four.
class FakeGitea {
  static const baseUrl = 'https://git.test';
  static const _swagger = '$baseUrl/api/swagger';

  FakeGitea({this.flavor = GiteaFlavor.gitea})
    : version = flavor == GiteaFlavor.gitea ? '28.4.0' : '16.0.7+gitea-1.22.0';

  final GiteaFlavor flavor;

  /// What `GET /version` answers.
  String version;

  String validToken = 'gitea-secret';
  String owner = 'alice';
  String repo = 'budget';
  int repoId = 42;
  String defaultBranch = 'main';

  /// Whether the repository is private, i.e. found by a search with
  /// `is_private=true`.
  bool isPrivate = true;

  /// False when a repository search misses the repository (it is past the
  /// first page of results, say) while `GET /repos/{owner}/{repo}` still
  /// finds it.
  bool searchable = true;

  /// Repository files by full path, e.g. `budget/2026-09-september.yaml`.
  /// One tree serves every branch.
  final Map<String, String> files = {};
  final List<String> branches = ['main'];

  /// The server's `[api] MAX_RESPONSE_ITEMS`: the most entries one page
  /// holds, whatever `limit` asks for. Gitea and Forgejo default to 50.
  int maxResponseItems = 50;

  /// An empty repository has no branches, whatever [branches] holds. The
  /// first commit creates its branch and clears this.
  bool empty = false;

  /// `permissions.push` and `archived` of the repository. A commit without
  /// push permission gets 403, one to an archived repository 423.
  bool canPush = true;
  bool archived = false;

  /// False for a token with only `read:repository`: a commit or write probe
  /// gets 403 before its body is validated.
  bool writeScope = true;

  /// When set (`owner/name`), the repository lives there, and every request
  /// to the old path answers 301 with `Location` set to the new path, as a
  /// server-relative path the way Gitea sends it.
  String? renamedTo;

  /// When set, the old path holds a different repository with this id,
  /// which answers like an empty one: no branches, an empty listing (404 on
  /// Gitea, `[]` on Forgejo), and commits accepted on any branch. Its
  /// commits are recorded in [recreatedCommits], never applied to [files].
  /// Without [renamedTo] the original repository is gone.
  int? recreatedId;

  /// The message of every commit the [recreatedId] repository accepted, so a
  /// test can prove the vault never pushed into it.
  final List<String> recreatedCommits = [];

  /// Path prefix -> `Location`, answered with 301 before anything else
  /// (an `http://` address that redirects to `https://`).
  final Map<String, String> redirects = {};

  /// Extra search results, built with [repoEntry].
  final List<Map<String, dynamic>> otherRepos = [];

  /// Key -> status. A key matches as a prefix of the request path (e.g.
  /// `/api/v1/version`) or of its [calls] entry (e.g.
  /// `POST /api/v1/repos/alice/budget/contents`).
  final Map<String, int> failWith = {};

  /// When set, every request throws it (offline, handshake failure).
  Object? throwOnRequest;

  /// When set, every repository search waits for it before answering.
  Completer<void>? pauseSearch;

  /// When set, every contents request that is not a file read (a listing,
  /// or a path that does not exist) waits for it before answering.
  Completer<void>? pauseList;

  /// Runs once a commit request has been accepted (scope, body, permission)
  /// and before its branch and files are checked and applied, so a test can
  /// change [files] or [branches] the way a concurrent push would.
  FutureOr<void> Function()? beforeCommit;

  /// Every request, as `METHOD path?query`.
  final List<String> calls = [];

  /// The decoded body of every commit request that got past the token's
  /// scope check, refused ones included.
  final List<Map<String, dynamic>> commitBodies = [];

  /// The message of every commit made, in order, empty commits included.
  final List<String> commitMessages = [];

  /// Commits made with `files: []`, which the real servers accept.
  int emptyCommits = 0;

  late final http.Client client = MockClient(_handle);

  /// A repository as the API describes it, for [otherRepos].
  static Map<String, dynamic> repoEntry({
    required int id,
    required String fullName,
    bool private = true,
    bool canPush = true,
    bool archived = false,
    bool empty = false,
    String defaultBranch = 'main',
  }) {
    final slash = fullName.indexOf('/');
    return {
      'id': id,
      'owner': {'login': fullName.substring(0, slash)},
      'name': fullName.substring(slash + 1),
      'full_name': fullName,
      'private': private,
      'empty': empty,
      'archived': archived,
      'default_branch': defaultBranch,
      'permissions': {'admin': false, 'push': canPush, 'pull': true},
    };
  }

  String get _oldName => '$owner/$repo';

  String get _fullName => renamedTo ?? _oldName;

  /// Whether the original repository still exists somewhere.
  bool get _originalExists => recreatedId == null || renamedTo != null;

  Map<String, dynamic> get _repoJson => repoEntry(
    id: repoId,
    fullName: _fullName,
    private: isPrivate,
    canPush: canPush,
    archived: archived,
    empty: empty,
    defaultBranch: defaultBranch,
  );

  Map<String, dynamic> get _recreatedJson => repoEntry(
    id: recreatedId!,
    fullName: _oldName,
    private: isPrivate,
    empty: true,
    defaultBranch: defaultBranch,
  );

  Future<http.Response> _handle(http.Request request) async {
    final error = throwOnRequest;
    if (error != null) throw error;
    final url = request.url;
    final path = url.path;
    final call = '${request.method} $path${url.hasQuery ? '?${url.query}' : ''}';
    calls.add(call);

    for (final entry in redirects.entries) {
      if (path.startsWith(entry.key)) {
        return http.Response('', 301, headers: {'location': entry.value});
      }
    }
    if (request.headers['authorization'] != 'token $validToken') {
      return _json(401, {'message': 'invalid username, password or token', 'url': _swagger});
    }
    for (final entry in failWith.entries) {
      if (path.startsWith(entry.key) || call.startsWith(entry.key)) {
        return _json(entry.value, {'message': 'forced ${entry.value}', 'url': _swagger});
      }
    }

    const api = '/api/v1';
    if (!path.startsWith('$api/')) return _unknownRoute();
    final rest = path.substring(api.length);
    final get = request.method == 'GET';

    if (rest == '/version' && get) return _json(200, {'version': version});
    if (rest == '/repos/search' && get) {
      await pauseSearch?.future;
      return _search(url);
    }
    final byId = RegExp(r'^/repositories/(\d+)$').firstMatch(rest);
    if (byId != null && get) return _repoById(int.parse(byId.group(1)!));
    if (rest.startsWith('/repos/')) {
      final segments = rest.substring('/repos/'.length).split('/');
      if (segments.length >= 2) return _repoRequest(request, segments);
    }
    return _unknownRoute();
  }

  /// [segments] are still percent-encoded: owner, name, then the endpoint.
  Future<http.Response> _repoRequest(http.Request request, List<String> segments) async {
    final name = '${Uri.decodeComponent(segments[0])}/${Uri.decodeComponent(segments[1])}';
    final tail = segments.skip(2).toList();
    final endpoint = tail.map(Uri.decodeComponent).toList();
    if (name == _oldName && recreatedId != null) return _repoEndpoint(request, endpoint, recreated: true);
    if (name == _fullName) return _repoEndpoint(request, endpoint);
    if (name == _oldName) {
      final url = request.url;
      final location = StringBuffer('/api/v1/repos/$renamedTo');
      if (tail.isNotEmpty) location.write('/${tail.join('/')}');
      if (url.hasQuery) location.write('?${url.query}');
      return http.Response('', 301, headers: {'location': location.toString()});
    }
    final slash = name.indexOf('/');
    return _notFound(
      'GetRepo',
      'repository does not exist [owner_name: ${name.substring(0, slash)}, name: ${name.substring(slash + 1)}]',
    );
  }

  /// The vault's repository, or with [recreated] the empty one now at its
  /// old path. [tail] is decoded.
  Future<http.Response> _repoEndpoint(http.Request request, List<String> tail, {bool recreated = false}) async {
    final get = request.method == 'GET';
    final isEmpty = recreated || empty;
    if (tail.isEmpty && get) return _json(200, recreated ? _recreatedJson : _repoJson);
    if (tail.length == 1 && tail.single == 'branches' && get) return _branches(request.url, empty: isEmpty);
    if (tail.length > 1 && tail.first == 'branches' && get) {
      final branch = tail.skip(1).join('/');
      if (!isEmpty && branches.contains(branch)) return _json(200, {'name': branch});
      return _branchNotFound(branch);
    }
    if (tail.isNotEmpty && tail.first == 'contents') {
      if (get) return _contents(request.url, tail.skip(1).join('/'), empty: isEmpty);
      if (tail.length == 1 && request.method == 'POST') return _commit(request, recreated: recreated);
    }
    return _unknownRoute();
  }

  http.Response _search(Uri url) {
    final query = (url.queryParameters['q'] ?? '').toLowerCase();
    final privateOnly = url.queryParameters['is_private'] == 'true';
    final candidates = [
      if (_originalExists && searchable) _repoJson,
      if (recreatedId != null) _recreatedJson,
      ...otherRepos,
    ];
    return _json(200, {
      'ok': true,
      'data': [
        for (final r in candidates)
          if ((!privateOnly || r['private'] == true) && _matches(r['full_name'] as String, query)) r,
      ],
    });
  }

  /// The keyword matches the repository name, or `owner/name` piecewise.
  static bool _matches(String fullName, String query) {
    if (query.isEmpty) return true;
    final full = fullName.toLowerCase();
    final slash = full.indexOf('/');
    final owner = full.substring(0, slash);
    final name = full.substring(slash + 1);
    if (name.contains(query)) return true;
    final parts = query.split('/');
    return parts.length == 2 && owner.contains(parts[0]) && name.contains(parts[1]);
  }

  http.Response _repoById(int id) {
    if (id == recreatedId) return _json(200, _recreatedJson);
    if (id == repoId && _originalExists) return _json(200, _repoJson);
    return _notFound('GetRepositoryByID', 'repository does not exist [id: $id]');
  }

  http.Response _branches(Uri url, {required bool empty}) {
    if (empty) {
      return flavor == GiteaFlavor.gitea ? _json(200, null) : _json(200, <Object>[]);
    }
    final page = int.tryParse(url.queryParameters['page'] ?? '') ?? 1;
    // Gitea's default page size is 30 and its largest [maxResponseItems].
    final limit = (int.tryParse(url.queryParameters['limit'] ?? '') ?? 30).clamp(1, maxResponseItems).toInt();
    return _json(200, [
      for (final b in branches.skip((page - 1) * limit).take(limit))
        {'name': b, 'commit': {'id': gitBlobSha('branch $b')}, 'protected': false},
    ]);
  }

  Future<http.Response> _contents(Uri url, String target, {required bool empty}) async {
    if (empty || !files.containsKey(target)) await pauseList?.future;
    final ref = url.queryParameters['ref'] ?? defaultBranch;
    if (empty) {
      return flavor == GiteaFlavor.forgejo
          ? _json(200, <Object>[])
          : _notFound('GetContentsOrList', 'object does not exist [id: $ref, rel_path: ]');
    }
    if (!branches.contains(ref)) {
      return _notFound('GetContentsOrList', 'object does not exist [id: $ref, rel_path: ]');
    }
    final content = files[target];
    if (content != null) {
      return _json(200, {
        ..._entry(target, 'file', gitBlobSha(content)),
        'encoding': 'base64',
        'content': base64.encode(utf8.encode(content)),
      });
    }
    final prefix = target.isEmpty ? '' : '$target/';
    final entries = <Map<String, dynamic>>[];
    final seenDirs = <String>{};
    for (final path in files.keys.toList()..sort()) {
      if (!path.startsWith(prefix)) continue;
      final rest = path.substring(prefix.length);
      final slash = rest.indexOf('/');
      if (slash == -1) {
        entries.add(_entry(path, 'file', gitBlobSha(files[path]!)));
      } else if (seenDirs.add(rest.substring(0, slash))) {
        final dir = '$prefix${rest.substring(0, slash)}';
        entries.add(_entry(dir, 'dir', gitBlobSha('tree $dir')));
      }
    }
    if (target.isNotEmpty && entries.isEmpty) {
      return _notFound('GetContentsOrList', 'object does not exist [id: , rel_path: $target]');
    }
    return _json(200, entries);
  }

  static Map<String, dynamic> _entry(String path, String type, String sha) => {
    'name': path.split('/').last,
    'path': path,
    'sha': sha,
    'type': type,
  };

  /// With [recreated], the commit goes to the empty repository at the old
  /// path: it is checked against no files and recorded, not applied.
  Future<http.Response> _commit(http.Request request, {bool recreated = false}) async {
    if (!writeScope) {
      return _json(403, {
        'message': 'token does not have at least one of required scope(s), required=[write:repository]',
        'url': _swagger,
      });
    }
    final body = jsonDecode(request.body) as Map<String, dynamic>;
    commitBodies.add(body);
    final ops = body['files'] as List?;
    if (ops == null) return _json(422, {'message': '[Files]: Required', 'url': _swagger});
    final branch = body['branch'] as String? ?? defaultBranch;
    if (!recreated) {
      if (!canPush) {
        return _json(403, {'message': 'user should have a permission to write to the target branch', 'url': _swagger});
      }
      if (archived) return _json(423, {'message': 'repo is archived', 'url': _swagger});
    }

    await beforeCommit?.call();

    if (!recreated && !empty && !branches.contains(branch)) {
      // Both put the details straight in `message` here.
      return _json(404, {
        'message': flavor == GiteaFlavor.gitea
            ? 'branch does not exist [repo_id: $repoId name: $branch]'
            : 'branch does not exist [name: $branch]',
        'url': _swagger,
      });
    }

    // Every file is checked before any is applied: one bad file refuses the
    // whole commit, as on the live servers.
    final tree = recreated ? const <String, String>{} : files;
    final changes = <String, String?>{};
    for (final op in ops.cast<Map<String, dynamic>>()) {
      final path = op['path'] as String;
      final sha = op['sha'] as String?;
      final current = tree[path];
      switch (op['operation']) {
        case 'create':
          if (current != null) return _unprocessable('repository file already exists [path: $path]');
          changes[path] = utf8.decode(base64.decode(op['content'] as String));
        case 'update':
          if (current == null) return _fileMissing(path);
          final refused = _shaRefusal(path, sha, current, required: flavor == GiteaFlavor.forgejo);
          if (refused != null) return refused;
          changes[path] = utf8.decode(base64.decode(op['content'] as String));
        case 'delete':
          if (current == null) return _fileMissing(path);
          final refused = _shaRefusal(path, sha, current, required: true);
          if (refused != null) return refused;
          changes[path] = null;
        default:
          return _unprocessable('[Operation]: In');
      }
    }

    final message = body['message'] as String? ?? 'Update files';
    if (recreated) {
      recreatedCommits.add(message);
      return _json(201, {
        'commit': {'sha': gitBlobSha('recreated commit ${recreatedCommits.length}'), 'message': message},
      });
    }
    changes.forEach((path, content) => content == null ? files.remove(path) : files[path] = content);
    if (ops.isEmpty) emptyCommits++;
    commitMessages.add(message);
    if (empty) {
      empty = false;
      branches
        ..clear()
        ..add(branch);
    }
    return _json(201, {
      'commit': {'sha': gitBlobSha('commit ${commitMessages.length}'), 'message': message},
    });
  }

  /// Null when [sha] is acceptable for a file whose content is [current].
  http.Response? _shaRefusal(String path, String? sha, String current, {required bool required}) {
    if (sha == null) {
      return required ? _unprocessable('a SHA or commit ID must be provided when updating a file') : null;
    }
    final expected = gitBlobSha(current);
    if (sha == expected) return null;
    final message = 'sha does not match [given: $sha, expected: $expected]';
    return _json(flavor == GiteaFlavor.gitea ? 422 : 409, {'message': message, 'url': _swagger});
  }

  /// Gitea answers 404 for a change to a file that does not exist, Forgejo
  /// 500 with an empty message.
  http.Response _fileMissing(String path) => flavor == GiteaFlavor.gitea
      ? _notFound('ChangeFiles', 'object does not exist [id: , rel_path: $path]')
      : _json(500, {'message': '', 'url': _swagger});

  /// Gitea says only `not found`; Forgejo names the branch in `errors`.
  http.Response _branchNotFound(String branch) => _json(
    404,
    flavor == GiteaFlavor.gitea
        ? {'message': 'not found', 'url': _swagger}
        : {'message': "The target couldn't be found.", 'url': _swagger, 'errors': ['branch does not exist [name: $branch]']},
  );

  static http.Response _unprocessable(String message) =>
      _json(422, {'message': message, 'url': _swagger});

  /// Gitea puts the details in `message`; Forgejo puts a generic word there
  /// and the details in `errors`.
  http.Response _notFound(String operation, String detail) => _json(
    404,
    flavor == GiteaFlavor.gitea
        ? {'message': detail, 'url': _swagger}
        : {'message': operation, 'url': _swagger, 'errors': [detail]},
  );

  static http.Response _unknownRoute() => _json(404, {'message': 'not found', 'url': _swagger});

  static http.Response _json(int status, Object? body) => http.Response(
    jsonEncode(body),
    status,
    headers: {'content-type': 'application/json;charset=utf-8'},
  );
}
