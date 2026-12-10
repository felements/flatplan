@Tags(['integration'])
library;

import 'package:flatplan/src/sync/gitlab/gitlab_api.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/gitlab_admin.dart';
import 'support/servers.dart';
import 'support/store_contract.dart';

void main() {
  final servers = IntegrationServers.load();
  final fingerprint = servers?.fingerprint ?? '';

  group('GitLab store', skip: skipReason(servers, 'gitlab'), () {
    for (final server in serversToDeclare(servers, 'gitlab')) {
      runStoreContract(server.target, () async {
        final admin = GitLabAdmin(server, fingerprint);
        final ProjectSummary project;
        try {
          project = await admin.createProject();
        } on Object {
          admin.close();
          rethrow;
        }
        return StoreHarness(
          store: admin.store(project),
          storeFor: ({String folder = 'budget', String branch = 'main'}) =>
              admin.store(project, folder: folder, branch: branch),
          putRemote: (path, content) => admin.putFile(project.id, path, content),
          head: () => admin.headCommit(project.id, 'main'),
          dispose: () async => admin.close(),
        );
      });
    }
  });
}
