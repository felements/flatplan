import 'package:flatplan/src/sync/gitea/gitea_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const s = GiteaSettings(
    baseUrl: 'https://git.example.lan',
    owner: 'alice',
    repo: 'budget',
    repoId: 42,
    branch: 'main',
    folder: 'budget',
    certFingerprint: 'AB:CD',
  );

  test('round-trips through the settings map', () {
    final map = s.toSettings();
    expect(map, {
      'base_url': 'https://git.example.lan',
      'owner': 'alice',
      'repo': 'budget',
      'repo_id': 42,
      'branch': 'main',
      'folder': 'budget',
      'cert_fingerprint': 'AB:CD',
    });
    final back = GiteaSettings.fromSettings(map);
    expect(back.baseUrl, 'https://git.example.lan');
    expect(back.owner, 'alice');
    expect(back.repo, 'budget');
    expect(back.repoId, 42);
    expect(back.branch, 'main');
    expect(back.folder, 'budget');
    expect(back.certFingerprint, 'AB:CD');
  });

  test('reads repo_id from a string', () {
    final back = GiteaSettings.fromSettings({
      'base_url': 'https://git.example.lan',
      'owner': 'alice',
      'repo': 'budget',
      'repo_id': '42',
      'branch': 'main',
    });
    expect(back.repoId, 42);
    expect(back.folder, '');
  });

  test('omits cert_fingerprint when null', () {
    const bare = GiteaSettings(
      baseUrl: 'https://git.example.lan',
      owner: 'alice',
      repo: 'budget',
      repoId: 42,
      branch: 'main',
    );
    expect(bare.toSettings().containsKey('cert_fingerprint'), isFalse);
    expect(GiteaSettings.fromSettings(bare.toSettings()).certFingerprint, isNull);
  });

  test('copyWith sets the fingerprint and keeps the rest', () {
    const bare = GiteaSettings(
      baseUrl: 'https://git.example.lan',
      owner: 'alice',
      repo: 'budget',
      repoId: 42,
      branch: 'main',
      folder: 'budget',
    );
    final pinned = bare.copyWith(certFingerprint: 'EF:01');
    expect(pinned.certFingerprint, 'EF:01');
    expect(pinned.toSettings(), {...bare.toSettings(), 'cert_fingerprint': 'EF:01'});
  });

  test('location line with and without a folder', () {
    expect(s.locationLine, 'git.example.lan · alice/budget/budget');
    const root = GiteaSettings(
      baseUrl: 'https://git.example.lan',
      owner: 'alice',
      repo: 'budget',
      repoId: 42,
      branch: 'main',
    );
    expect(root.locationLine, 'git.example.lan · alice/budget');
    expect(s.fullName, 'alice/budget');
  });

  test('host ignores a path prefix', () {
    const prefixed = GiteaSettings(
      baseUrl: 'https://example.com/git',
      owner: 'alice',
      repo: 'budget',
      repoId: 42,
      branch: 'main',
    );
    expect(prefixed.host, 'example.com');
  });

  test('pathOf joins the folder only when set', () {
    expect(s.pathOf('a.yaml'), 'budget/a.yaml');
    const root = GiteaSettings(
      baseUrl: 'https://git.example.lan',
      owner: 'alice',
      repo: 'budget',
      repoId: 42,
      branch: 'main',
    );
    expect(root.pathOf('a.yaml'), 'a.yaml');
  });

  test('normalizeBaseUrl trims, adds a scheme and drops the api suffix', () {
    expect(
      GiteaSettings.normalizeBaseUrl(' git.example.lan/ '),
      'https://git.example.lan',
    );
    expect(
      GiteaSettings.normalizeBaseUrl('http://10.0.0.5:3000/'),
      'http://10.0.0.5:3000',
    );
    expect(
      GiteaSettings.normalizeBaseUrl('https://git.example.lan/api/v1/'),
      'https://git.example.lan',
    );
    expect(
      GiteaSettings.normalizeBaseUrl('https://example.com/git/'),
      'https://example.com/git',
    );
  });

  test('normalizeFolder strips surrounding slashes', () {
    expect(GiteaSettings.normalizeFolder('/budget/'), 'budget');
  });
}
