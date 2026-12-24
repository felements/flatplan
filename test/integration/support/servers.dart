import 'dart:convert';
import 'dart:io';

const integrationSkip = 'Integration servers are not running. Run tool/integration/run.sh.';

/// One server started by `tool/integration/run.sh`, with its user's
/// credentials.
class IntegrationServer {
  /// The run.sh target: `gitea`, `forgejo`, `gitea-min`, `forgejo-min`,
  /// `gitlab`, `nextcloud` or `apache`.
  final String target;

  /// The vault kind that talks to it: `gitea` for Gitea and Forgejo,
  /// `gitlab` for GitLab, `webdav` for Nextcloud and Apache.
  final String kind;

  /// `https://localhost:<port>`, without a trailing slash. On a WebDAV
  /// server, the user's WebDAV root, such as
  /// `https://localhost:9543/remote.php/dav/files/flat`.
  final String baseUrl;
  final String username;
  final String password;

  /// A token with only `write:repository` on Gitea and Forgejo; on GitLab,
  /// a personal access token with the `api` scope; empty on a WebDAV
  /// server, where [password] is what the vault stores (an app password on
  /// Nextcloud).
  final String token;

  /// A token with only `read:repository`; null where the server has none,
  /// as on GitLab.
  final String? readOnlyToken;

  /// An account that may only read, where the server has one (Apache).
  final String? readOnlyUsername;
  final String? readOnlyPassword;

  /// Another user, whose files [username] must not reach (Nextcloud).
  final String? otherUsername;

  const IntegrationServer({
    required this.target,
    required this.kind,
    required this.baseUrl,
    required this.username,
    required this.password,
    required this.token,
    this.readOnlyToken,
    this.readOnlyUsername,
    this.readOnlyPassword,
    this.otherUsername,
  });

  factory IntegrationServer.fromJson(Map<String, dynamic> json) => IntegrationServer(
    target: json['target'] as String,
    kind: json['kind'] as String,
    baseUrl: json['base_url'] as String,
    username: json['username'] as String,
    password: json['password'] as String,
    token: json['token'] as String,
    readOnlyToken: json['read_only_token'] as String?,
    readOnlyUsername: json['read_only_username'] as String?,
    readOnlyPassword: json['read_only_password'] as String?,
    otherUsername: json['other_username'] as String?,
  );
}

/// The connection file run.sh writes, named by [environmentVariable].
class IntegrationServers {
  static const environmentVariable = 'FLATPLAN_INTEGRATION_SERVERS';

  /// SHA-256 of the certificate every server presents, as
  /// `certificateFingerprint` formats it.
  final String fingerprint;
  final List<IntegrationServer> servers;

  const IntegrationServers({required this.fingerprint, required this.servers});

  /// Null when the variable is unset or the file is missing.
  static IntegrationServers? load() {
    final path = Platform.environment[environmentVariable];
    if (path == null || path.isEmpty) return null;
    final file = File(path);
    if (!file.existsSync()) return null;
    final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    return IntegrationServers(
      fingerprint: json['fingerprint'] as String,
      servers: [
        for (final server in json['servers'] as List) IntegrationServer.fromJson(server as Map<String, dynamic>),
      ],
    );
  }

  Iterable<IntegrationServer> ofKind(String kind) => servers.where((s) => s.kind == kind);
}

/// Why the tests for servers of [kind] are skipped in this run; null when
/// the run has one. With a servers file but no server of [kind], it names
/// the run.sh target of the same name, `gitea`, `gitlab` or `webdav`, which
/// starts one.
String? skipReason(IntegrationServers? servers, String kind) {
  if (servers == null) return integrationSkip;
  if (servers.ofKind(kind).isEmpty) return 'No $kind server in this run. Run tool/integration/run.sh $kind.';
  return null;
}

/// The servers of [kind] to declare a group of tests for. When the run has
/// none -- no servers file at all, or a run of other targets only -- it is
/// one placeholder named after [kind]. The tests are then still declared,
/// inside a group skipped with [skipReason], and reported as skipped: a
/// skipped group with no tests in it vanishes from the output. Skipped
/// tests never run, so they never read the placeholder's empty fields.
Iterable<IntegrationServer> serversToDeclare(IntegrationServers? servers, String kind) {
  final found = servers?.ofKind(kind).toList() ?? const [];
  if (found.isNotEmpty) return found;
  return [IntegrationServer(target: kind, kind: kind, baseUrl: '', username: '', password: '', token: '')];
}
