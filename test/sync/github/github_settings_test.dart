import 'package:flatplan/src/sync/github/github_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final s = GitHubSettings(
    owner: 'alice',
    repo: 'budget',
    repoId: 1493140421,
    branch: 'main',
    folder: 'money',
    tokenExpiresAt: DateTime(2027, 1, 10),
  );

  test('round-trips through the settings map', () {
    final map = s.toSettings();
    expect(map, {
      'owner': 'alice',
      'repo': 'budget',
      'repo_id': 1493140421,
      'branch': 'main',
      'folder': 'money',
      'token_expires_at': '2027-01-10',
    });
    final back = GitHubSettings.fromSettings(map);
    expect(back.owner, 'alice');
    expect(back.repo, 'budget');
    expect(back.repoId, 1493140421);
    expect(back.branch, 'main');
    expect(back.folder, 'money');
    expect(back.tokenExpiresAt, DateTime(2027, 1, 10));
  });

  test('reads repo_id from a string and defaults the folder', () {
    final back = GitHubSettings.fromSettings({
      'owner': 'alice',
      'repo': 'budget',
      'repo_id': '1493140421',
      'branch': 'main',
    });
    expect(back.repoId, 1493140421);
    expect(back.folder, '');
    expect(back.tokenExpiresAt, isNull);
  });

  test('omits token_expires_at when null and has no base_url', () {
    const bare = GitHubSettings(
      owner: 'alice',
      repo: 'budget',
      repoId: 7,
      branch: 'main',
    );
    final map = bare.toSettings();
    expect(map.containsKey('token_expires_at'), isFalse);
    expect(map.containsKey('base_url'), isFalse);
    expect(GitHubSettings.fromSettings(map).tokenExpiresAt, isNull);
  });

  test('has the vault kind and secret name', () {
    expect(GitHubSettings.kind, 'github');
    expect(GitHubSettings.secretName, 'token');
  });

  test('withTokenExpiry replaces and clears', () {
    final later = s.withTokenExpiry(DateTime(2028, 2, 3));
    expect(later.tokenExpiresAt, DateTime(2028, 2, 3));
    expect(later.toSettings(), {
      ...s.toSettings(),
      'token_expires_at': '2028-02-03',
    });

    final cleared = s.withTokenExpiry(null);
    expect(cleared.tokenExpiresAt, isNull);
    expect(cleared.toSettings().containsKey('token_expires_at'), isFalse);
    expect(cleared.owner, 'alice');
    expect(cleared.repoId, 1493140421);
    expect(cleared.folder, 'money');
  });

  test('location line with and without a folder', () {
    expect(s.locationLine, 'GitHub · alice/budget/money');
    const root = GitHubSettings(
      owner: 'alice',
      repo: 'budget',
      repoId: 7,
      branch: 'main',
    );
    expect(root.locationLine, 'GitHub · alice/budget');
    expect(s.fullName, 'alice/budget');
  });

  test('pathOf joins the folder only when set', () {
    expect(s.pathOf('a.yaml'), 'money/a.yaml');
    const root = GitHubSettings(
      owner: 'alice',
      repo: 'budget',
      repoId: 7,
      branch: 'main',
    );
    expect(root.pathOf('a.yaml'), 'a.yaml');
  });

  test('normalizeFolder trims slashes and spaces', () {
    expect(GitHubSettings.normalizeFolder(' /money/ '), 'money');
    expect(GitHubSettings.normalizeFolder('money/2026'), 'money/2026');
    expect(GitHubSettings.normalizeFolder('  '), '');
  });

  test('tokenFormUrl pre-fills the token form', () {
    final url = GitHubSettings.tokenFormUrl(DateTime(2026, 12, 11, 21, 5, 33));
    expect(url.scheme, 'https');
    expect(url.host, 'github.com');
    expect(url.path, '/settings/personal-access-tokens/new');
    expect(url.queryParameters, {
      'name': 'FlatPlan 2026-12-11 21:05:33',
      'description': 'FlatPlan budget sync',
      'expires_in': '366',
      'contents': 'write',
    });
    expect(url.queryParameters['name']!.length, lessThanOrEqualTo(40));
    // Spaces travel as %20, never as +.
    final raw = url.toString();
    expect(
      raw,
      contains(
        'description=FlatPlan%20budget%20sync&expires_in=366&contents=write',
      ),
    );
    expect(raw, contains('name=FlatPlan%202026-12-11%2021%3A05%3A33&'));
    expect(raw, isNot(contains('+')));
  });

  group('parseExpiryHeader gives the local date', () {
    const header = '2027-01-09 23:00:00 UTC';

    test('east of UTC the date moves on', () {
      expect(
        GitHubSettings.parseExpiryHeader(
          header,
          utcOffset: const Duration(hours: 1),
        ),
        DateTime(2027, 1, 10),
      );
    });

    test('west of UTC the date stays', () {
      expect(
        GitHubSettings.parseExpiryHeader(
          header,
          utcOffset: const Duration(hours: -5),
        ),
        DateTime(2027, 1, 9),
      );
    });

    test('without an offset it uses the device time zone', () {
      final local = DateTime.utc(2027, 1, 9, 23).toLocal();
      expect(
        GitHubSettings.parseExpiryHeader(header),
        DateTime(local.year, local.month, local.day),
      );
    });

    test('a missing or unparseable header gives no expiry', () {
      expect(GitHubSettings.parseExpiryHeader(null), isNull);
      expect(GitHubSettings.parseExpiryHeader(''), isNull);
      expect(GitHubSettings.parseExpiryHeader('soon'), isNull);
      expect(GitHubSettings.parseExpiryHeader('2027-01-09'), isNull);
    });
  });
}
