/// Typed view over a Gitea / Forgejo vault's non-secret settings map. The
/// store, the form and the location line go through this and never read raw
/// keys.
class GiteaSettings {
  static const kind = 'gitea';
  static const secretName = 'token';

  final String baseUrl;
  final String owner;
  final String repo;
  final int repoId;
  final String branch;
  final String folder;
  final String? certFingerprint;

  const GiteaSettings({
    required this.baseUrl,
    required this.owner,
    required this.repo,
    required this.repoId,
    required this.branch,
    this.folder = '',
    this.certFingerprint,
  });

  factory GiteaSettings.fromSettings(Map<String, dynamic> settings) =>
      GiteaSettings(
        baseUrl: settings['base_url'] as String,
        owner: settings['owner'] as String,
        repo: settings['repo'] as String,
        repoId: int.parse(settings['repo_id'].toString()),
        branch: settings['branch'] as String,
        folder: settings['folder'] as String? ?? '',
        certFingerprint: settings['cert_fingerprint'] as String?,
      );

  Map<String, dynamic> toSettings() => {
    'base_url': baseUrl,
    'owner': owner,
    'repo': repo,
    'repo_id': repoId,
    'branch': branch,
    'folder': folder,
    if (certFingerprint != null) 'cert_fingerprint': certFingerprint,
  };

  GiteaSettings copyWith({String? certFingerprint}) => GiteaSettings(
    baseUrl: baseUrl,
    owner: owner,
    repo: repo,
    repoId: repoId,
    branch: branch,
    folder: folder,
    certFingerprint: certFingerprint ?? this.certFingerprint,
  );

  String get host => Uri.parse(baseUrl).host;

  String get fullName => '$owner/$repo';

  String get locationLine =>
      '$host · ${folder.isEmpty ? fullName : '$fullName/$folder'}';

  String pathOf(String name) => folder.isEmpty ? name : '$folder/$name';

  /// Trims, drops trailing slashes, defaults to `https://`, and strips one
  /// trailing `/api/v1` so an address pasted from the API docs still works.
  static String normalizeBaseUrl(String raw) {
    var value = raw.trim().replaceAll(RegExp(r'/+$'), '');
    if (!value.contains('://')) value = 'https://$value';
    if (value.endsWith('/api/v1')) {
      value = value.substring(0, value.length - '/api/v1'.length);
    }
    return value;
  }

  static String normalizeFolder(String raw) =>
      raw.trim().replaceAll(RegExp(r'^/+|/+$'), '');
}
