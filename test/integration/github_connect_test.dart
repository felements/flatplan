@Tags(['integration'])
library;

import 'dart:async';

import 'package:flatplan/src/providers/github_connect_controller.dart';
import 'package:flatplan/src/providers/remote_connect.dart';
import 'package:flatplan/src/sync/github/github_api.dart';
import 'package:flatplan/src/sync/github/github_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/connect_english.dart';
import 'support/github.dart';
import 'support/github_admin.dart';

const _tokenRejected = 'GitHub rejected this token. Check it and try again.';
const _readOnlyToken = 'This token can read but not write. Create a token with Contents: Read and write.';

/// A fine-grained token's shape (the prefix and 82 characters) with nothing
/// behind it: a placeholder, not a secret.
final _badToken = 'github_pat_${'x' * 82}';

/// A public repository the probe token was not given, for the lookup by name.
const _publicRepository = 'octocat/Hello-World';

/// The connect wizard's controller with the factory the app gives it,
/// driven against github.com. The controller makes its own client for every
/// connection attempt, so each one is closed when the test ends.
///
/// These are `test()`s, not `testWidgets()`: the widget test binding
/// replaces `HttpClient` with one that answers 400 to everything.
///
/// No assertion here compares a token: a failed `expect` prints both sides.
void main() {
  final gitHub = GitHubIntegration.load();

  group('GitHub connect flow', skip: gitHubSkipReason(gitHub), () {
    late GitHubAdmin admin;

    setUp(() {
      admin = GitHubAdmin(gitHub!);
      addTearDown(admin.close);
    });

    final probe = gitHub == null ? '' : '${gitHub.owner}/${gitHub.repo}';

    GitHubConnectController newController() {
      final controller = GitHubConnectController(
        apiFactory: ({required token}) {
          final api = gitHubApiFor(token: token);
          addTearDown(api.client.close);
          return api;
        },
      );
      addTearDown(controller.dispose);
      return controller;
    }

    Future<GitHubConnectController> connect(String token) async {
      final controller = newController();
      await controller.connect(token);
      expect(controller.connectError, isNull);
      expect(controller.step, ConnectStep.project);
      return controller;
    }

    /// The probe repository as the controller lists it.
    GitHubRepo listed(GitHubConnectController controller) => controller.repos.singleWhere((r) => r.fullName == probe);

    /// Waits until no action is in flight: `selectBranch` starts the folder
    /// check and returns, so the check is awaited through the controller.
    Future<void> idle(GitHubConnectController controller) async {
      if (!controller.busy) return;
      final done = Completer<void>();
      void onChange() {
        if (!controller.busy && !done.isCompleted) done.complete();
      }

      controller.addListener(onChange);
      try {
        await done.future.timeout(const Duration(seconds: 60));
      } finally {
        controller.removeListener(onChange);
      }
    }

    test('connect lists the probe repository and reads the expiry', () async {
      final controller = newController();

      await controller.connect(gitHub!.token);

      expect(controller.connectError, isNull);
      expect(controller.step, ConnectStep.project);
      expect(controller.token != null, isTrue);
      expect(controller.repos.map((r) => r.fullName), contains(probe));
      expect(controller.visibleRepos.map((r) => r.fullName), contains(probe));
      final found = listed(controller);
      expect(found.isPrivate, isTrue);
      expect(found.archived, isFalse);
      expect(controller.tokenExpiresAt, isNotNull);
    });

    test('a pasted owner/repo resolves', () async {
      final controller = await connect(gitHub!.token);

      // The probe repository is in the token's list, so every spelling of
      // its address narrows the list to it without a request.
      for (final pasted in [probe, 'https://github.com/$probe', 'github.com/$probe/', '$probe.git']) {
        await controller.filter(pasted);

        expect(controller.connectError, isNull, reason: pasted);
        expect(controller.visibleRepos.map((r) => r.fullName), [probe], reason: pasted);
      }
    });

    test('a pasted public repository is read by name', () async {
      final controller = await connect(gitHub!.token);
      expect(controller.repos.map((r) => r.fullName), isNot(contains(_publicRepository)));

      await controller.filter(_publicRepository);

      expect(controller.connectError, isNull);
      expect(controller.visibleRepos.map((r) => r.fullName), [_publicRepository]);
      expect(controller.visibleRepos.single.isPrivate, isFalse);
    });

    test('the read-only token is caught by the write probe', () async {
      final controller = await connect(gitHub!.readOnlyToken);

      // The token reads: the repository is listed and can be picked.
      await controller.selectRepo(listed(controller));

      expect(connectErrorEnglish(controller.connectError), _readOnlyToken);
      expect(controller.step, ConnectStep.project);
      expect(controller.repo, isNull);
      expect(controller.canSave, isFalse);
    });

    test('a bad token is rejected', () async {
      final controller = newController();

      await controller.connect(_badToken);

      expect(connectErrorEnglish(controller.connectError), _tokenRejected);
      expect(controller.step, ConnectStep.token);
      expect(controller.token, isNull);
      expect(controller.tokenExpiresAt, isNull);
      expect(controller.canSave, isFalse);
    });

    test('the folder check counts period files on a test branch', () async {
      final testBranch = await admin.createEmptyBranch();
      addTearDown(() => admin.deleteBranch(testBranch));
      await admin.putFile(testBranch, 'budget/2026-09-september.yaml', 'id: p1\n');
      await admin.putFile(testBranch, 'budget/2026-10-october.yaml', 'id: p2\n');
      final controller = await connect(gitHub!.token);
      await controller.selectRepo(listed(controller));
      expect(controller.connectError, isNull);
      expect(controller.step, ConnectStep.target);
      expect(controller.branches, contains(testBranch));

      controller.selectBranch(testBranch);
      await idle(controller);

      expect(controller.connectError, isNull);
      expect(controller.branch, testBranch);
      expect(controller.folder, 'budget');
      expect(controller.folderCheck?.kind, FolderCheckKind.periodFiles, reason: folderCheckEnglish(controller.folderCheck));
      expect(controller.folderCheck?.count, 2);
      expect(controller.folderCheck?.first, '2026-09-september');
      expect(controller.folderCheck?.last, '2026-10-october');
    });
  });
}
