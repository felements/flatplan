import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../git_host/git_host_exchange.dart';
import '../http/redirect_location.dart';
import '../remote_store.dart';

class ProjectSummary {
  final int id;
  final String name;
  final String pathWithNamespace;
  final String defaultBranch;
  final bool emptyRepo;

  /// Null when the project has no avatar. Only its presence matters: the
  /// image itself comes from [GitLabApi.projectAvatar], which the token
  /// can read where a plain upload url may need a browser session.
  final String? avatarUrl;

  const ProjectSummary({
    required this.id,
    required this.name,
    required this.pathWithNamespace,
    required this.defaultBranch,
    required this.emptyRepo,
    this.avatarUrl,
  });

  factory ProjectSummary.fromJson(Map<String, dynamic> json) => ProjectSummary(
    id: json['id'] as int,
    name: json['name'] as String,
    pathWithNamespace: json['path_with_namespace'] as String,
    defaultBranch: json['default_branch'] as String? ?? 'main',
    emptyRepo: json['empty_repo'] as bool? ?? false,
    avatarUrl: json['avatar_url'] as String?,
  );
}

class TreeEntry {
  final String id;
  final String name;
  final String type;
  final String path;

  const TreeEntry({required this.id, required this.name, required this.type, required this.path});

  bool get isBlob => type == 'blob';

  factory TreeEntry.fromJson(Map<String, dynamic> json) => TreeEntry(
    id: json['id'] as String,
    name: json['name'] as String,
    type: json['type'] as String,
    path: json['path'] as String,
  );
}

class RawFile {
  final String content;
  final String blobId;

  const RawFile({required this.content, required this.blobId});
}

class CommitAction {
  final String action; // create | update | delete
  final String filePath;
  final String? content;

  const CommitAction({required this.action, required this.filePath, this.content});

  Map<String, dynamic> toJson() => {
    'action': action,
    'file_path': filePath,
    if (content != null) 'content': content,
  };
}

class TokenInfo {
  final List<String> scopes;

  /// True for a fine-grained token, which reports `granular_scopes`
  /// instead of `scopes`.
  final bool isFineGrained;

  /// `expires_at` as a date; null when the token never expires or the
  /// field is absent.
  final DateTime? expiresAt;

  const TokenInfo({
    required this.scopes,
    required this.isFineGrained,
    this.expiresAt,
  });
}

/// Thin typed client over the GitLab REST API v4. Every method throws
/// [RemoteUnreachable], [RemoteAuthRejected], [CertificateRejected],
/// [RemoteRedirected] (a 3xx that is not followed, see [maxRedirects]),
/// [RemoteRequestFailed] (any other non-2xx answer but 401 and the "come back
/// later" statuses), [RemoteUnexpectedAnswer] (a body that cannot be read) or
/// [RemoteBlobIdMissing]; nothing else escapes.
class GitLabApi {
  /// The most an avatar may hold: 1 MiB, where GitLab takes 200 KiB. The
  /// project picker loads one for every project it lists, all at once.
  static const maxAvatarBytes = 1024 * 1024;

  /// The last page [tree] follows a listing to: a million files. A host that
  /// names ever another page, each nearly empty, would hardly ever reach the
  /// limit in bytes.
  static const maxTreePages = 10000;

  /// The most redirects one GET follows, as many as `dart:io` would. It
  /// follows them only on the origin of [baseUrl], where GitLab points for a
  /// project that moved: [token] is never sent anywhere else.
  static const maxRedirects = 5;

  final http.Client client;
  final String baseUrl;
  final String token;
  final Duration timeout;

  final GitAnswerLimits limits;

  /// Set by the pinned client: returns and clears the certificate it just
  /// rejected, so a handshake failure can be reported as an offer to trust.
  final CertificateRejected? Function()? takeRejectedCertificate;

  GitLabApi({
    required this.client,
    required this.baseUrl,
    required this.token,
    this.timeout = const Duration(seconds: 30),
    this.limits = const GitAnswerLimits(),
    this.takeRejectedCertificate,
  });

  Future<List<ProjectSummary>> searchProjects(String query) async => _getJson(
    '/projects',
    (json) => [for (final p in json as List) ProjectSummary.fromJson(p as Map<String, dynamic>)],
    {
      'membership': 'true',
      'min_access_level': '30',
      'simple': 'true',
      'search_namespaces': 'true',
      'order_by': 'last_activity_at',
      'per_page': '50',
      'search': query,
    },
  );

  Future<ProjectSummary> projectByPath(String path) async => _getJson(
    '/projects/${Uri.encodeComponent(path)}',
    (json) => ProjectSummary.fromJson(json as Map<String, dynamic>),
  );

  Future<ProjectSummary> project(int id) async =>
      _getJson('/projects/$id', (json) => ProjectSummary.fromJson(json as Map<String, dynamic>));

  /// The project's avatar image, or null when it has none.
  Future<Uint8List?> projectAvatar(int id) async {
    try {
      final response = await _send(
        'GET',
        '/projects/$id/avatar',
        accept: 'image/*',
        maxBytes: maxAvatarBytes,
      );
      return response.bodyBytes;
    } on RemoteRequestFailed catch (e) {
      if (e.status == 404) return null;
      rethrow;
    }
  }

  Future<List<String>> branches(int id) async => _getJson(
    '/projects/$id/repository/branches',
    (json) => [for (final b in json as List) (b as Map<String, dynamic>)['name'] as String],
    {'per_page': '100'},
  );

  Future<bool> branchExists(int id, String name) async {
    try {
      await _send('GET', '/projects/$id/repository/branches/${Uri.encodeComponent(name)}');
      return true;
    } on RemoteRequestFailed catch (e) {
      if (e.status == 404) return false;
      rethrow;
    }
  }

  Future<List<TreeEntry>> tree(int id, String ref, String path) async {
    final entries = <TreeEntry>[];
    final size = ListingSize(RemoteProvider.gitlab, limits.listing);
    var page = 1;
    while (true) {
      final response = await _send('GET', '/projects/$id/repository/tree', query: {
        'ref': ref,
        'path': path,
        'per_page': '100',
        'page': '$page',
      });
      size.add(response);
      entries.addAll(
        _parseJson(
          response,
          (json) => [for (final e in json as List) TreeEntry.fromJson(e as Map<String, dynamic>)],
        ),
      );
      final next = response.headers['x-next-page'];
      if (next == null || next.isEmpty) return entries;
      // A page that leads nowhere is an error, never the end of the
      // listing: a file missing from it reads as deleted.
      final parsed = int.tryParse(next);
      if (parsed == null || parsed <= page || parsed > maxTreePages) {
        throw RemoteUnexpectedAnswer(
          provider: RemoteProvider.gitlab,
          detail: 'X-Next-Page: $next after page $page',
        );
      }
      page = parsed;
    }
  }

  Future<RawFile> rawFile(int id, String ref, String path) async {
    final response = await _send(
      'GET',
      '/projects/$id/repository/files/${Uri.encodeComponent(path)}/raw',
      query: {'ref': ref},
      maxBytes: limits.file,
      file: path,
    );
    final blobId = response.headers['x-gitlab-blob-id'];
    if (blobId == null) throw RemoteBlobIdMissing(path: path);
    return RawFile(content: utf8.decode(response.bodyBytes), blobId: blobId);
  }

  Future<String> commit(int id, String branch, String message, List<CommitAction> actions) async => _postJson(
    '/projects/$id/repository/commits',
    {
      'branch': branch,
      'commit_message': message,
      'actions': [for (final a in actions) a.toJson()],
    },
    (json) => (json as Map<String, dynamic>)['id'] as String,
  );

  Future<TokenInfo> tokenInfo() async => _getJson('/personal_access_tokens/self', (json) {
    final body = json as Map<String, dynamic>;
    return TokenInfo(
      scopes: ((body['scopes'] as List?) ?? const []).cast<String>().toList(),
      isFineGrained: body['granular_scopes'] != null,
      expiresAt: body['expires_at'] is String
          ? DateTime.tryParse(body['expires_at'] as String)
          : null,
    );
  });

  Future<T> _getJson<T>(String path, T Function(Object? json) parse, [Map<String, String>? query]) async =>
      _parseJson(await _send('GET', path, query: query), parse);

  Future<T> _postJson<T>(String path, Map<String, dynamic> body, T Function(Object? json) parse) async =>
      _parseJson(await _send('POST', path, jsonBody: body), parse);

  /// Decodes and parses a 2xx response's body, mapping a malformed body
  /// (not JSON, or JSON of the wrong shape) to [RemoteUnexpectedAnswer]
  /// instead of letting [FormatException]/[TypeError] escape [GitLabApi].
  static T _parseJson<T>(http.Response response, T Function(Object? json) parse) {
    try {
      return parse(jsonDecode(response.body));
    } on FormatException catch (e) {
      throw RemoteUnexpectedAnswer(provider: RemoteProvider.gitlab, detail: e.message);
    } on TypeError catch (e) {
      throw RemoteUnexpectedAnswer(provider: RemoteProvider.gitlab, detail: '$e');
    }
  }

  /// The redirects a GET may follow, the same as in `dart:io`.
  static const _followed = {301, 302, 303, 307, 308};

  Uri _uri(String path, Map<String, String>? query) =>
      Uri.parse('$baseUrl/api/v4$path').replace(queryParameters: query);

  Future<http.Response> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? jsonBody,
    String accept = 'application/json',
    int? maxBytes,
    String? file,
  }) async {
    final uri = _uri(path, query);
    final response = await _exchange(
      method,
      uri,
      jsonBody: jsonBody,
      accept: accept,
      maxBytes: maxBytes ?? limits.answer,
      file: file,
    );

    final status = response.statusCode;
    if (status >= 200 && status < 300) return response;
    if (status == 401) {
      final reason = _authReasonOf(response);
      throw RemoteAuthRejected(provider: RemoteProvider.gitlab, reason: reason);
    }
    if (status == 429 || status == 502 || status == 503 || status == 504) {
      throw RemoteUnreachable(reason: UnreachableReason.busy, host: uri.host, status: status);
    }
    throw RemoteRequestFailed(provider: RemoteProvider.gitlab, status: status, detail: _messageOf(response));
  }

  /// The answer to a request, after the redirects a GET may follow (see
  /// [maxRedirects]), all within [timeout]. Any other redirect is a
  /// [RemoteRedirected].
  Future<http.Response> _exchange(
    String method,
    Uri uri, {
    required Map<String, dynamic>? jsonBody,
    required String accept,
    required int maxBytes,
    required String? file,
  }) async {
    final clock = Stopwatch()..start();
    var at = uri;
    for (var redirects = 0; ; redirects++) {
      final response = await gitHostExchange(
        client,
        method,
        at,
        provider: RemoteProvider.gitlab,
        headers: {'PRIVATE-TOKEN': token, 'Accept': accept},
        jsonBody: jsonBody,
        timeout: timeout,
        spent: clock.elapsed,
        maxBytes: maxBytes,
        file: file,
        takeRejectedCertificate: takeRejectedCertificate,
      );
      final status = response.statusCode;
      if (status < 300 || status >= 400) return response;

      final location = resolveLocation(at, response.headers['location']);
      final target = location == null ? null : Uri.tryParse(location);
      final follow =
          method == 'GET' &&
          _followed.contains(status) &&
          redirects < maxRedirects &&
          target != null &&
          isSameOrigin(uri, target);
      if (!follow) {
        throw RemoteRedirected(provider: RemoteProvider.gitlab, status: status, location: location);
      }
      at = target;
    }
  }

  /// The first sentence of GitLab's `error_description` on a 401, e.g.
  /// "Token is expired" or "Token was revoked". Null when absent.
  static String? _authReasonOf(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) return null;
      final description = decoded['error_description'];
      if (description is! String || description.isEmpty) return null;
      return description.split('.').first.trim();
    } on FormatException {
      return null;
    }
  }

  /// GitLab's own message for an error answer, or null when the body says
  /// none (the view then shows the status).
  static String? _messageOf(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        final message = decoded['message'] ?? decoded['error'];
        if (message is String) return message;
        if (message != null) return message.toString();
      }
    } on FormatException {
      // Not JSON; no message.
    }
    return null;
  }
}
