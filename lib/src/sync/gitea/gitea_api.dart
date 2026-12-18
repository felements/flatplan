import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../remote_store.dart';

/// A non-2xx answer other than 401 and the "come back later" statuses.
class GiteaApiException implements Exception {
  final int status;
  final String message;

  const GiteaApiException(this.status, this.message);

  @override
  String toString() => message;
}

/// Any 3xx answer. Redirects are never followed: a GET would silently read
/// a renamed repository and a POST would fail with no explanation.
class RepositoryMoved extends GiteaApiException {
  /// The `Location` header resolved against the request's URL (Gitea sends
  /// a rename's new path without scheme and host); null when absent.
  final String? location;

  RepositoryMoved(int status, this.location)
    : super(
        status,
        location == null
            ? 'The server answered HTTP $status without saying where to.'
            : 'The server redirects to $location.',
      );
}

/// The vault's repository is no longer the one it was created with (it was
/// renamed, or another repository now lives at its path). Only a new vault
/// fixes this, so it needs the user's attention.
class RepositoryChanged extends GiteaApiException implements RemoteNeedsAttention {
  const RepositoryChanged(super.status, super.message);
}

class RepoSummary {
  final int id;
  final String name;
  final String fullName;
  final String defaultBranch;
  final bool empty;
  final bool canPush;
  final bool archived;

  const RepoSummary({
    required this.id,
    required this.name,
    required this.fullName,
    required this.defaultBranch,
    required this.empty,
    required this.canPush,
    required this.archived,
  });

  String get owner => fullName.split('/').first;

  factory RepoSummary.fromJson(Map<String, dynamic> json) => RepoSummary(
    id: json['id'] as int,
    name: json['name'] as String,
    fullName: json['full_name'] as String,
    defaultBranch: json['default_branch'] as String? ?? 'main',
    empty: json['empty'] as bool? ?? false,
    canPush: (json['permissions'] as Map<String, dynamic>?)?['push'] as bool? ?? false,
    archived: json['archived'] as bool? ?? false,
  );
}

class ContentEntry {
  final String name;
  final String path;
  final String sha;

  /// `file`, `dir`, `symlink` or `submodule`.
  final String type;

  const ContentEntry({required this.name, required this.path, required this.sha, required this.type});

  bool get isFile => type == 'file';

  factory ContentEntry.fromJson(Map<String, dynamic> json) => ContentEntry(
    name: json['name'] as String,
    path: json['path'] as String,
    sha: json['sha'] as String,
    type: json['type'] as String,
  );
}

class RepoFile {
  final String content;

  /// The git blob SHA of [content].
  final String sha;

  const RepoFile({required this.content, required this.sha});
}

/// One file operation of a commit.
class FileChange {
  /// `create`, `update` or `delete`.
  final String operation;
  final String path;

  /// Plain text; sent as base64 of its UTF-8 bytes. Null for a delete.
  final String? content;

  /// The current blob SHA, for an update or a delete.
  final String? sha;

  const FileChange({required this.operation, required this.path, this.content, this.sha});

  Map<String, dynamic> toJson() => {
    'operation': operation,
    'path': path,
    if (content != null) 'content': base64.encode(utf8.encode(content!)),
    if (sha != null) 'sha': sha,
  };
}

enum WriteAccess { granted, denied, unknown }

/// Thin typed client over the Gitea / Forgejo REST API v1. A request that
/// fails, or answers what cannot be parsed, throws [RemoteUnreachable],
/// [RemoteAuthRejected], [CertificateRejected] or [GiteaApiException].
/// Misuse is not mapped: [changeFiles] throws [ArgumentError] for an empty
/// list without sending anything, and a [baseUrl] that
/// `GiteaSettings.normalizeBaseUrl` did not produce can fail before any
/// request goes out, with the URI parser's [FormatException] or the HTTP
/// client's [ArgumentError].
class GiteaApi {
  static const _pageSize = 50;

  /// [branches] reads no more pages than this, so a server that never
  /// answers an empty page cannot keep the picker waiting.
  static const _maxBranchPages = 100;

  final http.Client client;
  final String baseUrl;
  final String token;
  final Duration timeout;

  /// Set by the pinned client: returns and clears the certificate it just
  /// rejected, so a handshake failure can be reported as an offer to trust.
  final CertificateRejected? Function()? takeRejectedCertificate;

  GiteaApi({
    required this.client,
    required this.baseUrl,
    required this.token,
    this.timeout = const Duration(seconds: 30),
    this.takeRejectedCertificate,
  });

  Future<String> version() async =>
      _getJson('/version', (json) => (json as Map<String, dynamic>)['version'] as String);

  /// Repositories the token can push to, newest activity first. An empty
  /// [query] asks only for private ones: on a public server the unfiltered
  /// list is mostly other people's repositories.
  Future<List<RepoSummary>> searchRepos(String query) async {
    final params = {'q': query, 'limit': '$_pageSize', 'sort': 'updated', 'order': 'desc'};
    final found = [
      ...await _search({...params, 'is_private': 'true'}),
      if (query.isNotEmpty) ...await _search(params),
    ];
    final seen = <int>{};
    return [
      for (final repo in found)
        if (seen.add(repo.id) && repo.canPush && !repo.archived) repo,
    ];
  }

  Future<List<RepoSummary>> _search(Map<String, String> query) => _getJson(
    '/repos/search',
    (json) => [
      for (final r in (json as Map<String, dynamic>)['data'] as List) RepoSummary.fromJson(r as Map<String, dynamic>),
    ],
    query,
  );

  Future<RepoSummary> repo(String owner, String repo) async =>
      _getJson(_repoPath(owner, repo), (json) => RepoSummary.fromJson(json as Map<String, dynamic>));

  Future<RepoSummary> repoById(int id) async =>
      _getJson('/repositories/$id', (json) => RepoSummary.fromJson(json as Map<String, dynamic>));

  /// Every branch name, once each. An empty repository answers `null` on
  /// Gitea 28 and both 1.20 releases and `[]` on Forgejo 16; either means
  /// none. Pages are read until one comes back empty: a server whose
  /// `[api] MAX_RESPONSE_ITEMS` is below the 50 asked for shortens every
  /// page, so a short page is not the last one.
  Future<List<String>> branches(String owner, String repo) async {
    final names = <String>{};
    for (var page = 1; page <= _maxBranchPages; page++) {
      final batch = await _getJson(
        '${_repoPath(owner, repo)}/branches',
        (json) => [
          for (final b in (json as List?) ?? const []) (b as Map<String, dynamic>)['name'] as String,
        ],
        {'page': '$page', 'limit': '$_pageSize'},
      );
      if (batch.isEmpty) break;
      names.addAll(batch);
    }
    return names.toList();
  }

  Future<bool> branchExists(String owner, String repo, String branch) async {
    try {
      await _send('GET', '${_repoPath(owner, repo)}/branches/${_encodePath(branch)}');
      return true;
    } on GiteaApiException catch (e) {
      if (e.status == 404) return false;
      rethrow;
    }
  }

  /// The entries of the folder at [path]; an empty [path] is the root.
  Future<List<ContentEntry>> list(String owner, String repo, String ref, String path) async {
    final response = await _send('GET', _contentsPath(owner, repo, path), query: {'ref': ref});
    return _parseJson(response, (json) {
      if (json is Map) {
        throw GiteaApiException(response.statusCode, "'$path' is a file, not a folder.");
      }
      return [for (final e in json as List) ContentEntry.fromJson(e as Map<String, dynamic>)];
    });
  }

  Future<RepoFile> readFile(String owner, String repo, String ref, String path) async => _getJson(
    _contentsPath(owner, repo, path),
    (json) {
      final body = json as Map<String, dynamic>;
      final encoded = (body['content'] as String).replaceAll(RegExp(r'\s'), '');
      return RepoFile(content: utf8.decode(base64.decode(encoded)), sha: body['sha'] as String);
    },
    {'ref': ref},
  );

  /// One atomic commit of [files] on [branch]. An empty [files] is refused
  /// without a request: both servers would make an empty commit.
  Future<void> changeFiles(
    String owner,
    String repo,
    String branch,
    String message,
    List<FileChange> files,
  ) async {
    if (files.isEmpty) {
      throw ArgumentError.value(files, 'files', 'must not be empty: the server would make an empty commit');
    }
    await _send('POST', '${_repoPath(owner, repo)}/contents', jsonBody: {
      'branch': branch,
      'message': message,
      'files': [for (final f in files) f.toJson()],
    });
  }

  /// Sends a commit request with no `files` key, which never makes a
  /// commit: a token that may write fails validation (422), one that may
  /// only read is refused first (403).
  Future<WriteAccess> probeWriteAccess(String owner, String repo, String branch) async {
    try {
      await _send('POST', '${_repoPath(owner, repo)}/contents', jsonBody: {
        'branch': branch,
        'message': 'FlatPlan write check',
      });
      return WriteAccess.granted;
    } on GiteaApiException catch (e) {
      return switch (e.status) {
        422 => WriteAccess.granted,
        403 => WriteAccess.denied,
        _ => WriteAccess.unknown,
      };
    }
  }

  static String _repoPath(String owner, String repo) =>
      '/repos/${Uri.encodeComponent(owner)}/${Uri.encodeComponent(repo)}';

  static String _contentsPath(String owner, String repo, String path) =>
      path.isEmpty ? '${_repoPath(owner, repo)}/contents' : '${_repoPath(owner, repo)}/contents/${_encodePath(path)}';

  /// Encodes each segment on its own and keeps the slashes literal.
  static String _encodePath(String path) => path.split('/').map(Uri.encodeComponent).join('/');

  Future<T> _getJson<T>(String path, T Function(Object? json) parse, [Map<String, String>? query]) async =>
      _parseJson(await _send('GET', path, query: query), parse);

  /// Decodes and parses a 2xx response's body, mapping a malformed body
  /// (not JSON, or JSON of the wrong shape, or bad base64 or UTF-8) to
  /// [GiteaApiException] instead of letting [FormatException]/[TypeError]
  /// escape [GiteaApi].
  static T _parseJson<T>(http.Response response, T Function(Object? json) parse) {
    try {
      return parse(jsonDecode(utf8.decode(response.bodyBytes)));
    } on FormatException catch (e) {
      throw GiteaApiException(response.statusCode, 'Unexpected answer from the server: ${e.message}');
    } on TypeError catch (e) {
      throw GiteaApiException(response.statusCode, 'Unexpected answer from the server: $e');
    }
  }

  Uri _uri(String path, Map<String, String>? query) {
    final uri = Uri.parse('$baseUrl/api/v1$path');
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
      ..headers['Authorization'] = 'token $token'
      ..headers['Accept'] = 'application/json';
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
      final rejected = takeRejectedCertificate?.call();
      if (rejected != null) throw rejected;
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
    if (status >= 200 && status < 300) return response;
    if (status >= 300 && status < 400) {
      throw RepositoryMoved(status, _resolveLocation(uri, response.headers['location']));
    }
    if (status == 401) {
      throw const RemoteAuthRejected(provider: RemoteProvider.gitea);
    }
    if (status == 429 || status == 502 || status == 503 || status == 504) {
      throw RemoteUnreachable(reason: UnreachableReason.busy, host: uri.host, status: status);
    }
    throw GiteaApiException(status, _messageOf(response));
  }

  /// [location] made absolute against [request]. A value that does not
  /// parse as a URI is kept as sent rather than thrown.
  static String? _resolveLocation(Uri request, String? location) {
    if (location == null) return null;
    final target = Uri.tryParse(location);
    return target == null ? location : request.resolveUri(target).toString();
  }

  /// `message`, then `: <errors[0]>` when `errors` adds something: Forgejo
  /// sometimes puts a generic word in `message` and the details in
  /// `errors`. Falls back to the status line.
  static String _messageOf(http.Response response) {
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) {
        final message = _text(decoded['message']);
        final errors = decoded['errors'];
        final detail = errors is List && errors.isNotEmpty ? _text(errors.first) : null;
        if (message != null && detail != null && detail != message) return '$message: $detail';
        if (message != null) return message;
        if (detail != null) return detail;
      }
    } on FormatException {
      // Not JSON (or not UTF-8); fall through to the status line.
    }
    return 'HTTP ${response.statusCode}';
  }

  static String? _text(Object? value) {
    final text = value?.toString();
    return text == null || text.isEmpty ? null : text;
  }
}
