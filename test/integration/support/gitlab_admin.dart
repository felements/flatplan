import 'dart:convert';
import 'dart:math';

import 'package:flatplan/src/sync/http/pinned_client.dart';
import 'package:flatplan/src/sync/gitlab/gitlab_api.dart';
import 'package:flatplan/src/sync/gitlab/gitlab_remote_store.dart';
import 'package:flatplan/src/sync/gitlab/gitlab_settings.dart';
import 'package:http/http.dart' as http;

import 'servers.dart';

/// Acts on the GitLab integration server as `root`, with its token: sets up
/// projects, and changes them behind the store's back the way the web UI or
/// another client would. Trusts only the run.sh certificate.
class GitLabAdmin {
  static const _timeout = Duration(seconds: 30);

  /// The branch [putFile] commits to, and the one every test uses.
  static const _branch = 'main';
  static final _random = Random();

  final IntegrationServer server;

  /// The run.sh certificate's, which [settingsFor] pins.
  final String fingerprint;
  final PinnedClient _pinned;

  GitLabAdmin(this.server, this.fingerprint)
    : _pinned = buildPinnedClient(host: Uri.parse(server.baseUrl).host, certFingerprint: fingerprint);

  /// A new private, empty project in root's namespace; a unique `it-…`
  /// name when [name] is null.
  Future<ProjectSummary> createProject({String? name}) async {
    final json = await _send('POST', '/projects', {
      'name': name ?? _uniqueName(),
      'visibility': 'private',
      'initialize_with_readme': false,
    });
    return ProjectSummary.fromJson(json as Map<String, dynamic>);
  }

  /// Moves [project] to a new path, as renaming it on the web does. GitLab
  /// then answers a GET at the old path with a redirect.
  Future<ProjectSummary> renameProject(ProjectSummary project) async {
    final json = await _send('PUT', '/projects/${project.id}', {'path': _uniqueName()});
    return ProjectSummary.fromJson(json as Map<String, dynamic>);
  }

  /// Creates or replaces [path] on `main` in one commit, creating the
  /// branch in an empty project.
  Future<void> putFile(int projectId, String path, String content) async {
    final file = '/projects/$projectId/repository/files/${Uri.encodeComponent(path)}';
    final exists = await _send('GET', file, null, query: {'ref': _branch}, allowNotFound: true) != null;
    await _send(exists ? 'PUT' : 'POST', file, {
      'branch': _branch,
      'commit_message': 'Change $path outside FlatPlan',
      'content': content,
    });
  }

  /// The commit [branch] points at; null before the first commit.
  Future<String?> headCommit(int projectId, String branch) async {
    final json = await _send(
      'GET',
      '/projects/$projectId/repository/branches/${Uri.encodeComponent(branch)}',
      null,
      allowNotFound: true,
    );
    if (json == null) return null;
    return ((json as Map<String, dynamic>)['commit'] as Map<String, dynamic>)['id'] as String;
  }

  /// A pinned client authenticated with [token], [IntegrationServer.token]
  /// by default. Shares this admin's connection, so [close] closes it too.
  GitLabApi api({String? token}) => GitLabApi(
    client: _pinned.client,
    baseUrl: server.baseUrl,
    token: token ?? server.token,
    takeRejectedCertificate: _pinned.takeRejected,
  );

  /// The settings a vault on [folder] of [branch] in [project] would store,
  /// with the run.sh certificate pinned.
  GitLabSettings settingsFor(ProjectSummary project, {String folder = 'budget', String branch = _branch}) =>
      GitLabSettings(
        baseUrl: server.baseUrl,
        projectId: project.id,
        projectPath: project.pathWithNamespace,
        branch: branch,
        folder: folder,
        certFingerprint: fingerprint,
      );

  /// The store such a vault syncs through, with [IntegrationServer.token].
  /// Shares this admin's connection, so [close] closes it too.
  GitLabRemoteStore store(ProjectSummary project, {String folder = 'budget', String branch = _branch}) =>
      GitLabRemoteStore(api: api(), settings: settingsFor(project, folder: folder, branch: branch));

  void close() => _pinned.close();

  static String _uniqueName() =>
      'it-${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}-${_random.nextInt(1 << 32).toRadixString(36)}';

  /// The decoded JSON answer; null for a 404 when [allowNotFound]. Any
  /// other non-2xx answer throws, naming the request.
  Future<Object?> _send(
    String method,
    String path,
    Map<String, Object?>? body, {
    Map<String, String>? query,
    bool allowNotFound = false,
  }) async {
    final request = http.Request(method, Uri.parse('${server.baseUrl}/api/v4$path').replace(queryParameters: query))
      ..followRedirects = false
      ..headers['PRIVATE-TOKEN'] = server.token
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
