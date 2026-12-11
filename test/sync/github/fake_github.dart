import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flatplan/src/sync/git_host/git_blob.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// One commit of [FakeGitHub]: the whole tree it records, as path ->
/// content, and its parent (null for the first commit of a branch).
class FakeCommit {
  final Map<String, String> tree;
  final String? parent;

  FakeCommit({required this.tree, this.parent});
}

/// A scripted github.com: the part of the REST API FlatPlan uses, in memory,
/// answering the way the live server was seen to answer (see the appendix of
/// the GitHub provider design).
///
/// Not modelled: file modes other than `100644` outside listings (see
/// [fileModes]), GET on a folder through the contents API, GET on a blob,
/// and rate limits (use [failWith]).
class FakeGitHub {
  static const baseUrl = 'https://api.github.test';

  static const _docs = 'https://docs.github.test/rest';
  static const _notFoundMessage = 'Not Found';
  static const _emptyMessage = 'Git Repository is empty.';

  /// The token that may read and write, and the one that may only read: a
  /// write with it answers 403, though `permissions.push` stays true.
  String validToken = 'github-secret';
  String readOnlyToken = 'github-read-only';

  /// When set, every answer carries this as `X-OAuth-Scopes`, the way a
  /// classic token's answers do (`repo, gist`; empty for no scopes).
  String? classicScopes;

  /// When set, every answer carries this as
  /// `GitHub-Authentication-Token-Expiration`
  /// (`2027-01-09 23:00:00 UTC`).
  String? tokenExpiration;

  String owner = 'alice';
  String repo = 'budget';
  int repoId = 42;
  String defaultBranch = 'main';
  bool isPrivate = true;

  /// An archived repository answers every write with 404 `Not Found`.
  bool archived = false;

  /// `permissions.push` of the repository. It describes the account, not the
  /// token, so it changes no answer here but the repository's own JSON.
  bool canPush = true;

  /// The repository's commits by id, and its branches: name -> commit id. No
  /// refs means an empty repository.
  final Map<String, FakeCommit> commits = {};
  final Map<String, String> refs = {};

  /// When set (`owner/name`), the repository lives there; requests to the old
  /// path answer 301 (GET) or 307 with `Location` set to
  /// `<baseUrl>/repositories/<id>/<rest>`.
  String? renamedTo;

  /// When set, the old path holds a different, empty repository with this
  /// id. Without [renamedTo] the original repository is gone.
  int? recreatedId;

  /// Extra repositories, built with [repoEntry]: listed by `/user/repos`
  /// when `private` matches the filter and found by name and id. Each
  /// answers like an empty repository.
  final List<Map<String, dynamic>> otherRepos = [];

  /// When true, every tree listing is cut short and says `truncated: true`.
  bool truncateTrees = false;

  /// Path -> the mode a tree listing gives that path instead of `100644`:
  /// `100755` (an executable file), `120000` (a symlink, still of type
  /// `blob`) or `160000` (a submodule, of type `commit`). Folders need no
  /// entry: a path below one lists it as `040000` `tree`.
  final Map<String, String> fileModes = {};

  /// Key -> (status, message). A key matches as a prefix of the request's
  /// `METHOD path?query` (`PATCH /repos/alice/budget/git/refs/`) or of its
  /// path alone, and answers before any route is tried.
  final Map<String, (int, String)> failWith = {};

  /// Key -> thrown object, matched like [failWith] but before the token is
  /// even looked at (offline, handshake failure). The key `''` matches every
  /// request.
  final Map<String, Object> throwOnRequest = {};

  /// Run once a branch move or a file creation has been accepted (token,
  /// permission, body) and before it is applied, so a test can make another
  /// device's commit in between.
  FutureOr<void> Function()? beforeMoveBranch;
  FutureOr<void> Function()? beforeCreateFile;

  /// Every request, as `METHOD path?query`, thrown-on ones included.
  final List<String> calls = [];

  /// The message of every commit made through the API (`git/commits` and
  /// `contents`), whether or not a branch ever pointed at it. [addCommit]
  /// is not recorded.
  final List<String> commitMessages = [];

  late final http.Client client = MockClient(_handle);

  late final _State _main = _State(commits, refs, commitMessages);
  final _State _recreated = _State({}, {}, []);
  final Map<String, _State> _others = {};

  /// Trees made by `POST git/trees`, by id, until a commit uses them. Git's
  /// empty tree is always there: github.com takes a commit of it without the
  /// tree having been created first.
  final Map<String, Map<String, String>> _trees = {gitEmptyTreeSha: const {}};
  int _serial = 0;

  /// A repository as the API describes it, for [otherRepos].
  static Map<String, dynamic> repoEntry({
    required int id,
    required String fullName,
    bool private = true,
    bool canPush = true,
    bool archived = false,
    String defaultBranch = 'main',
  }) {
    final slash = fullName.indexOf('/');
    return {
      'id': id,
      'name': fullName.substring(slash + 1),
      'full_name': fullName,
      'private': private,
      'archived': archived,
      'default_branch': defaultBranch,
      'owner': {'login': fullName.substring(0, slash)},
      'permissions': {'admin': canPush, 'maintain': canPush, 'push': canPush, 'triage': canPush, 'pull': true},
    };
  }

  /// Seeds a commit on [branch] the way another device's push would: on top
  /// of the branch's head (the first commit has no parent), with [changes]
  /// applied to its tree (a null content deletes the path). Creates the
  /// branch. Returns the commit id.
  String addCommit(String branch, Map<String, String?> changes) {
    final parent = refs[branch];
    final tree = Map<String, String>.of(parent == null ? const {} : commits[parent]!.tree);
    changes.forEach((path, content) => content == null ? tree.remove(path) : tree[path] = content);
    final id = _newCommitId();
    commits[id] = FakeCommit(tree: tree, parent: parent);
    refs[branch] = id;
    return id;
  }

  /// The commit [branch] points at, or null.
  String? head(String branch) => refs[branch];

  /// The content of [path] at the head of [branch], or null.
  String? fileOn(String branch, String path) {
    final id = refs[branch];
    return id == null ? null : commits[id]?.tree[path];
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
    defaultBranch: defaultBranch,
  );

  Map<String, dynamic> get _recreatedJson =>
      repoEntry(id: recreatedId!, fullName: _oldName, private: isPrivate, defaultBranch: defaultBranch);

  String _newCommitId() => gitBlobSha('commit ${++_serial}');

  Future<http.Response> _handle(http.Request request) async {
    final url = request.url;
    final call = '${request.method} ${url.path}${url.hasQuery ? '?${url.query}' : ''}';
    calls.add(call);
    for (final entry in throwOnRequest.entries) {
      if (_matches(entry.key, call, url.path)) throw entry.value;
    }

    final token = request.headers['authorization'];
    final readOnly = token == 'Bearer $readOnlyToken';
    if (token != 'Bearer $validToken' && !readOnly) {
      return _json(401, {'message': 'Bad credentials', 'documentation_url': _docs, 'status': '401'});
    }
    for (final entry in failWith.entries) {
      if (_matches(entry.key, call, url.path)) {
        return _json(entry.value.$1, {'message': entry.value.$2, 'documentation_url': _docs});
      }
    }

    final response = await _route(request, readOnly: readOnly);
    return http.Response.bytes(
      response.bodyBytes,
      response.statusCode,
      headers: {
        ...response.headers,
        'x-oauth-scopes': ?classicScopes,
        'github-authentication-token-expiration': ?tokenExpiration,
      },
    );
  }

  static bool _matches(String key, String call, String path) => call.startsWith(key) || path.startsWith(key);

  Future<http.Response> _route(http.Request request, {required bool readOnly}) async {
    final url = request.url;
    final get = request.method == 'GET';
    if (url.path == '/user/repos' && get) return _userRepos(url);
    final byId = RegExp(r'^/repositories/(\d+)$').firstMatch(url.path);
    if (byId != null && get) return _repoById(int.parse(byId.group(1)!));
    if (url.path.startsWith('/repos/')) {
      final segments = url.path.substring('/repos/'.length).split('/');
      if (segments.length >= 2) {
        return _repoRequest(request, segments, readOnly: readOnly);
      }
    }
    return _notFound();
  }

  /// [segments] are still percent-encoded: owner, name, then the endpoint.
  Future<http.Response> _repoRequest(http.Request request, List<String> segments, {required bool readOnly}) async {
    final name = '${Uri.decodeComponent(segments[0])}/${Uri.decodeComponent(segments[1])}'.toLowerCase();
    final tail = [for (final s in segments.skip(2)) Uri.decodeComponent(s)];
    final oldName = _oldName.toLowerCase();
    if (name == oldName && recreatedId != null) {
      return _repoEndpoint(request, tail, _recreated, _recreatedJson, readOnly: readOnly);
    }
    if (name == _fullName.toLowerCase()) {
      return _repoEndpoint(request, tail, _main, _repoJson, readOnly: readOnly);
    }
    if (name == oldName) {
      final rest = segments.skip(2).join('/');
      return http.Response(
        jsonEncode({
          'message': 'Moved Permanently',
          'url': '$baseUrl/repositories/$repoId',
          'documentation_url': _docs,
        }),
        request.method == 'GET' ? 301 : 307,
        headers: {
          'content-type': 'application/json; charset=utf-8',
          'location': '$baseUrl/repositories/$repoId${rest.isEmpty ? '' : '/$rest'}',
        },
      );
    }
    for (final other in otherRepos) {
      if ((other['full_name'] as String).toLowerCase() == name) {
        return _repoEndpoint(
          request,
          tail,
          _others.putIfAbsent(name, () => _State({}, {}, [])),
          other,
          readOnly: readOnly,
        );
      }
    }
    return _notFound();
  }

  /// The endpoints of one repository, [json] being how the API describes it
  /// and [state] what it holds. [tail] is decoded.
  Future<http.Response> _repoEndpoint(
    http.Request request,
    List<String> tail,
    _State state,
    Map<String, dynamic> json, {
    required bool readOnly,
  }) async {
    final url = request.url;
    final get = request.method == 'GET';
    if (!get) {
      if (readOnly) {
        return _json(403, {
          'message': 'Resource not accessible by personal access token',
          'documentation_url': _docs,
          'status': '403',
        });
      }
      if (json['archived'] == true) return _notFound();
    }
    final empty = state.refs.isEmpty;
    final isMain = identical(state, _main);

    if (tail.isEmpty && get) return _json(200, json);
    if (tail.length == 1 && tail.first == 'branches' && get) {
      final names = state.refs.keys.toList()..sort();
      return _page(url, [
        for (final b in names)
          {
            'name': b,
            'commit': {'sha': state.refs[b]},
            'protected': false,
          },
      ]);
    }

    if (tail.length >= 2 && tail.first == 'git') {
      final what = tail[1];
      final rest = tail.skip(2).toList();
      // github.com refuses every git object request on an empty repository.
      if (empty) return _json(409, {'message': _emptyMessage});
      if (what == 'ref' && get && rest.length > 1 && rest.first == 'heads') {
        final sha = state.refs[rest.skip(1).join('/')];
        if (sha == null) return _notFound();
        return _json(200, {
          'ref': 'refs/heads/${rest.skip(1).join('/')}',
          'object': {'sha': sha, 'type': 'commit'},
        });
      }
      if (what == 'trees' && get && rest.isNotEmpty) {
        return _listTree(state, rest.join('/'), recursive: url.queryParameters['recursive'] == '1');
      }
      if (what == 'trees' && rest.isEmpty && request.method == 'POST') {
        return _createTree(request, state);
      }
      if (what == 'commits' && rest.isEmpty && request.method == 'POST') {
        return _createCommit(request, state);
      }
      if (what == 'blobs' && rest.isEmpty && request.method == 'POST') {
        return _createBlob(request);
      }
      if (what == 'refs' && request.method == 'PATCH' && rest.length > 1 && rest.first == 'heads') {
        return _moveBranch(request, state, rest.skip(1).join('/'), isMain: isMain);
      }
    }

    if (tail.isNotEmpty && tail.first == 'contents') {
      final path = tail.skip(1).join('/');
      if (get) return _readContents(url, state, path);
      if (request.method == 'PUT' && path.isNotEmpty) {
        return _createContents(request, state, path, isMain: isMain);
      }
    }
    return _notFound();
  }

  /// `git/trees/{commit}:{folder}`, or `git/trees/{commit}` for the root.
  /// With [recursive] (`?recursive=1`) every blob below is listed with its
  /// path from there, after a `tree` entry for each folder on the way.
  http.Response _listTree(_State state, String spec, {bool recursive = false}) {
    final colon = spec.indexOf(':');
    final ref = colon == -1 ? spec : spec.substring(0, colon);
    final folder = colon == -1 ? '' : spec.substring(colon + 1);
    final commit = state.commits[state.commits.containsKey(ref) ? ref : state.refs[ref]];
    // A commit whose tree is empty has no tree to read: 404 for the root too.
    if (commit == null || commit.tree.isEmpty) return _notFound();
    if (folder.isNotEmpty && commit.tree.containsKey(folder)) {
      return _json(422, {'message': 'Invalid object requested. SHA must identify a commit or a tree.'});
    }
    final prefix = folder.isEmpty ? '' : '$folder/';
    final entries = <Map<String, dynamic>>[];
    final folders = <String>{};
    for (final path in commit.tree.keys.toList()..sort()) {
      if (!path.startsWith(prefix)) continue;
      final rest = path.substring(prefix.length);
      final parts = rest.split('/');
      // The folders on the way: the first only, or all of them.
      final deepest = recursive ? parts.length : math.min(2, parts.length);
      for (var depth = 1; depth < deepest; depth++) {
        final name = parts.take(depth).join('/');
        if (folders.add(name)) {
          entries.add({'path': name, 'mode': '040000', 'type': 'tree', 'sha': gitBlobSha('tree $prefix$name')});
        }
      }
      if (parts.length == 1 || recursive) {
        final mode = fileModes[path] ?? '100644';
        entries.add({
          'path': rest,
          'mode': mode,
          'type': mode == '160000' ? 'commit' : 'blob',
          'sha': gitBlobSha(commit.tree[path]!),
        });
      }
    }
    if (entries.isEmpty) return _notFound();
    return _json(200, {
      'sha': gitBlobSha('tree $spec'),
      'tree': truncateTrees ? entries.take(entries.length ~/ 2).toList() : entries,
      'truncated': truncateTrees,
    });
  }

  http.Response _createTree(http.Request request, _State state) {
    final body = _body(request);
    if (body == null) return _badJson();
    final entries = body['tree'];
    if (entries is! List || entries.isEmpty) {
      return _json(422, {'message': 'Invalid tree info'});
    }
    final base = body['base_tree'] as String?;
    final baseTree = base == null ? const <String, String>{} : (state.commits[base]?.tree ?? _trees[base]);
    if (baseTree == null) {
      return _json(422, {'message': 'base_tree does not exist'});
    }
    final tree = Map<String, String>.of(baseTree);
    for (final entry in entries.cast<Map<String, dynamic>>()) {
      final path = entry['path'] as String;
      if (entry['mode'] != '100644' || entry['type'] != 'blob') {
        return _json(422, {'message': 'Invalid tree info'});
      }
      if (entry.containsKey('sha') && entry['sha'] == null) {
        if (tree.remove(path) == null) {
          return _json(422, {'message': 'GitRPC::BadObjectState'});
        }
      } else if (entry['content'] is String) {
        tree[path] = entry['content'] as String;
      } else {
        return _json(422, {'message': 'Invalid tree info'});
      }
    }
    // github.com answers 404 `Not Found` for a tree with no entries, whether
    // the list was empty (422) or a delete took the last file.
    if (tree.isEmpty) return _notFound();
    final sha = gitBlobSha(
      'tree ${jsonEncode([
        for (final k in tree.keys.toList()..sort()) [k, tree[k]],
      ])}',
    );
    _trees[sha] = tree;
    return _json(201, {'sha': sha, 'truncated': false});
  }

  http.Response _createCommit(http.Request request, _State state) {
    final body = _body(request);
    if (body == null) return _badJson();
    final message = body['message'];
    final tree = _trees[body['tree']];
    final parents = (body['parents'] as List? ?? const []).cast<String>();
    if (message is! String) {
      return _json(422, {'message': 'Invalid request.\n\n"message" wasn\'t supplied.'});
    }
    if (tree == null) return _json(422, {'message': 'Tree SHA does not exist'});
    if (parents.any((p) => !state.commits.containsKey(p))) {
      return _json(422, {'message': 'Parent SHA does not exist'});
    }
    final id = _newCommitId();
    state.commits[id] = FakeCommit(tree: Map.of(tree), parent: parents.isEmpty ? null : parents.first);
    state.messages.add(message);
    return _json(201, {
      'sha': id,
      'message': message,
      'tree': {'sha': body['tree']},
      'parents': [
        for (final p in parents) {'sha': p},
      ],
    });
  }

  http.Response _createBlob(http.Request request) {
    final body = _body(request);
    if (body == null || body['content'] is! String) return _badJson();
    // Nothing is kept: the blob is unreferenced and invisible.
    return _json(201, {'sha': gitBlobSha(body['content'] as String)});
  }

  Future<http.Response> _moveBranch(http.Request request, _State state, String branch, {required bool isMain}) async {
    final body = _body(request);
    if (body == null) return _badJson();
    // FlatPlan always sends `force: false`: forcing is the one call that could
    // drop another device's commit. The appendix saw a stale move refused
    // with or without `force: false`; what `force: true` does was never
    // probed. Anything else is refused loudly, so every test that moves a
    // branch through the fake also guards against forcing.
    if (body['force'] != false) {
      throw StateError('A branch move must send force: false, not force: ${body['force']}.');
    }
    if (isMain) await beforeMoveBranch?.call();
    final head = state.refs[branch];
    if (head == null) {
      return _json(422, {'message': 'Reference does not exist'});
    }
    final target = body['sha'];
    if (target is! String || !state.commits.containsKey(target)) {
      return _json(422, {'message': 'Object does not exist'});
    }
    // A fast forward: the new commit is the head or has it among its
    // ancestors.
    String? walk = target;
    while (walk != null && walk != head) {
      walk = state.commits[walk]?.parent;
    }
    if (walk == null) {
      return _json(422, {'message': 'Update is not a fast forward'});
    }
    state.refs[branch] = target;
    return _json(200, {
      'ref': 'refs/heads/$branch',
      'object': {'sha': target, 'type': 'commit'},
    });
  }

  http.Response _readContents(Uri url, _State state, String path) {
    if (state.refs.isEmpty) {
      return _json(404, {'message': 'This repository is empty.'});
    }
    final ref = url.queryParameters['ref'] ?? defaultBranch;
    final id = state.refs[ref] ?? (state.commits.containsKey(ref) ? ref : null);
    if (id == null) {
      return _json(404, {'message': 'No commit found for the ref $ref'});
    }
    final content = state.commits[id]!.tree[path];
    if (content == null) return _notFound();
    final encoded = base64.encode(utf8.encode(content));
    return _json(200, {
      'type': 'file',
      'name': path.split('/').last,
      'path': path,
      'size': utf8.encode(content).length,
      'sha': gitBlobSha(content),
      'encoding': 'base64',
      // As github.com sends it: lines of 60 characters, each ending in \n.
      'content': [
        for (var i = 0; i < encoded.length; i += 60) '${encoded.substring(i, math.min(i + 60, encoded.length))}\n',
      ].join(),
    });
  }

  /// `PUT contents/{path}`: one commit with that file, on [branch] (the
  /// request's, or the default). An empty repository gets the branch with a
  /// parentless commit; an existing branch gets the commit on top of its head.
  Future<http.Response> _createContents(http.Request request, _State state, String path, {required bool isMain}) async {
    final body = _body(request);
    if (body == null) return _badJson();
    final message = body['message'];
    final encoded = body['content'];
    if (message is! String || encoded is! String) {
      return _json(422, {'message': 'Invalid request.\n\n"message" wasn\'t supplied.'});
    }
    if (isMain) await beforeCreateFile?.call();
    final branch = body['branch'] as String? ?? defaultBranch;
    final head = state.refs[branch];
    if (head == null && state.refs.isNotEmpty) {
      return _json(404, {'message': 'Branch $branch not found'});
    }
    final tree = Map<String, String>.of(head == null ? const {} : state.commits[head]!.tree);
    if (tree.containsKey(path)) {
      return _json(422, {'message': 'Invalid request.\n\n"sha" wasn\'t supplied.'});
    }
    final content = utf8.decode(base64.decode(encoded));
    tree[path] = content;
    final id = _newCommitId();
    state.commits[id] = FakeCommit(tree: tree, parent: head);
    state.refs[branch] = id;
    state.messages.add(message);
    return _json(201, {
      'content': {'name': path.split('/').last, 'path': path, 'sha': gitBlobSha(content)},
      'commit': {'sha': id, 'message': message},
    });
  }

  http.Response _userRepos(Uri url) {
    final privateOnly = url.queryParameters['visibility'] == 'private';
    final candidates = [if (_originalExists) _repoJson, if (recreatedId != null) _recreatedJson, ...otherRepos];
    return _page(url, [
      for (final r in candidates)
        if (!privateOnly || r['private'] == true) r,
    ]);
  }

  http.Response _repoById(int id) {
    if (id == recreatedId) return _json(200, _recreatedJson);
    if (id == repoId && _originalExists) return _json(200, _repoJson);
    for (final other in otherRepos) {
      if (other['id'] == id) return _json(200, other);
    }
    return _notFound();
  }

  /// One page of [items] (`per_page`, default 30, at most 100; `page`), with
  /// a `Link` header while more follow.
  http.Response _page(Uri url, List<Object?> items) {
    final perPage = (int.tryParse(url.queryParameters['per_page'] ?? '') ?? 30).clamp(1, 100).toInt();
    final page = math.max(1, int.tryParse(url.queryParameters['page'] ?? '') ?? 1);
    final last = math.max(1, (items.length / perPage).ceil());
    String pageUrl(int n) => url.replace(queryParameters: {...url.queryParameters, 'page': '$n'}).toString();
    return _json(
      200,
      items.skip((page - 1) * perPage).take(perPage).toList(),
      headers: {if (page < last) 'link': '<${pageUrl(page + 1)}>; rel="next", <${pageUrl(last)}>; rel="last"'},
    );
  }

  static Map<String, dynamic>? _body(http.Request request) {
    try {
      final decoded = jsonDecode(request.body);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      return null;
    }
  }

  static http.Response _badJson() => _json(400, {'message': 'Problems parsing JSON'});

  static http.Response _notFound() =>
      _json(404, {'message': _notFoundMessage, 'documentation_url': _docs, 'status': '404'});

  static http.Response _json(int status, Object? body, {Map<String, String> headers = const {}}) =>
      http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json; charset=utf-8', ...headers});
}

/// What one repository holds: [FakeGitHub] keeps one for the vault's
/// repository, one for a recreated one and one per other repository.
class _State {
  final Map<String, FakeCommit> commits;
  final Map<String, String> refs;
  final List<String> messages;

  _State(this.commits, this.refs, this.messages);
}
