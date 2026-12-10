@Tags(['integration'])
library;

import 'package:flatplan/src/sync/git_host/git_blob.dart';
import 'package:flatplan/src/sync/gitea/gitea_api.dart';
import 'package:flatplan/src/sync/gitea/gitea_remote_store.dart';
import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/gitea_admin.dart';
import 'support/servers.dart';
import 'support/store_contract.dart';

/// Answers every listing with one captured earlier, so the store's own
/// stale check passes and only the server can catch the stale sha.
class _CapturedListingApi extends GiteaApi {
  final List<ContentEntry> captured;

  _CapturedListingApi(GiteaApi live, this.captured)
    : super(
        client: live.client,
        baseUrl: live.baseUrl,
        token: live.token,
        takeRejectedCertificate: live.takeRejectedCertificate,
      );

  @override
  Future<List<ContentEntry>> list(String owner, String repo, String ref, String path) async => captured;
}

void main() {
  final servers = IntegrationServers.load();
  final fingerprint = servers?.fingerprint ?? '';

  group('Gitea store', skip: servers == null ? integrationSkip : null, () {
    for (final server in serversToDeclare(servers, 'gitea')) {
      runStoreContract(server.target, () async {
        final admin = GiteaAdmin(server, fingerprint);
        final RepoSummary repo;
        try {
          repo = await admin.createRepo();
        } on Object {
          admin.close();
          rethrow;
        }
        return StoreHarness(
          store: admin.store(repo),
          storeFor: ({String folder = 'budget', String branch = 'main'}) =>
              admin.store(repo, folder: folder, branch: branch),
          putRemote: (path, content) => admin.putFile(repo.name, path, content),
          head: () => admin.headCommit(repo.name, 'main'),
          dispose: () async => admin.close(),
        );
      });

      group(server.target, () {
        late GiteaAdmin admin;

        setUp(() {
          admin = GiteaAdmin(server, fingerprint);
          addTearDown(admin.close);
        });

        test('a stale sha sent straight to the server is a conflict', () async {
          final repo = await admin.createRepo();
          final store = admin.store(repo);
          final versions = await store.writeBatch([
            const RemotePut(name: 'a.yaml', content: 'v1', expectedVersion: null),
            const RemotePut(name: 'c.yaml', content: 'c', expectedVersion: null),
          ]);
          final api = admin.api();
          final before = await api.list(repo.owner, repo.name, 'main', 'budget');
          await admin.putFile(repo.name, 'budget/a.yaml', 'theirs');
          final head = await admin.headCommit(repo.name, 'main');
          final stale = GiteaRemoteStore(api: _CapturedListingApi(api, before), settings: admin.settingsFor(repo));

          await expectLater(
            stale.writeBatch([
              const RemotePut(name: 'n.yaml', content: 'n', expectedVersion: null),
              RemotePut(name: 'a.yaml', content: 'mine', expectedVersion: versions['a.yaml']),
              RemoteDelete(name: 'c.yaml', expectedVersion: versions['c.yaml']!),
            ]),
            throwsA(isA<RemoteConflict>().having((c) => c.names, 'names', ['a.yaml', 'c.yaml'])),
          );
          // The server refused the whole batch: nothing of it landed.
          expect(await admin.headCommit(repo.name, 'main'), head);
          expect(await store.listTree(), {'a.yaml': gitBlobSha('theirs'), 'c.yaml': versions['c.yaml']});
        });
      });
    }
  });
}
