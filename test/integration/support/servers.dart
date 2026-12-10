import 'dart:convert';
import 'dart:io';

const integrationSkip = 'Integration servers are not running. Run tool/integration/run.sh.';

/// One server started by `tool/integration/run.sh`, with its user's
/// credentials.
class IntegrationServer {
  /// The run.sh target: `gitea`, `forgejo`, `gitea-min` or `forgejo-min`.
  final String target;

  /// The vault kind that talks to it: `gitea` for Gitea and Forgejo.
  final String kind;

  /// `https://localhost:<port>`, without a trailing slash.
  final String baseUrl;
  final String username;
  final String password;

  /// A token with only `write:repository`.
  final String token;

  /// A token with only `read:repository`; null where the server has none.
  final String? readOnlyToken;

  const IntegrationServer({
    required this.target,
    required this.kind,
    required this.baseUrl,
    required this.username,
    required this.password,
    required this.token,
    this.readOnlyToken,
  });

  factory IntegrationServer.fromJson(Map<String, dynamic> json) => IntegrationServer(
    target: json['target'] as String,
    kind: json['kind'] as String,
    baseUrl: json['base_url'] as String,
    username: json['username'] as String,
    password: json['password'] as String,
    token: json['token'] as String,
    readOnlyToken: json['read_only_token'] as String?,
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

/// The servers of [kind] to declare a group of tests for. With no servers
/// running it is one placeholder named after [kind], so the tests are still
/// declared inside their skipped group and reported as skipped: a skipped
/// group with no tests in it vanishes from the output. Skipped tests never
/// run, so they never read the placeholder's empty fields.
Iterable<IntegrationServer> serversToDeclare(IntegrationServers? servers, String kind) =>
    servers?.ofKind(kind) ??
    [IntegrationServer(target: kind, kind: kind, baseUrl: '', username: '', password: '', token: '')];
