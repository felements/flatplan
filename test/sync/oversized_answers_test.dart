import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flatplan/src/sync/conflict_policy.dart';
import 'package:flatplan/src/sync/gitea/gitea_api.dart';
import 'package:flatplan/src/sync/gitea/gitea_remote_store.dart';
import 'package:flatplan/src/sync/gitea/gitea_settings.dart';
import 'package:flatplan/src/sync/github/github_api.dart';
import 'package:flatplan/src/sync/github/github_remote_store.dart';
import 'package:flatplan/src/sync/github/github_settings.dart';
import 'package:flatplan/src/sync/gitlab/gitlab_api.dart';
import 'package:flatplan/src/sync/gitlab/gitlab_remote_store.dart';
import 'package:flatplan/src/sync/gitlab/gitlab_settings.dart';
import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flatplan/src/sync/s3/s3_api.dart';
import 'package:flatplan/src/sync/s3/s3_remote_store.dart';
import 'package:flatplan/src/sync/sync_engine.dart';
import 'package:flatplan/src/sync/sync_journal.dart';
import 'package:flatplan/src/sync/webdav/webdav_api.dart';
import 'package:flatplan/src/sync/webdav/webdav_remote_store.dart';
import 'package:flatplan/src/sync/webdav/webdav_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'gitea/fake_gitea.dart';
import 'github/fake_github.dart';
import 'gitlab/fake_gitlab.dart';
import 's3/fake_s3.dart';
import 's3/s3_remote_store_test.dart' show seedVault;
import 'webdav/fake_webdav.dart';

/// Hands every request to [inner]; the answer to one that [oversizes] names
/// a status for is swapped for one that declares more than any limit.
class _Client extends http.BaseClient {
  final http.Client inner;
  int? Function(http.BaseRequest request)? oversizes;
  int swapped = 0;

  _Client(this.inner);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final status = oversizes?.call(request);
    final answer = await inner.send(request);
    if (status == null) return answer;
    swapped++;
    return http.StreamedResponse(const Stream.empty(), status, contentLength: 1 << 40);
  }
}

/// A provider over its fake server.
class _Provider {
  final _Client client;
  final RemoteStore store;

  /// The vault's files on the server, by name.
  final Map<String, String> Function() onServer;

  /// The listing, and the status that on it means "nothing there yet".
  final bool Function(http.BaseRequest request) isListing;
  final int emptyStatus;

  /// The request that makes a push take effect.
  final bool Function(http.BaseRequest request) isWrite;

  _Provider({
    required this.client,
    required this.store,
    required this.onServer,
    required this.isListing,
    required this.isWrite,
    this.emptyStatus = 404,
  });
}

Map<String, String> _inFolder(Map<String, String> files) => {
  for (final MapEntry(:key, :value) in files.entries)
    if (key.startsWith('budget/') && !key.startsWith('budget/.')) key.substring('budget/'.length): value,
};

final _providers = <String, _Provider Function()>{
  'GitLab': () {
    final server = FakeGitLab();
    final client = _Client(server.client);
    return _Provider(
      client: client,
      store: GitLabRemoteStore(
        api: GitLabApi(client: client, baseUrl: FakeGitLab.baseUrl, token: server.validToken),
        settings: GitLabSettings(
          baseUrl: FakeGitLab.baseUrl,
          projectId: server.projectId,
          projectPath: server.projectPath,
          branch: 'main',
          folder: 'budget',
        ),
      ),
      onServer: () => _inFolder(server.files),
      isListing: (r) => r.url.path.endsWith('/repository/tree'),
      isWrite: (r) => r.method == 'POST',
    );
  },
  'Gitea': () {
    final server = FakeGitea(flavor: GiteaFlavor.values.first);
    final client = _Client(server.client);
    return _Provider(
      client: client,
      store: GiteaRemoteStore(
        api: GiteaApi(client: client, baseUrl: FakeGitea.baseUrl, token: server.validToken),
        settings: const GiteaSettings(
          baseUrl: FakeGitea.baseUrl,
          owner: 'alice',
          repo: 'budget',
          repoId: 42,
          branch: 'main',
          folder: 'budget',
        ),
      ),
      onServer: () => _inFolder(server.files),
      isListing: (r) => r.method == 'GET' && r.url.path.endsWith('/contents/budget'),
      isWrite: (r) => r.method == 'POST',
    );
  },
  'GitHub': () {
    final server = FakeGitHub()..addCommit('main', {'README.md': 'hi'});
    final client = _Client(server.client);
    return _Provider(
      client: client,
      store: GitHubRemoteStore(
        api: GitHubApi(client: client, baseUrl: FakeGitHub.baseUrl, token: server.validToken),
        settings: const GitHubSettings(owner: 'alice', repo: 'budget', repoId: 42, branch: 'main', folder: 'budget'),
      ),
      onServer: () => _inFolder(server.commits[server.head('main')]!.tree),
      // An empty repository is a 409 to the read of its branch.
      isListing: (r) => r.method == 'GET' && r.url.path.contains('/git/ref/heads/'),
      emptyStatus: 409,
      isWrite: (r) => r.method == 'PATCH',
    );
  },
  'S3': () {
    final server = FakeS3();
    final settings = seedVault(server);
    final client = _Client(server.client);
    return _Provider(
      client: client,
      store: S3RemoteStore(
        api: S3Api(client: client, settings: settings, secretAccessKey: server.secretAccessKey),
      ),
      onServer: () => _inFolder(server.objects),
      isListing: (r) => r.url.queryParameters.containsKey('list-type'),
      isWrite: (r) => r.method == 'PUT',
    );
  },
  'WebDAV': () {
    const marker = '.flatplan-vault-0123456789abcdef';
    final server = FakeWebDav(flavor: WebDavFlavor.values.first)..write(marker, 'FlatPlan vault');
    final client = _Client(server.client);
    return _Provider(
      client: client,
      store: WebDavRemoteStore(
        api: WebDavApi(client: client, username: 'alice', password: 'secret'),
        settings: WebDavSettings(url: server.url, username: 'alice', marker: marker),
        settleDelay: Duration.zero,
      ),
      onServer: () => {
        for (final name in server.names)
          if (!name.startsWith('.')) name: server.content(name)!,
      },
      isListing: (r) => r.method == 'PROPFIND',
      isWrite: (r) => r.method == 'PUT',
    );
  },
};

const _period = 'id: p1\nlast_modified: 2026-09-01T00:00:00\nnote: mine\n';

/// What an oversized answer must never do: empty a vault, or cost an edit.
void main() {
  for (final MapEntry(key: name, value: build) in _providers.entries) {
    group(name, () {
      late _Provider provider;
      late Map<String, String> files;
      late MemoryWorkspace app;
      late SyncJournal journal;
      late SyncEngine engine;

      setUp(() async {
        provider = build();
        files = {};
        journal = SyncJournal();
        app = MemoryWorkspace(files: files, changeListener: journal);
        engine = SyncEngine(
          mirror: MemoryWorkspace(files: files),
          remote: provider.store,
          journal: journal,
          policy: ConflictPolicy(
            timestampOf: periodLastModified,
            derivedFiles: const {'current_stats.md'},
            now: () => DateTime(2026, 9, 16, 14, 32),
          ),
        );
      });

      test('to a listing, with the status of an empty folder, is an error that deletes nothing', () async {
        await app.writeString('a.yaml', _period);
        expect(await engine.push(), isNull);

        provider.client.oversizes = (r) => provider.isListing(r) ? provider.emptyStatus : null;
        final failure = await engine.pull();

        expect(provider.client.swapped, greaterThan(0));
        expect(failure?.problem, isA<RemoteUnexpectedAnswer>());
        expect(files, {'a.yaml': _period});
        expect(provider.onServer(), {'a.yaml': _period});
      });

      test('to a write that landed keeps the edit waiting, and the next sync takes it as done', () async {
        provider.client.oversizes = (r) => provider.isWrite(r) ? 200 : null;
        await app.writeString('a.yaml', _period);
        final failure = await engine.push();

        expect(provider.client.swapped, 1);
        expect(failure?.problem, isA<RemoteUnexpectedAnswer>());
        expect(journal.dirty, {'a.yaml'});
        expect(provider.onServer(), {'a.yaml': _period}, reason: 'the write has to have landed');

        provider.client.oversizes = null;
        expect(await engine.push(), isNull);

        expect(journal.dirty, isEmpty);
        expect(files, {'a.yaml': _period}, reason: 'no conflict copy');
        expect(provider.onServer(), {'a.yaml': _period});
      });
    });
  }
}
