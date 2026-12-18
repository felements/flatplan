@Tags(['integration'])
library;

import 'package:flatplan/src/providers/gitea_connect_controller.dart';
import 'package:flatplan/src/providers/remote_connect.dart';
import 'package:flatplan/src/sync/gitea/gitea_api.dart';
import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../helpers/connect_english.dart';
import 'support/gitea_admin.dart';
import 'support/servers.dart';

const _tokenRejected = 'The server rejected this token. Check it and try again.';
const _readOnlyToken = 'This token can read but not write. Create a token with Repository: Read and Write.';

const _periodFile = '2026-09-september.yaml';

/// The connect wizard's controller with the factory the app gives it,
/// driven against real servers. The controller makes its own pinned client
/// for every connection attempt, so each one is closed when the test ends.
///
/// These are `test()`s, not `testWidgets()`: the widget test binding
/// replaces `HttpClient` with one that answers 400 to everything.
void main() {
  final servers = IntegrationServers.load();
  final fingerprint = servers?.fingerprint ?? '';

  group('Gitea connect flow', skip: skipReason(servers, 'gitea'), () {
    for (final server in serversToDeclare(servers, 'gitea')) {
      group(server.target, () {
        late GiteaAdmin admin;

        setUp(() {
          admin = GiteaAdmin(server, fingerprint);
          addTearDown(admin.close);
        });

        /// What `describeServer` says for this target.
        final labelPrefix = server.target.startsWith('forgejo') ? 'Forgejo ' : 'Gitea ';

        GiteaConnectController newController() {
          final container = ProviderContainer();
          addTearDown(container.dispose);
          final defaultFactory = container.read(giteaApiFactoryProvider);
          final controller = GiteaConnectController(
            apiFactory: ({required settings, required token}) {
              final api = defaultFactory(settings: settings, token: token);
              addTearDown(api.client.close);
              return api;
            },
          )..setBaseUrl(server.baseUrl);
          addTearDown(controller.dispose);
          return controller;
        }

        /// Connects with [token]: the harness certificate is never trusted
        /// by default, so the first attempt is an offer, and the second
        /// follows the user's click on it.
        Future<GiteaConnectController> connect(String token) async {
          final controller = newController();
          await controller.connect(token);
          expect(controller.pendingCertificate, isNotNull, reason: connectErrorEnglish(controller.connectError));
          await controller.trustCertificate();
          return controller;
        }

        /// The repository as the controller lists it.
        RepoSummary listed(GiteaConnectController controller, RepoSummary repo) =>
            controller.repos.singleWhere((r) => r.fullName == repo.fullName);

        test('connect offers the certificate, trusting it connects, and the server is named', () async {
          final controller = newController();

          await controller.connect(server.token);

          expect(controller.connectError, isNull);
          expect(controller.pendingCertificate?.fingerprint, fingerprint);
          expect(controller.step, ConnectStep.token);
          expect(controller.certFingerprint, isNull);
          expect(controller.token, isNull);

          await controller.trustCertificate();

          expect(controller.connectError, isNull);
          expect(controller.pendingCertificate, isNull);
          expect(controller.certFingerprint, fingerprint);
          expect(controller.step, ConnectStep.project);
          expect(controller.token, server.token);
          expect(controller.serverLabel, startsWith(labelPrefix));
        });

        test('the private repository is listed', () async {
          final repo = await admin.createRepo();

          final controller = await connect(server.token);

          expect(controller.connectError, isNull);
          final found = listed(controller, repo);
          expect(found.id, repo.id);
          expect(found.canPush, isTrue);
          expect(found.archived, isFalse);
        });

        test('typed owner/repo resolves', () async {
          final repo = await admin.createRepo();
          final controller = await connect(server.token);

          await controller.search(repo.fullName);

          expect(controller.connectError, isNull);
          expect(controller.repos.map((r) => r.fullName), [repo.fullName]);
          expect(controller.repos.single.id, repo.id);
        });

        test('selecting shows a new repository before the first push and period files after it', () async {
          final repo = await admin.createRepo();
          final controller = await connect(server.token);

          await controller.selectRepo(listed(controller, repo));

          expect(controller.connectError, isNull);
          expect(controller.step, ConnectStep.target);
          expect(controller.repo?.fullName, repo.fullName);
          expect(controller.branchIsNew, isTrue);
          expect(controller.branch, repo.defaultBranch);
          expect(controller.folderCheck?.kind, FolderCheckKind.newRepository);
          expect(controller.canSave, isTrue);

          await admin.store(repo).writeBatch([
            const RemotePut(name: _periodFile, content: 'id: p1\n', expectedVersion: null),
          ]);
          // The user goes back to the list and picks it again: the
          // repository is read afresh, no longer empty.
          controller.back();
          await controller.selectRepo(listed(controller, repo));
          await controller.setFolder('budget');

          expect(controller.connectError, isNull);
          expect(controller.step, ConnectStep.target);
          expect(controller.branchIsNew, isFalse);
          expect(controller.branches, [repo.defaultBranch]);
          expect(controller.folderCheck?.kind, FolderCheckKind.periodFiles);
          expect(controller.folderCheck?.count, 1);
          expect(controller.folderCheck?.first, '2026-09-september');
          expect(controller.folderCheck?.last, '2026-09-september');
        });

        test('a bad token is rejected', () async {
          final controller = await connect('0' * 40);

          expect(connectErrorEnglish(controller.connectError), _tokenRejected);
          expect(controller.step, ConnectStep.token);
          expect(controller.token, isNull);
          expect(controller.serverLabel, isNull);
          expect(controller.canSave, isFalse);
        });

        test('a read-only token is caught by the write probe', () async {
          final repo = await admin.createRepo();
          final controller = await connect(server.readOnlyToken!);

          // The token reads: the repository is listed and can be picked.
          expect(controller.connectError, isNull);
          expect(controller.step, ConnectStep.project);
          await controller.selectRepo(listed(controller, repo));

          expect(connectErrorEnglish(controller.connectError), _readOnlyToken);
          expect(controller.step, ConnectStep.project);
          expect(controller.repo, isNull);
          expect(controller.canSave, isFalse);
        });

        test('the write probe makes no commit', () async {
          final empty = await admin.createRepo();
          final written = await admin.createRepo();
          await admin.store(written).writeBatch([
            const RemotePut(name: _periodFile, content: 'id: p1\n', expectedVersion: null),
          ]);
          final controller = await connect(server.token);

          for (final repo in [empty, written]) {
            final before = await admin.headCommit(repo.name, 'main');

            await controller.selectRepo(listed(controller, repo));

            expect(controller.connectError, isNull, reason: repo.fullName);
            expect(controller.repo?.fullName, repo.fullName);
            expect(await admin.headCommit(repo.name, 'main'), before, reason: repo.fullName);
          }
          // The probe did run against a repository that has a commit: its
          // head is a real commit, not just null on both sides.
          expect(await admin.headCommit(written.name, 'main'), isNotNull);
          expect(await admin.headCommit(empty.name, 'main'), isNull);
        });
      });
    }
  });
}
