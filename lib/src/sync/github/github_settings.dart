import '../git_host/token_expiry.dart';

/// Typed view over a GitHub vault's non-secret settings map. The store, the
/// form and the location line go through this and never read raw keys.
class GitHubSettings {
  static const kind = 'github';
  static const secretName = 'token';

  final String owner;
  final String repo;

  /// GitHub's numeric repository id, recorded when the vault is created. It
  /// survives a rename, so a changed id means a different repository.
  final int repoId;
  final String branch;
  final String folder;

  /// When the token expires, as reported by GitHub at connect time, in the
  /// user's local calendar. Null when the token never expires or GitHub did
  /// not say.
  final DateTime? tokenExpiresAt;

  const GitHubSettings({
    required this.owner,
    required this.repo,
    required this.repoId,
    required this.branch,
    this.folder = '',
    this.tokenExpiresAt,
  });

  factory GitHubSettings.fromSettings(Map<String, dynamic> settings) =>
      GitHubSettings(
        owner: settings['owner'] as String,
        repo: settings['repo'] as String,
        repoId: int.parse(settings['repo_id'].toString()),
        branch: settings['branch'] as String,
        folder: settings['folder'] as String? ?? '',
        tokenExpiresAt: parseTokenExpiry(settings['token_expires_at']),
      );

  Map<String, dynamic> toSettings() => {
    'owner': owner,
    'repo': repo,
    'repo_id': repoId,
    'branch': branch,
    'folder': folder,
    if (tokenExpiresAt != null)
      'token_expires_at': formatTokenDate(tokenExpiresAt!),
  };

  /// The same vault with another token expiry. Always replaces, so a new
  /// token that never expires passes null and clears the stored date.
  GitHubSettings withTokenExpiry(DateTime? expiresAt) => GitHubSettings(
    owner: owner,
    repo: repo,
    repoId: repoId,
    branch: branch,
    folder: folder,
    tokenExpiresAt: expiresAt,
  );

  String get fullName => '$owner/$repo';

  String get locationLine =>
      'GitHub · ${folder.isEmpty ? fullName : '$fullName/$folder'}';

  String pathOf(String name) => folder.isEmpty ? name : '$folder/$name';

  static String normalizeFolder(String raw) =>
      raw.trim().replaceAll(RegExp(r'^/+|/+$'), '');

  /// GitHub's page for creating a fine-grained token, pre-filled with a
  /// name, a description, the longest expiry the form offers up front and
  /// the one permission FlatPlan needs. The user still picks the repository.
  ///
  /// The query is built by hand: `Uri.queryParameters` writes a space as `+`,
  /// and the link should carry `%20`.
  static Uri tokenFormUrl(DateTime now) {
    String two(int n) => n.toString().padLeft(2, '0');
    final stamp =
        '${formatTokenDate(now)} ${two(now.hour)}:${two(now.minute)}:${two(now.second)}';
    final query = {
      'name': 'FlatPlan $stamp',
      'description': 'FlatPlan budget sync',
      'expires_in': '366',
      'contents': 'write',
    }.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&');
    return Uri(
      scheme: 'https',
      host: 'github.com',
      path: '/settings/personal-access-tokens/new',
      query: query,
    );
  }

  /// The date a `GitHub-Authentication-Token-Expiration` header
  /// (`2027-01-09 23:00:00 UTC`) falls on in the user's calendar, which is
  /// the date the token form showed. [utcOffset] stands in for the device
  /// time zone in tests. Null when [value] is absent or not in that form.
  static DateTime? parseExpiryHeader(String? value, {Duration? utcOffset}) {
    if (value == null) return null;
    final match = RegExp(
      r'^(\d{4}-\d{2}-\d{2}) (\d{2}:\d{2}:\d{2}) UTC$',
    ).firstMatch(value.trim());
    if (match == null) return null;
    final utc = DateTime.tryParse('${match[1]}T${match[2]}Z');
    if (utc == null) return null;
    final local = utcOffset == null ? utc.toLocal() : utc.add(utcOffset);
    return DateTime(local.year, local.month, local.day);
  }
}
