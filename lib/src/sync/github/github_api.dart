import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../remote_store.dart';
import 'github_settings.dart';

/// A non-2xx answer other than 401 and the "come back later" statuses.
class GitHubApiException implements Exception {
  final int status;
  final String message;

  const GitHubApiException(this.status, this.message);

  @override
  String toString() => message;
}

/// Any 3xx answer. Redirects are never followed: a GET would silently read
/// a renamed repository and a POST would fail with no explanation.
class RepositoryMoved extends GitHubApiException {
  /// The `Location` header resolved against the request's URL; null when
  /// absent.
  final String? location;

  RepositoryMoved(int status, this.location)
    : super(
        status,
        location == null ? 'GitHub answered HTTP $status without saying where to.' : 'GitHub redirects to $location.',
      );
}

/// The vault's repository is no longer the one it was created with (it was
/// renamed, deleted, or another repository now lives at its path). Only a
/// new vault fixes this, so it needs the user's attention.
class RepositoryChanged extends GitHubApiException implements RemoteNeedsAttention {
  const RepositoryChanged(super.status, super.message);
}

/// The vault's repository is archived: readable, but GitHub answers every
/// write with 404, which would otherwise read as a lost repository.
class RepositoryArchived extends GitHubApiException implements RemoteNeedsAttention {
  const RepositoryArchived(super.status, super.message);
}

class GitHubRepo {
  final int id;
  final String name;
  final String fullName;
  final String defaultBranch;
  final bool isPrivate;
  final bool archived;

  /// `permissions.push`. It describes the account, not the token: a token
  /// with Contents: Read-only still sees `true`, so it is for display only.
  final bool canPush;

  const GitHubRepo({
    required this.id,
    required this.name,
    required this.fullName,
    required this.defaultBranch,
    required this.isPrivate,
    required this.archived,
    required this.canPush,
  });

  String get owner => fullName.split('/').first;

  factory GitHubRepo.fromJson(Map<String, dynamic> json) => GitHubRepo(
    id: json['id'] as int,
    name: json['name'] as String,
    fullName: json['full_name'] as String,
    defaultBranch: json['default_branch'] as String? ?? 'main',
    isPrivate: json['private'] as bool? ?? false,
    archived: json['archived'] as bool? ?? false,
    canPush: (json['permissions'] as Map<String, dynamic>?)?['push'] as bool? ?? false,
  );
}

/// One entry of a tree listing: [name] is relative to the listed folder.
class TreeEntry {
  final String name;

  /// `100644` and `100755` are files, `120000` a symlink, `040000` a
  /// folder, `160000` a submodule.
  final String mode;

  /// `blob`, `tree` or `commit`.
  final String type;

  /// The git blob SHA for a file.
  final String sha;

  const TreeEntry({required this.name, required this.mode, required this.type, required this.sha});

  bool get isFile => type == 'blob' && (mode == '100644' || mode == '100755');

  factory TreeEntry.fromJson(Map<String, dynamic> json) => TreeEntry(
    name: json['path'] as String,
    mode: json['mode'] as String,
    type: json['type'] as String,
    sha: json['sha'] as String,
  );
}

class FolderTree {
  final List<TreeEntry> entries;

  /// True when GitHub left entries out of [entries]. A caller must not use a
  /// truncated listing: files missing from it would look deleted.
  final bool truncated;

  const FolderTree({required this.entries, required this.truncated});

  /// `truncated` is required, not defaulted: an answer that does not say
  /// whether it is complete is not trusted to be.
  factory FolderTree.fromJson(Map<String, dynamic> json) => FolderTree(
    entries: [for (final e in json['tree'] as List) TreeEntry.fromJson(e as Map<String, dynamic>)],
    truncated: json['truncated'] as bool,
  );
}

class RepoFile {
  final String content;

  /// The git blob SHA of [content].
  final String sha;

  const RepoFile({required this.content, required this.sha});
}

/// One file operation of a tree.
class TreeChange {
  final String path;

  /// Plain text; null for a delete.
  final String? content;

  const TreeChange.put(this.path, String this.content);

  const TreeChange.delete(this.path) : content = null;

  /// A put carries its content inline; a delete is the same entry with
  /// `sha: null`.
  Map<String, dynamic> toJson() => {
    'path': path,
    'mode': '100644',
    'type': 'blob',
    if (content != null) 'content': content else 'sha': null,
  };
}

enum WriteAccess { granted, denied, unknown }

/// Thin typed client over the GitHub REST API (version 2022-11-28). A request
/// that fails, or answers what cannot be parsed, throws [RemoteUnreachable],
/// [RemoteAuthRejected] or [GitHubApiException]. Misuse is not mapped:
/// [createTree] throws [ArgumentError] for an empty list without sending
/// anything, and a [baseUrl] that is not a URL can fail before any request
/// goes out, with the URI parser's [FormatException].
class GitHubApi {
  static const apiRoot = 'https://api.github.com';

  static const _pageSize = 100;

  /// A list is read from no more pages than this, so a server that never
  /// stops sending `next` cannot keep the picker waiting.
  static const _maxPages = 10;

  final http.Client client;
  final String token;
  final String baseUrl;
  final Duration timeout;

  DateTime? _tokenExpiresAt;
  List<String>? _oauthScopes;

  GitHubApi({
    required this.client,
    required this.token,
    this.baseUrl = apiRoot,
    this.timeout = const Duration(seconds: 30),
  });

  /// When the token expires, from the `GitHub-Authentication-Token-Expiration`
  /// header of the latest successful answer, as a local calendar date. Null
  /// before any answer, when the header is absent (a token without expiry),
  /// or when it is not a date.
  DateTime? get tokenExpiresAt => _tokenExpiresAt;

  /// `X-OAuth-Scopes` of the latest answer: the scopes of a classic token
  /// (empty for none), null when the header is absent, as for a fine-grained
  /// token.
  List<String>? get oauthScopes => _oauthScopes;

  /// The private repositories the token can see, most recently pushed first,
  /// archived ones dropped. `visibility=private`: without it, a token limited
  /// to one repository still lists every public repository of the account.
  Future<List<GitHubRepo>> listRepos() async {
    final repos = await _getPages('/user/repos', {
      'visibility': 'private',
      'per_page': '$_pageSize',
      'sort': 'pushed',
    }, (json) => [for (final r in json as List) GitHubRepo.fromJson(r as Map<String, dynamic>)]);
    return [
      for (final repo in repos)
        if (!repo.archived) repo,
    ];
  }

  Future<GitHubRepo> repo(String owner, String repo) async =>
      _getJson(_repoPath(owner, repo), (json) => GitHubRepo.fromJson(json as Map<String, dynamic>));

  /// Only to name the new path of a renamed repository.
  Future<GitHubRepo> repoById(int id) async =>
      _getJson('/repositories/$id', (json) => GitHubRepo.fromJson(json as Map<String, dynamic>));

  /// Every branch name. An empty repository answers `[]`.
  Future<List<String>> branches(String owner, String repo) => _getPages('${_repoPath(owner, repo)}/branches', {
    'per_page': '$_pageSize',
  }, (json) => [for (final b in json as List) (b as Map<String, dynamic>)['name'] as String]);

  /// The commit [branch] points at. Null for an empty repository, which
  /// answers 409 `Git Repository is empty.`; a missing branch of a repository
  /// with commits is 404. Any other 409 is rethrown: it must never read as an
  /// empty repository, whose listing makes a pull delete every mirror file.
  Future<String?> head(String owner, String repo, String branch) async {
    try {
      return await _getJson(
        '${_repoPath(owner, repo)}/git/ref/heads/${_encodePath(branch)}',
        (json) => ((json as Map<String, dynamic>)['object'] as Map<String, dynamic>)['sha'] as String,
      );
    } on GitHubApiException catch (e) {
      if (e.status == 409 && e.message.toLowerCase().contains('empty')) return null;
      rethrow;
    }
  }

  /// The entries of [folder] (the root when empty) at [commit]. A missing
  /// folder is 404, and so is anything at a commit whose tree is empty.
  Future<FolderTree> folderTree(String owner, String repo, String commit, String folder) async {
    final spec = folder.isEmpty ? _encodePath(commit) : '${_encodePath(commit)}:${_encodePath(folder)}';
    try {
      return await _getJson(
        '${_repoPath(owner, repo)}/git/trees/$spec',
        (json) => FolderTree.fromJson(json as Map<String, dynamic>),
      );
    } on GitHubApiException catch (e) {
      if (e.status == 422 && folder.isNotEmpty) {
        throw GitHubApiException(422, "'$folder' is a file, not a folder.");
      }
      rethrow;
    }
  }

  /// Every entry of the tree of [commit], folders included, each named by its
  /// path from the root. A commit whose tree is empty is 404.
  Future<FolderTree> fullTree(String owner, String repo, String commit) async => _getJson(
    '${_repoPath(owner, repo)}/git/trees/${_encodePath(commit)}',
    (json) => FolderTree.fromJson(json as Map<String, dynamic>),
    {'recursive': '1'},
  );

  /// The file at [path] on [ref] (a branch or a commit).
  Future<RepoFile> readFile(String owner, String repo, String ref, String path) async {
    final found = await _getJson<({String sha, String? content})>(_contentsPath(owner, repo, path), (json) {
      final body = json as Map<String, dynamic>;
      final sha = body['sha'] as String;
      // Over 1 MB the contents API sends no content.
      if (body['encoding'] == 'none') return (sha: sha, content: null);
      return (sha: sha, content: _decodeContent(body));
    }, {'ref': ref});
    final content = found.content;
    if (content != null) return RepoFile(content: content, sha: found.sha);

    final blob = await _getJson(
      '${_repoPath(owner, repo)}/git/blobs/${Uri.encodeComponent(found.sha)}',
      (json) => _decodeContent(json as Map<String, dynamic>),
    );
    return RepoFile(content: blob, sha: found.sha);
  }

  /// A tree with [changes] applied to the tree of [baseCommit]; returns its
  /// SHA. An empty [changes] is refused without a request: GitHub answers 422
  /// for an empty tree, and a push with nothing to change must send nothing.
  Future<String> createTree(String owner, String repo, String baseCommit, List<TreeChange> changes) async {
    if (changes.isEmpty) {
      throw ArgumentError.value(changes, 'changes', 'must not be empty: a push with nothing to change sends nothing');
    }
    return _sendJson('POST', '${_repoPath(owner, repo)}/git/trees', {
      'base_tree': baseCommit,
      'tree': [for (final c in changes) c.toJson()],
    }, (json) => (json as Map<String, dynamic>)['sha'] as String);
  }

  /// A commit of [tree] on top of [parent]. No branch points at it yet.
  Future<String> createCommit(String owner, String repo, String message, String tree, String parent) =>
      _sendJson('POST', '${_repoPath(owner, repo)}/git/commits', {
        'message': message,
        'tree': tree,
        'parents': [parent],
      }, (json) => (json as Map<String, dynamic>)['sha'] as String);

  /// Moves [branch] to [commit] only if that is a fast forward. `force` is
  /// always sent and always false: forcing is the one call that could drop
  /// another device's commit.
  Future<void> moveBranch(String owner, String repo, String branch, String commit) async {
    await _send(
      'PATCH',
      '${_repoPath(owner, repo)}/git/refs/heads/${_encodePath(branch)}',
      jsonBody: {'sha': commit, 'force': false},
    );
  }

  /// A commit that adds the file [path] on [branch] and returns its SHA. An
  /// empty repository accepts nothing else: this creates the branch.
  Future<String> createFile(String owner, String repo, String branch, String path, String message, String content) =>
      _sendJson('PUT', _contentsPath(owner, repo, path), {
        'message': message,
        'content': base64.encode(utf8.encode(content)),
        'branch': branch,
      }, (json) => ((json as Map<String, dynamic>)['commit'] as Map<String, dynamic>)['sha'] as String);

  /// Creates an empty blob, which makes no commit and moves no branch (it is
  /// unreferenced and invisible). 201 means the token may write, 403 that it
  /// may only read; anything else (409 on an empty repository included) says
  /// nothing. Auth and connection failures propagate.
  Future<WriteAccess> probeWriteAccess(String owner, String repo) async {
    try {
      await _send('POST', '${_repoPath(owner, repo)}/git/blobs', jsonBody: {'content': '', 'encoding': 'utf-8'});
      return WriteAccess.granted;
    } on GitHubApiException catch (e) {
      return e.status == 403 ? WriteAccess.denied : WriteAccess.unknown;
    }
  }

  static String _repoPath(String owner, String repo) =>
      '/repos/${Uri.encodeComponent(owner)}/${Uri.encodeComponent(repo)}';

  static String _contentsPath(String owner, String repo, String path) =>
      '${_repoPath(owner, repo)}/contents/${_encodePath(path)}';

  /// Encodes each segment on its own and keeps the slashes literal.
  static String _encodePath(String path) => path.split('/').map(Uri.encodeComponent).join('/');

  /// The text of a `content` that is base64 with line breaks, as the
  /// contents and blob APIs send it.
  static String _decodeContent(Map<String, dynamic> body) {
    final encoding = body['encoding'];
    if (encoding != 'base64') {
      throw FormatException('unsupported content encoding "$encoding"');
    }
    final encoded = (body['content'] as String).replaceAll(RegExp(r'\s'), '');
    return utf8.decode(base64.decode(encoded));
  }

  Future<T> _getJson<T>(String path, T Function(Object? json) parse, [Map<String, String>? query]) async =>
      _parseJson(await _send('GET', path, query: query), parse);

  Future<T> _sendJson<T>(String method, String path, Map<String, dynamic> body, T Function(Object? json) parse) async =>
      _parseJson(await _send(method, path, jsonBody: body), parse);

  /// Every item of a paged list, following `Link: rel="next"` for at most
  /// [_maxPages] pages. Only the query parameters of the link are used, on
  /// top of the ones already sent and always against [baseUrl], so a link to
  /// another host never receives the token.
  Future<List<T>> _getPages<T>(String path, Map<String, String> query, List<T> Function(Object? json) parse) async {
    final items = <T>[];
    var current = query;
    for (var page = 1; page <= _maxPages; page++) {
      final response = await _send('GET', path, query: current);
      final (:pageItems, :next) = _parseJson(response, (json) => (pageItems: parse(json), next: _nextQuery(response)));
      items.addAll(pageItems);
      if (next == null) break;
      current = {...current, ...next};
    }
    return items;
  }

  /// The query parameters of the `rel="next"` link, or null on the last page.
  static Map<String, String>? _nextQuery(http.Response response) {
    final header = response.headers['link'];
    if (header == null) return null;
    for (final link in RegExp(r'<([^>]*)>([^<]*)').allMatches(header)) {
      if (RegExp(r'rel\s*=\s*"?next"?\s*(;|,|$)').hasMatch(link[2]!)) {
        return Uri.parse(link[1]!).queryParameters;
      }
    }
    return null;
  }

  /// Decodes and parses a 2xx response's body, mapping a malformed body
  /// (not JSON, or JSON of the wrong shape, or bad base64 or UTF-8) to
  /// [GitHubApiException] instead of letting [FormatException]/[TypeError]
  /// escape [GitHubApi].
  static T _parseJson<T>(http.Response response, T Function(Object? json) parse) {
    try {
      return parse(jsonDecode(utf8.decode(response.bodyBytes)));
    } on FormatException catch (e) {
      throw GitHubApiException(response.statusCode, 'Unexpected answer from GitHub: ${e.message}');
    } on TypeError catch (e) {
      throw GitHubApiException(response.statusCode, 'Unexpected answer from GitHub: $e');
    }
  }

  Uri _uri(String path, Map<String, String>? query) {
    final uri = Uri.parse('$baseUrl$path');
    return query == null ? uri : uri.replace(queryParameters: query);
  }

  Future<http.Response> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? jsonBody,
  }) async {
    final uri = _uri(path, query);
    final request = http.Request(method, uri)
      ..followRedirects = false
      ..headers['Authorization'] = 'Bearer $token'
      ..headers['Accept'] = 'application/vnd.github+json'
      ..headers['X-GitHub-Api-Version'] = '2022-11-28'
      // GitHub refuses requests without a User-Agent.
      ..headers['User-Agent'] = 'FlatPlan';
    if (jsonBody != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(jsonBody);
    }

    final http.Response response;
    try {
      // One deadline for the whole exchange: two consecutive timeouts
      // would let a slow server take twice as long as `timeout` says.
      response = await Future(() async {
        final streamed = await client.send(request);
        return http.Response.fromStream(streamed);
      }).timeout(timeout);
    } on HandshakeException catch (e) {
      throw RemoteUnreachable(reason: UnreachableReason.tls, host: uri.host, detail: e.message);
    } on TimeoutException {
      throw RemoteUnreachable(reason: UnreachableReason.timeout, host: uri.host, seconds: timeout.inSeconds);
    } on http.ClientException catch (e) {
      throw RemoteUnreachable(reason: UnreachableReason.network, host: uri.host, detail: e.message);
    } on SocketException catch (e) {
      throw RemoteUnreachable(reason: UnreachableReason.network, host: uri.host, detail: e.message);
    } on HttpException catch (e) {
      throw RemoteUnreachable(reason: UnreachableReason.network, host: uri.host, detail: e.message);
    }

    final status = response.statusCode;
    _oauthScopes = _parseScopes(response.headers['x-oauth-scopes']);
    if (status >= 200 && status < 300) {
      _tokenExpiresAt = GitHubSettings.parseExpiryHeader(response.headers['github-authentication-token-expiration']);
      return response;
    }
    if (status >= 300 && status < 400) {
      throw RepositoryMoved(status, _resolveLocation(uri, response.headers['location']));
    }
    if (status == 401) {
      throw const RemoteAuthRejected(provider: RemoteProvider.github);
    }
    if (status == 502 || status == 503 || status == 504) {
      throw RemoteUnreachable(reason: UnreachableReason.busy, host: uri.host, status: status);
    }
    final message = _messageOf(response);
    final noRequestsLeft = response.headers['x-ratelimit-remaining']?.trim() == '0';
    final mentionsRateLimit = message?.toLowerCase().contains('rate limit') ?? false;
    if (status == 429 || (status == 403 && (noRequestsLeft || mentionsRateLimit))) {
      throw RemoteUnreachable(reason: UnreachableReason.rateLimited, host: uri.host);
    }
    throw GitHubApiException(status, message ?? 'HTTP $status');
  }

  /// The scopes of a classic token, null without the header. An empty header
  /// is a classic token with no scopes.
  static List<String>? _parseScopes(String? header) => header == null
      ? null
      : [
          for (final scope in header.split(','))
            if (scope.trim().isNotEmpty) scope.trim(),
        ];

  /// [location] made absolute against [request]. A value that does not
  /// parse as a URI is kept as sent rather than thrown.
  static String? _resolveLocation(Uri request, String? location) {
    if (location == null) return null;
    final target = Uri.tryParse(location);
    return target == null ? location : request.resolveUri(target).toString();
  }

  /// The `message` of an error body, or null.
  static String? _messageOf(http.Response response) {
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) {
        final message = decoded['message'];
        if (message is String && message.isNotEmpty) return message;
      }
    } on FormatException {
      // Not JSON (or not UTF-8); fall through to the status line.
    }
    return null;
  }
}
