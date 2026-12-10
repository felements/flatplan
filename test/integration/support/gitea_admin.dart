import 'dart:convert';
import 'dart:math';

import 'package:flatplan/src/sync/git_host/pinned_client.dart';
import 'package:flatplan/src/sync/gitea/gitea_api.dart';
import 'package:flatplan/src/sync/gitea/gitea_remote_store.dart';
import 'package:flatplan/src/sync/gitea/gitea_settings.dart';
import 'package:http/http.dart' as http;

import 'servers.dart';

/// Acts on an integration server as its user, with basic auth: sets up
/// repositories, and changes them behind the store's back the way the web
/// UI or another client would. Trusts only the run.sh certificate.
class GiteaAdmin {
  static const _timeout = Duration(seconds: 30);
  static final _random = Random();

  final IntegrationServer server;

  /// The run.sh certificate's, which [settingsFor] pins.
  final String fingerprint;
  final PinnedClient _pinned;

  GiteaAdmin(this.server, this.fingerprint)
    : _pinned = buildPinnedClient(host: Uri.parse(server.baseUrl).host, certFingerprint: fingerprint);

  String get _owner => server.username;

  /// A new private, empty repository; a unique `it-…` name when [name] is
  /// null.
  Future<RepoSummary> createRepo({String? name}) async {
    final json = await _send('POST', '/user/repos', {'name': name ?? _uniqueName(), 'private': true});
    return RepoSummary.fromJson(json as Map<String, dynamic>);
  }

  Future<void> renameRepo(String repo, String newName) async {
    await _send('PATCH', _repoPath(repo), {'name': newName});
  }

  /// Creates or replaces [path] on the default branch in one commit.
  Future<void> putFile(String repo, String path, String content) async {
    final sha = await _fileSha(repo, path);
    await _send(sha == null ? 'POST' : 'PUT', '${_repoPath(repo)}/contents/${_encodePath(path)}', {
      'message': 'Change $path outside FlatPlan',
      'content': base64.encode(utf8.encode(content)),
      'sha': ?sha,
    });
  }

  /// The commit [branch] points at; null before the first commit.
  Future<String?> headCommit(String repo, String branch) async {
    final json = await _send('GET', '${_repoPath(repo)}/branches/${_encodePath(branch)}', null, allowNotFound: true);
    if (json == null) return null;
    return ((json as Map<String, dynamic>)['commit'] as Map<String, dynamic>)['id'] as String;
  }

  /// A pinned client authenticated with [token], [IntegrationServer.token]
  /// by default. Shares this admin's connection, so [close] closes it too.
  GiteaApi api({String? token}) => GiteaApi(
    client: _pinned.client,
    baseUrl: server.baseUrl,
    token: token ?? server.token,
    takeRejectedCertificate: _pinned.takeRejected,
  );

  /// The settings a vault on [folder] of [branch] in [repo] would store,
  /// with the run.sh certificate pinned.
  GiteaSettings settingsFor(RepoSummary repo, {String folder = 'budget', String branch = 'main'}) => GiteaSettings(
    baseUrl: server.baseUrl,
    owner: repo.owner,
    repo: repo.name,
    repoId: repo.id,
    branch: branch,
    folder: folder,
    certFingerprint: fingerprint,
  );

  /// The store such a vault syncs through, with [IntegrationServer.token].
  /// Shares this admin's connection, so [close] closes it too.
  GiteaRemoteStore store(RepoSummary repo, {String folder = 'budget', String branch = 'main'}) =>
      GiteaRemoteStore(api: api(), settings: settingsFor(repo, folder: folder, branch: branch));

  void close() => _pinned.close();

  /// Null when there is no file at [path]. In an empty repository Gitea
  /// answers 404, but Forgejo and Gitea 1.20 answer `200 []`.
  Future<String?> _fileSha(String repo, String path) async {
    final json = await _send('GET', '${_repoPath(repo)}/contents/${_encodePath(path)}', null, allowNotFound: true);
    return json is Map<String, dynamic> ? json['sha'] as String : null;
  }

  String _repoPath(String repo) => '/repos/${Uri.encodeComponent(_owner)}/${Uri.encodeComponent(repo)}';

  static String _encodePath(String path) => path.split('/').map(Uri.encodeComponent).join('/');

  static String _uniqueName() =>
      'it-${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}-${_random.nextInt(1 << 32).toRadixString(36)}';

  /// The decoded JSON answer; null for a 404 when [allowNotFound]. Any
  /// other non-2xx answer throws, naming the request.
  Future<Object?> _send(String method, String path, Map<String, Object?>? body, {bool allowNotFound = false}) async {
    final credentials = base64.encode(utf8.encode('${server.username}:${server.password}'));
    final request = http.Request(method, Uri.parse('${server.baseUrl}/api/v1$path'))
      ..followRedirects = false
      ..headers['Authorization'] = 'Basic $credentials'
      ..headers['Accept'] = 'application/json';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    final response = await Future(
      () async => http.Response.fromStream(await _pinned.client.send(request)),
    ).timeout(_timeout);
    if (allowNotFound && response.statusCode == 404) return null;
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError('${server.target}: $method $path answered ${response.statusCode}: ${response.body}');
    }
    return response.body.isEmpty ? null : jsonDecode(response.body);
  }
}
