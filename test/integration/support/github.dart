import 'dart:io';

/// The github.com repository and tokens the `github` target of
/// `tool/integration/run.sh` tests with, read from the env file
/// [environmentVariable] names. The tokens are secrets: nothing here prints
/// them, and no test may either.
class GitHubIntegration {
  static const environmentVariable = 'FLATPLAN_GITHUB_ENV';

  static const _repoKey = 'FLATPLAN_GITHUB_REPO';
  static const _tokenKey = 'FLATPLAN_GITHUB_TOKEN';
  static const _readOnlyTokenKey = 'FLATPLAN_GITHUB_READONLY_TOKEN';
  static const _adminTokenKey = 'FLATPLAN_GITHUB_ADMIN_TOKEN';

  /// The probe repository, from `FLATPLAN_GITHUB_REPO` (`owner/repo`). The
  /// tests write only to `it-…` branches of it, never to `main`.
  final String owner;
  final String repo;

  /// `FLATPLAN_GITHUB_TOKEN`: fine-grained, Contents: Read and write, limited
  /// to the probe repository.
  final String token;

  /// `FLATPLAN_GITHUB_READONLY_TOKEN`: fine-grained, Contents: Read-only.
  final String readOnlyToken;

  /// `FLATPLAN_GITHUB_ADMIN_TOKEN`, optional: a classic token with `repo` and
  /// `delete_repo`, for the tests that make their own repositories.
  final String? adminToken;

  const GitHubIntegration({
    required this.owner,
    required this.repo,
    required this.token,
    required this.readOnlyToken,
    this.adminToken,
  });

  /// Null when the variable is unset or the file is missing. A file without
  /// a required key throws, naming the key and never a value.
  static GitHubIntegration? load() {
    final path = Platform.environment[environmentVariable];
    if (path == null || path.isEmpty) return null;
    final file = File(path);
    if (!file.existsSync()) return null;
    final values = _parse(file.readAsLinesSync());

    String required(String key) {
      final value = values[key];
      if (value == null || value.isEmpty) throw StateError('$path has no $key.');
      return value;
    }

    final fullName = required(_repoKey).split('/');
    if (fullName.length != 2 || fullName.any((part) => part.isEmpty)) {
      throw StateError('$_repoKey in $path is not owner/repo.');
    }
    final adminToken = values[_adminTokenKey];
    return GitHubIntegration(
      owner: fullName[0],
      repo: fullName[1],
      token: required(_tokenKey),
      readOnlyToken: required(_readOnlyTokenKey),
      adminToken: adminToken == null || adminToken.isEmpty ? null : adminToken,
    );
  }

  /// `KEY=value` lines. Blank lines and `#` comments are skipped; an
  /// `export ` prefix, quotes around the value and a trailing ` # comment`
  /// are dropped.
  static Map<String, String> _parse(List<String> lines) {
    final values = <String, String>{};
    for (final raw in lines) {
      var line = raw.trim();
      if (line.isEmpty || line.startsWith('#')) continue;
      if (line.startsWith('export ')) line = line.substring('export '.length).trimLeft();
      final equals = line.indexOf('=');
      if (equals <= 0) continue;
      final key = line.substring(0, equals).trim();
      var value = line.substring(equals + 1).trim();
      final quoted = RegExp(r'''^(["'])(.*)\1''').firstMatch(value);
      value = quoted != null ? quoted[2]! : value.split(RegExp(r'\s+#')).first.trim();
      values[key] = value;
    }
    return values;
  }
}

/// Why the GitHub tests are skipped in this run; null when they run.
String? gitHubSkipReason(GitHubIntegration? it) =>
    it == null ? 'GitHub is not configured. Run tool/integration/run.sh github.' : null;

/// Why the GitHub tests that make their own repositories are skipped; null
/// when they run.
String? gitHubAdminSkipReason(GitHubIntegration? it) =>
    gitHubSkipReason(it) ??
    (it!.adminToken == null ? 'Needs FLATPLAN_GITHUB_ADMIN_TOKEN, a classic token with repo and delete_repo.' : null);
