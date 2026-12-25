@Tags(['integration'])
library;

import 'package:flatplan/src/providers/gitlab_connect_controller.dart';
import 'package:flatplan/src/providers/remote_connect.dart';
import 'package:flatplan/src/sync/gitlab/gitlab_api.dart';
import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../helpers/connect_english.dart';
import 'support/gitlab_admin.dart';
import 'support/servers.dart';

const _tokenRejected = 'GitLab rejected this token. Check it and try again.';

const _periodFile = '2026-09-september.yaml';

/// The connect wizard's controller with the factory the app gives it,
/// driven against a real self-hosted GitLab. The controller makes its own
/// pinned client for every connection attempt, so each one is closed when
/// the test ends.
///
/// These are `test()`s, not `testWidgets()`: the widget test binding
/// replaces `HttpClient` with one that answers 400 to everything.
void main() {
  final servers = IntegrationServers.load();
  final fingerprint = servers?.fingerprint ?? '';

  group('GitLab connect flow', skip: skipReason(servers, 'gitlab'), () {
    for (final server in serversToDeclare(servers, 'gitlab')) {
      group(server.target, () {
        late GitLabAdmin admin;

        setUp(() {
          admin = GitLabAdmin(server, fingerprint);
          addTearDown(admin.close);
        });

        GitLabConnectController newController() {
          final container = ProviderContainer();
          addTearDown(container.dispose);
          final defaultFactory = container.read(gitLabApiFactoryProvider);
          final controller = GitLabConnectController(
            apiFactory: ({required settings, required token}) {
              final api = defaultFactory(settings: settings, token: token);
              addTearDown(api.client.close);
              return api;
            },
          )
            ..setSelfHosted(true)
            ..setBaseUrl(server.baseUrl);
          addTearDown(controller.dispose);
          return controller;
        }

        /// Connects with [token]: the harness certificate is never trusted
        /// by default, so the first attempt is an offer, and the second
        /// follows the user's click on it.
        Future<GitLabConnectController> connect(String token) async {
          final controller = newController();
          await controller.connect(token);
          expect(controller.pendingCertificate, isNotNull, reason: connectErrorEnglish(controller.connectError));
          await controller.trustCertificate();
          return controller;
        }

        /// [project] as the controller finds it when the user types its name.
        Future<ProjectSummary> found(GitLabConnectController controller, ProjectSummary project) async {
          await controller.search(project.name);
          expect(controller.connectError, isNull);
          return controller.projects.singleWhere((p) => p.id == project.id);
        }

        test('connect offers the certificate, and trusting it connects', () async {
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
          // The scope check read the token's own record: run.sh makes it
          // expire in 7 days.
          expect(controller.tokenExpiresAt?.isAfter(DateTime.now()), isTrue);
        });

        test('search finds the project', () async {
          final project = await admin.createProject();
          final controller = await connect(server.token);

          final hit = await found(controller, project);

          expect(hit.pathWithNamespace, project.pathWithNamespace);
        });

        test('a typed path resolves', () async {
          final project = await admin.createProject();
          final controller = await connect(server.token);

          await controller.search(project.pathWithNamespace);

          expect(controller.connectError, isNull);
          expect(controller.projects.map((p) => p.id), [project.id]);
        });

        test('the old path of a project that moved resolves', () async {
          final project = await admin.createProject();
          final moved = await admin.renameProject(project);
          expect(moved.pathWithNamespace, isNot(project.pathWithNamespace));
          // The redirect on its own: the search below may find the project
          // without it.
          final redirected = await admin.api().projectByPath(project.pathWithNamespace);
          expect(redirected.pathWithNamespace, moved.pathWithNamespace);
          final controller = await connect(server.token);

          await controller.search(project.pathWithNamespace);

          expect(controller.connectError, isNull);
          expect(controller.projects.single.id, project.id);
          expect(controller.projects.single.pathWithNamespace, moved.pathWithNamespace);
        });

        test('selecting shows a new repository before the first push and period files after it', () async {
          final project = await admin.createProject();
          final controller = await connect(server.token);
          final hit = await found(controller, project);

          await controller.selectProject(hit);

          expect(controller.connectError, isNull);
          expect(controller.step, ConnectStep.target);
          expect(controller.project?.id, project.id);
          expect(controller.branch, 'main');
          expect(controller.folderCheck?.kind, FolderCheckKind.newRepository);
          expect(controller.canSave, isTrue);

          await admin.store(project).writeBatch([
            const RemotePut(name: _periodFile, content: 'id: p1\n', expectedVersion: null),
          ]);
          // The user goes back to the list and picks it again: the
          // repository is read afresh, no longer empty.
          controller.back();
          await controller.selectProject(hit);

          expect(controller.connectError, isNull);
          expect(controller.step, ConnectStep.target);
          expect(controller.branches, ['main']);
          expect(controller.folder, 'budget');
          expect(controller.folderCheck?.kind, FolderCheckKind.periodFiles);
          expect(controller.folderCheck?.count, 1);
          expect(controller.folderCheck?.first, '2026-09-september');
          expect(controller.folderCheck?.last, '2026-09-september');
          expect(controller.canSave, isTrue);
          final settings = controller.toSettings();
          expect(settings.projectId, project.id);
          expect(settings.certFingerprint, fingerprint);
        });

        test('a bad token is rejected', () async {
          final controller = await connect('glpat-${'0' * 20}');

          expect(connectErrorEnglish(controller.connectError), _tokenRejected);
          expect(controller.step, ConnectStep.token);
          expect(controller.token, isNull);
          expect(controller.canSave, isFalse);
        });
      });
    }
  });
}
