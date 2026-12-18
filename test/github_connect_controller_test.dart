import 'dart:async';
import 'dart:io';

import 'package:flatplan/src/providers/connect_problem.dart';
import 'package:flatplan/src/providers/github_connect_controller.dart';
import 'package:flatplan/src/providers/remote_connect.dart';
import 'package:flatplan/src/sync/git_host/token_expiry.dart';
import 'package:flatplan/src/sync/github/github_api.dart';
import 'package:flatplan/src/sync/github/github_settings.dart';
import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'helpers/connect_english.dart';
import 'sync/github/fake_github.dart';

/// Sends a fresh copy of [request] to [inner]: a request a `MockClient`
/// handed over is already finalized, and can only be finalized once.
Future<http.Response> forward(http.Client inner, http.Request request) {
  final copy = http.Request(request.method, request.url)
    ..followRedirects = request.followRedirects
    ..headers.addAll(request.headers)
    ..bodyBytes = request.bodyBytes;
  return inner.send(copy).then(http.Response.fromStream);
}

/// Wraps [inner] so any request matched by [when] waits for [gate].
http.Client pausing(http.Client inner, {required bool Function(http.Request) when, required Completer<void> gate}) {
  return MockClient((request) async {
    if (when(request)) await gate.future;
    return forward(inner, request);
  });
}

/// Wraps [inner] and notes the `Authorization` header of every request.
http.Client recording(http.Client inner, List<String?> authorizations) {
  return MockClient((request) {
    authorizations.add(request.headers['Authorization']);
    return forward(inner, request);
  });
}

/// A [GitHubApi] whose `listRepos` throws an exception type `_run` does not
/// handle specifically, to prove `busy` still falls back to false.
class ThrowingApi extends GitHubApi {
  ThrowingApi() : super(client: MockClient((_) async => http.Response('', 500)), token: 't');

  @override
  Future<List<GitHubRepo>> listRepos() => throw StateError('boom');
}

const tokenRejected = 'GitHub rejected this token. Check it and try again.';
/// Fix 2: the unreachable problem's own sentence (before: "Could not reach GitHub.").
String unreachable(String why) => 'Could not reach api.github.test: $why';
const noToken = 'Enter an access token first.';
const classicWithoutRepo =
    'This classic token cannot reach private repositories. Create a fine-grained token with the button below.';
const noPush = 'You can read this repository but not push to it.';
const archived = 'This repository is archived, so nothing can be pushed to it.';
const readOnly = 'This token can read but not write. Create a token with Contents: Read and write.';
const publicHint = 'Public repository? Paste owner/repo.';
const emptyListHint =
    'This token has no private repositories. Pick one under Repository access when creating the token, or paste owner/repo.';
const differentRepository = 'alice/budget is no longer the repository this vault was created with. Create a new vault.';
const repositoryMissing =
    'Repository alice/budget was not found, or the token cannot see it. It may have been renamed or deleted.';

void main() {
  late FakeGitHub gitHub;
  late GitHubConnectController controller;

  const existing = GitHubSettings(owner: 'alice', repo: 'budget', repoId: 42, branch: 'main', folder: 'budget');

  GitHubConnectController make({http.Client? client, GitHubSettings? existing}) => GitHubConnectController(
    existing: existing,
    apiFactory: ({required token}) =>
        GitHubApi(client: client ?? gitHub.client, baseUrl: FakeGitHub.baseUrl, token: token),
  );

  /// The local calendar date of [utc], which is what the controller keeps.
  DateTime localDate(DateTime utc) {
    final local = utc.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  setUp(() {
    gitHub = FakeGitHub()..addCommit('main', {'budget/2026-09-september.yaml': 'id: p\n'});
    controller = make();
  });

  test('the default factory builds a client for the token', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final api = container.read(gitHubApiFactoryProvider)(token: 'tok');

    expect(api.token, 'tok');
    expect(api.baseUrl, GitHubApi.apiRoot);
  });

  test('starts at the token step with nothing chosen', () {
    expect(controller.step, ConnectStep.token);
    expect(controller.folder, 'budget');
    expect(controller.token, isNull);
    expect(controller.tokenExpiresAt, isNull);
    expect(controller.repos, isEmpty);
    expect(controller.visibleRepos, isEmpty);
    expect(controller.listHint, isNull);
    expect(controller.canSave, isFalse);
    expect(controller.busy, isFalse);
  });

  test('happy path: connect, pick the repository, save its settings', () async {
    await controller.connect(gitHub.validToken);

    expect(controller.connectError, isNull);
    expect(controller.step, ConnectStep.project);
    expect(controller.token, gitHub.validToken);
    expect(controller.repos.single.fullName, 'alice/budget');
    expect(controller.visibleRepos.single.fullName, 'alice/budget');
    expect(gitHub.calls, ['GET /user/repos?visibility=private&per_page=100&sort=pushed']);
    expect(controller.canSave, isFalse);

    await controller.selectRepo(controller.repos.single);

    expect(controller.connectError, isNull);
    expect(controller.step, ConnectStep.target);
    expect(controller.repo!.fullName, 'alice/budget');
    expect(controller.branches, ['main']);
    expect(controller.branch, 'main');
    expect(controller.branchIsNew, isFalse);
    expect(controller.suggestedName, 'budget');
    expect(controller.folderCheck!.kind, FolderCheckKind.periodFiles);
    expect(controller.canSave, isTrue);
    expect(controller.busy, isFalse);
    expect(controller.toSettings().toSettings(), {
      'owner': 'alice',
      'repo': 'budget',
      'repo_id': 42,
      'branch': 'main',
      'folder': 'budget',
    });
  });

  test('selecting a repository reads it, probes, lists branches, then checks the folder, in that order', () async {
    gitHub.addCommit('develop', {'budget/a.yaml': 'x'});
    await controller.connect(gitHub.validToken);
    gitHub.calls.clear();

    await controller.selectRepo(controller.repos.single);

    expect(gitHub.calls.take(4), [
      'GET /repos/alice/budget',
      'POST /repos/alice/budget/git/blobs',
      'GET /repos/alice/budget/branches?per_page=100',
      'GET /repos/alice/budget/git/ref/heads/main',
    ]);
    expect(gitHub.calls[4], startsWith('GET /repos/alice/budget/git/trees/${gitHub.head('main')}'));
    expect(gitHub.calls, hasLength(5));
    expect(controller.branches, ['develop', 'main']);
    expect(controller.branch, 'main', reason: 'the default branch is preselected');
    expect(gitHub.commitMessages, isEmpty, reason: 'the write probe makes no commit');
  });

  test('connect trims the pasted token', () async {
    gitHub.validToken = 'tok';
    final sent = <String?>[];
    final built = <String>[];
    controller = GitHubConnectController(
      apiFactory: ({required token}) {
        built.add(token);
        return GitHubApi(client: recording(gitHub.client, sent), baseUrl: FakeGitHub.baseUrl, token: token);
      },
    );

    await controller.connect('  tok \n');

    expect(controller.connectError, isNull);
    expect(controller.token, 'tok');
    expect(built, ['tok']);

    await controller.selectRepo(controller.repos.single);

    expect(controller.step, ConnectStep.target);
    expect(sent, isNotEmpty);
    expect(sent, everyElement('Bearer tok'));
  });

  test('an empty token asks for one and sends nothing', () async {
    for (final blank in ['', '   ', ' \n']) {
      await controller.connect(blank);
      expect(connectErrorText(controller.connectError), noToken, reason: "'$blank'");
      expect(controller.step, ConnectStep.token);
      expect(controller.token, isNull);
    }

    controller = make(existing: existing);
    await controller.verifyReplacementToken('  ');
    expect(connectErrorText(controller.connectError), noToken);
    expect(controller.token, isNull);
    expect(controller.canSave, isFalse);

    expect(gitHub.calls, isEmpty);
  });

  test('a rejected token', () async {
    await controller.connect('wrong');

    expect(connectErrorText(controller.connectError), tokenRejected);
    expect(controller.step, ConnectStep.token);
    expect(controller.token, isNull);
    expect(controller.tokenExpiresAt, isNull);
    expect(controller.busy, isFalse);
  });

  test('an unreachable GitHub', () async {
    gitHub.throwOnRequest[''] = const SocketException('connection refused');

    await controller.connect(gitHub.validToken);

    expect(connectErrorText(controller.connectError), unreachable('connection refused'));
    expect(
      controller.connectError,
      isA<ConnectRemoteFailed>().having((p) => p.problem, 'problem', isA<RemoteUnreachable>()),
    );
    expect(controller.step, ConnectStep.token);
    expect(controller.token, isNull);
  });

  test("a refusal shows GitHub's message", () async {
    gitHub.failWith['GET /user/repos'] = (403, 'Resource not accessible by personal access token');

    await controller.connect(gitHub.validToken);

    expect(connectErrorText(controller.connectError), 'Resource not accessible by personal access token');
    expect(controller.step, ConnectStep.token);
    expect(controller.token, isNull);
  });

  test('a classic token without repo is refused, one with it is not', () async {
    for (final scopes in ['gist, read:user', 'public_repo', '']) {
      gitHub.classicScopes = scopes;
      await controller.connect(gitHub.validToken);
      expect(connectErrorText(controller.connectError), classicWithoutRepo, reason: "scopes '$scopes'");
      expect(controller.step, ConnectStep.token);
      expect(controller.token, isNull);
    }

    gitHub.classicScopes = 'gist, repo';
    await controller.connect(gitHub.validToken);
    expect(controller.connectError, isNull);
    expect(controller.step, ConnectStep.project);

    // A fine-grained token sends no scopes at all.
    gitHub.classicScopes = null;
    controller = make();
    await controller.connect(gitHub.validToken);
    expect(controller.connectError, isNull);
    expect(controller.step, ConnectStep.project);
  });

  test('records the token expiry, and leaves it null without the header', () async {
    gitHub.tokenExpiration = '2027-01-09 12:00:00 UTC';
    await controller.connect(gitHub.validToken);

    final expected = localDate(DateTime.utc(2027, 1, 9, 12));
    expect(controller.tokenExpiresAt, expected);

    await controller.selectRepo(controller.repos.single);
    expect(controller.toSettings().toSettings()['token_expires_at'], formatTokenDate(expected));

    gitHub.tokenExpiration = null;
    controller = make();
    await controller.connect(gitHub.validToken);
    expect(controller.tokenExpiresAt, isNull);
    await controller.selectRepo(controller.repos.single);
    expect(controller.toSettings().toSettings().containsKey('token_expires_at'), isFalse);
  });

  test('a failed connect forgets the previous expiry', () async {
    gitHub.tokenExpiration = '2027-01-09 12:00:00 UTC';
    await controller.connect(gitHub.validToken);
    expect(controller.tokenExpiresAt, isNotNull);

    await controller.connect('wrong');

    expect(controller.tokenExpiresAt, isNull);
    expect(controller.token, isNull);
  });

  test('an empty private list shows the empty-list hint', () async {
    gitHub.isPrivate = false;

    await controller.connect(gitHub.validToken);

    expect(controller.step, ConnectStep.project);
    expect(controller.repos, isEmpty);
    expect(controller.listHint, GitHubListHint.noPrivateRepositories);
    expect(listHintText(controller.listHint), emptyListHint);
  });

  test('a list with repositories shows the public hint', () async {
    await controller.connect(gitHub.validToken);

    expect(controller.repos, isNotEmpty);
    expect(controller.listHint, GitHubListHint.publicRepository);
    expect(listHintText(controller.listHint), publicHint);
  });

  test('filter narrows by name and by full name, ignoring case, without a request', () async {
    gitHub.otherRepos
      ..add(FakeGitHub.repoEntry(id: 7, fullName: 'alice/Savings'))
      ..add(FakeGitHub.repoEntry(id: 8, fullName: 'bob/budget-2'));
    await controller.connect(gitHub.validToken);
    expect(controller.visibleRepos.map((r) => r.fullName), ['alice/budget', 'alice/Savings', 'bob/budget-2']);
    gitHub.calls.clear();

    await controller.filter('SAV');
    expect(controller.visibleRepos.map((r) => r.fullName), ['alice/Savings']);

    await controller.filter('budget');
    expect(controller.visibleRepos.map((r) => r.fullName), ['alice/budget', 'bob/budget-2']);

    await controller.filter('Bob/');
    expect(controller.visibleRepos.map((r) => r.fullName), ['bob/budget-2']);

    await controller.filter('  ');
    expect(controller.visibleRepos, hasLength(3));
    expect(controller.repos, hasLength(3), reason: 'filtering never shrinks the list itself');

    await controller.filter('nothing');
    expect(controller.visibleRepos, isEmpty);
    expect(controller.connectError, isNull);
    expect(gitHub.calls, isEmpty);
  });

  test('a pasted owner/repo outside the list resolves', () async {
    gitHub.otherRepos.add(FakeGitHub.repoEntry(id: 7, fullName: 'bob/shared-budget', private: false));
    await controller.connect(gitHub.validToken);
    expect(controller.repos.map((r) => r.fullName), ['alice/budget']);
    gitHub.calls.clear();

    await controller.filter(' bob/shared-budget ');

    expect(controller.visibleRepos.single.fullName, 'bob/shared-budget');
    expect(controller.visibleRepos.single.id, 7);
    expect(gitHub.calls, ['GET /repos/bob/shared-budget']);
    expect(controller.repos.map((r) => r.fullName), ['alice/budget'], reason: 'the list itself is unchanged');

    // A path that names nothing leaves the list empty, without an error.
    await controller.filter('bob/nothing');
    expect(controller.visibleRepos, isEmpty);
    expect(controller.connectError, isNull);

    // The repository found this way can be picked.
    await controller.filter('bob/shared-budget');
    await controller.selectRepo(controller.visibleRepos.single);
    expect(controller.step, ConnectStep.target);
    expect(controller.repo!.fullName, 'bob/shared-budget');
  });

  test('a lookup that fails for another reason than 404 is reported', () async {
    await controller.connect(gitHub.validToken);
    gitHub.failWith['GET /repos/bob/hidden'] = (403, 'Repository access blocked');

    await controller.filter('bob/hidden');

    expect(controller.visibleRepos, isEmpty);
    expect(connectErrorText(controller.connectError), 'Repository access blocked');
    expect(controller.busy, isFalse);
  });

  test('a pasted GitHub URL or clone address resolves', () async {
    // Public, so the private list does not hold it and only a lookup finds it.
    gitHub.isPrivate = false;
    await controller.connect(gitHub.validToken);
    expect(controller.repos, isEmpty);

    for (final pasted in [
      'https://github.com/alice/budget',
      'github.com/alice/budget/',
      'alice/budget.git',
      'http://github.com/alice/budget.git',
      '  HTTPS://GitHub.com/alice/budget/  ',
    ]) {
      gitHub.calls.clear();
      await controller.filter(pasted);
      expect(controller.visibleRepos.single.fullName, 'alice/budget', reason: pasted);
      expect(gitHub.calls, ['GET /repos/alice/budget'], reason: pasted);
    }
  });

  test('a pasted GitHub URL or clone address matches a repository already in the list', () async {
    await controller.connect(gitHub.validToken);
    gitHub.calls.clear();

    for (final pasted in ['https://github.com/alice/budget', 'github.com/alice/budget/', 'alice/budget.git']) {
      await controller.filter(pasted);
      expect(controller.visibleRepos.single.fullName, 'alice/budget', reason: pasted);
    }
    expect(gitHub.calls, isEmpty, reason: 'a match in the list needs no lookup');
  });

  test('only something shaped like owner/repo is looked up', () async {
    await controller.connect(gitHub.validToken);
    gitHub.calls.clear();

    for (final typed in ['nothing', 'a/b/c', '/repo', 'owner/', 'alice/..', '../x', 'my owner/repo']) {
      await controller.filter(typed);
      expect(controller.visibleRepos, isEmpty, reason: typed);
    }
    expect(gitHub.calls, isEmpty);
  });

  test('a lookup superseded before its timer fires sends nothing and does not hang', () async {
    await controller.connect(gitHub.validToken);
    gitHub.calls.clear();

    final first = controller.filter('bob/first').timeout(const Duration(seconds: 2));
    final second = controller.filter('bob/second').timeout(const Duration(seconds: 2));
    await Future.wait([first, second]);

    expect(gitHub.calls, ['GET /repos/bob/second']);
  });

  test('a slow lookup for an earlier query never replaces the newer one', () async {
    gitHub.otherRepos
      ..add(FakeGitHub.repoEntry(id: 7, fullName: 'bob/old-one', private: false))
      ..add(FakeGitHub.repoEntry(id: 8, fullName: 'bob/new-one', private: false));
    final gate = Completer<void>();
    controller = make(
      client: pausing(gitHub.client, when: (r) => r.url.path == '/repos/bob/old-one', gate: gate),
    );
    await controller.connect(gitHub.validToken);

    final first = controller.filter('bob/old-one');
    await Future<void>.delayed(const Duration(milliseconds: 350));
    expect(controller.busy, isTrue, reason: 'the first lookup is out, held at the server');

    await controller.filter('bob/new-one');
    expect(controller.visibleRepos.single.name, 'new-one');

    // The paused answer is stale now and must not replace the newer one.
    gate.complete();
    await first;
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(controller.visibleRepos.single.name, 'new-one');
    expect(controller.busy, isFalse);
  });

  test('typing again drops a lookup whose answer has not come yet', () async {
    gitHub.otherRepos.add(FakeGitHub.repoEntry(id: 7, fullName: 'bob/shared', private: false));
    final gate = Completer<void>();
    controller = make(
      client: pausing(gitHub.client, when: (r) => r.url.path == '/repos/bob/shared', gate: gate),
    );
    await controller.connect(gitHub.validToken);

    final lookup = controller.filter('bob/shared');
    await Future<void>.delayed(const Duration(milliseconds: 350));
    await controller.filter('budget');
    expect(controller.visibleRepos.single.fullName, 'alice/budget');

    gate.complete();
    await lookup;
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(controller.visibleRepos.single.fullName, 'alice/budget', reason: 'the old lookup found bob/shared');
  });

  test('a lookup awaited across dispose does not hang', () async {
    await controller.connect(gitHub.validToken);

    final pending = controller.filter('bob/shared');
    controller.dispose();

    await pending.timeout(const Duration(seconds: 1));
  });

  test('a disposed controller ignores a lookup finishing later', () async {
    gitHub.otherRepos.add(FakeGitHub.repoEntry(id: 7, fullName: 'bob/shared', private: false));
    final gate = Completer<void>();
    controller = make(
      client: pausing(gitHub.client, when: (r) => r.url.path == '/repos/bob/shared', gate: gate),
    );
    await controller.connect(gitHub.validToken);

    final future = controller.filter('bob/shared').timeout(const Duration(seconds: 2));
    await Future<void>.delayed(const Duration(milliseconds: 350));
    controller.dispose();
    gate.complete();

    // Must resolve without throwing: notifyListeners() must not fire on a
    // disposed ChangeNotifier once the paused request finally answers.
    await future;
  });

  test('an archived repository is refused before the write probe', () async {
    await controller.connect(gitHub.validToken);
    gitHub.archived = true;

    await controller.selectRepo(controller.repos.single);

    expect(connectErrorText(controller.connectError), archived);
    expect(controller.step, ConnectStep.project);
    expect(controller.repo, isNull);
    expect(controller.canSave, isFalse);
    expect(gitHub.calls.where((c) => c.startsWith('POST')), isEmpty);
  });

  test('an archived repository found by owner/repo is refused', () async {
    gitHub.archived = true;
    await controller.connect(gitHub.validToken);
    expect(controller.repos, isEmpty, reason: 'the list leaves archived repositories out');
    await controller.filter('alice/budget');
    expect(controller.visibleRepos.single.fullName, 'alice/budget', reason: 'the lookup reads it by name');

    await controller.selectRepo(controller.visibleRepos.single);

    expect(connectErrorText(controller.connectError), archived);
    expect(controller.step, ConnectStep.project);
  });

  test('a repository without push permission is refused before the write probe', () async {
    await controller.connect(gitHub.validToken);
    // The list said push; the repository itself, read again, says no.
    gitHub.canPush = false;

    await controller.selectRepo(controller.repos.single);

    expect(connectErrorText(controller.connectError), noPush);
    expect(controller.step, ConnectStep.project);
    expect(controller.repo, isNull);
    expect(controller.canSave, isFalse);
    expect(gitHub.calls.where((c) => c.startsWith('POST')), isEmpty);
  });

  test('a read-only token is caught by the write probe', () async {
    // permissions.push stays true for it: it describes the account.
    await controller.connect(gitHub.readOnlyToken);
    expect(controller.step, ConnectStep.project);

    await controller.selectRepo(controller.repos.single);

    expect(connectErrorText(controller.connectError), readOnly);
    expect(controller.step, ConnectStep.project);
    expect(controller.repo, isNull);
    expect(controller.canSave, isFalse);
    expect(gitHub.calls.last, 'POST /repos/alice/budget/git/blobs', reason: 'nothing after the refused probe');

    // The same repository with a token that can write goes through.
    controller = make();
    await controller.connect(gitHub.validToken);
    await controller.selectRepo(controller.repos.single);
    expect(controller.connectError, isNull);
    expect(controller.step, ConnectStep.target);
  });

  test('an inconclusive write probe continues', () async {
    gitHub.failWith['POST /repos/alice/budget/git/blobs'] = (500, 'Server Error');
    await controller.connect(gitHub.validToken);

    await controller.selectRepo(controller.repos.single);

    expect(controller.connectError, isNull);
    expect(controller.step, ConnectStep.target);
  });

  test('a redirect on the write probe is inconclusive too', () async {
    controller = make(
      client: MockClient((request) async {
        if (request.method == 'POST' && request.url.path == '/repos/alice/budget/git/blobs') {
          return http.Response('', 307, headers: {'location': '/repositories/42/git/blobs'});
        }
        return forward(gitHub.client, request);
      }),
    );
    await controller.connect(gitHub.validToken);

    await controller.selectRepo(controller.repos.single);

    expect(controller.connectError, isNull);
    expect(controller.step, ConnectStep.target);
  });

  test('a redirect after the token was accepted is shown as where GitHub sent the request', () async {
    await controller.connect(gitHub.validToken);
    gitHub.renamedTo = 'alice/money';

    await controller.selectRepo(controller.repos.single);

    expect(connectErrorText(controller.connectError), 'GitHub redirects to https://api.github.test/repositories/42.');
    expect(controller.step, ConnectStep.project);
  });

  test('a redirect without a Location says so', () async {
    var redirecting = false;
    controller = make(
      client: MockClient((request) async {
        if (redirecting && request.url.path == '/repos/alice/budget') return http.Response('', 302);
        return forward(gitHub.client, request);
      }),
    );
    await controller.connect(gitHub.validToken);
    redirecting = true;

    await controller.selectRepo(controller.repos.single);

    expect(connectErrorText(controller.connectError), 'GitHub answered HTTP 302 without saying where to.');
    expect(controller.step, ConnectStep.project);
  });

  test('an error answer without a message is shown as its status', () async {
    var failing = false;
    controller = make(
      client: MockClient((request) async {
        if (failing && request.url.path == '/repos/alice/budget') return http.Response('', 500);
        return forward(gitHub.client, request);
      }),
    );
    await controller.connect(gitHub.validToken);
    failing = true;

    await controller.selectRepo(controller.repos.single);

    expect(connectErrorText(controller.connectError), 'HTTP 500');
    expect(controller.step, ConnectStep.project);
  });

  test('a malformed answer to a repository read is shown as GitHub\'s unexpected answer', () async {
    var garbled = false;
    controller = make(
      client: MockClient((request) async {
        if (garbled && request.url.path == '/repos/alice/budget') return http.Response('<html>Sign in</html>', 200);
        return forward(gitHub.client, request);
      }),
    );
    await controller.connect(gitHub.validToken);
    garbled = true;

    await controller.selectRepo(controller.repos.single);

    const prefix = 'Unexpected answer from GitHub: ';
    expect(connectErrorText(controller.connectError), startsWith(prefix));
    expect(connectErrorText(controller.connectError)!.length, greaterThan(prefix.length), reason: 'what the parser reported follows');
    expect(controller.step, ConnectStep.project);
  });

  test('a malformed folder answer is shown as the check\'s error', () async {
    var garbled = false;
    controller = make(
      client: MockClient((request) async {
        if (garbled && request.url.path.contains('/git/trees/')) return http.Response('<html>Sign in</html>', 200);
        return forward(gitHub.client, request);
      }),
    );
    await controller.connect(gitHub.validToken);
    await controller.selectRepo(controller.repos.single);
    garbled = true;

    await controller.setFolder('budget');

    expect(controller.folderCheck!.kind, FolderCheckKind.error);
    expect(folderCheckEnglish(controller.folderCheck), startsWith('Unexpected answer from GitHub: '));
    expect(controller.connectError, isNull);
  });

  test('every action clears the last error', () async {
    await controller.connect(gitHub.validToken);
    gitHub.canPush = false;
    await controller.selectRepo(controller.repos.single);
    expect(connectErrorText(controller.connectError), noPush);

    await controller.filter('');

    expect(controller.connectError, isNull);
  });

  test('an empty repository proceeds with the default branch to create', () async {
    gitHub = FakeGitHub();
    controller = make();
    await controller.connect(gitHub.validToken);

    await controller.selectRepo(controller.repos.single);

    expect(gitHub.calls, contains('POST /repos/alice/budget/git/blobs'));
    expect(gitHub.calls.where((c) => c.contains('/git/trees/')), isEmpty, reason: 'there is no head to list');
    expect(controller.connectError, isNull, reason: 'the probe answers 409: unknown, not refused');
    expect(controller.step, ConnectStep.target);
    expect(controller.branches, ['main']);
    expect(controller.branch, 'main');
    expect(controller.branchIsNew, isTrue);
    expect(controller.folderCheck!.kind, FolderCheckKind.newRepository);
    expect(controller.canSave, isTrue);
    expect(controller.toSettings().branch, 'main');
  });

  test('an empty repository whose default branch is not main offers that one', () async {
    gitHub = FakeGitHub()..defaultBranch = 'trunk';
    controller = make();
    await controller.connect(gitHub.validToken);

    await controller.selectRepo(controller.repos.single);

    expect(controller.branches, ['trunk']);
    expect(controller.branch, 'trunk');
    expect(controller.branchIsNew, isTrue);
  });

  test('when the default branch is not among the branches, the first one is chosen', () async {
    gitHub = FakeGitHub()
      ..defaultBranch = 'trunk'
      ..addCommit('develop', {'budget/a.yaml': 'x'})
      ..addCommit('main', {'budget/a.yaml': 'x'});
    controller = make();
    await controller.connect(gitHub.validToken);

    await controller.selectRepo(controller.repos.single);

    expect(controller.branches, ['develop', 'main']);
    expect(controller.branch, 'develop');
    expect(controller.branchIsNew, isFalse);
  });

  test('each folder-check outcome', () async {
    gitHub = FakeGitHub()
      ..addCommit('main', {
        'budget/2026-01-january.yaml': 'a',
        'budget/2026-05-may.yaml': 'b',
        'budget/2026-05-may.conflict-2026-05-02-1200.yaml': 'c',
        'budget/notes.md': 'd',
        'budget/archive/2025-12-december.yaml': 'e',
        'notes/readme.md': 'f',
      });
    controller = make();
    await controller.connect(gitHub.validToken);
    await controller.selectRepo(controller.repos.single);

    final found = controller.folderCheck!;
    expect(found.kind, FolderCheckKind.periodFiles);
    expect(found.count, 2, reason: 'a conflict copy, a note and a subfolder are not period files');
    expect(found.first, '2026-01-january');
    expect(found.last, '2026-05-may');
    expect(found.detail, '2026-01-january … 2026-05-may');

    await controller.setFolder('/notes/');
    expect(controller.folder, 'notes');
    expect(controller.folderCheck!.kind, FolderCheckKind.empty);

    await controller.setFolder('nowhere');
    expect(controller.folderCheck!.kind, FolderCheckKind.missing);

    await controller.setFolder('budget/notes.md');
    expect(controller.folderCheck!.kind, FolderCheckKind.error);
    expect(folderCheckEnglish(controller.folderCheck), "'budget/notes.md' is a file, not a folder.");

    gitHub.failWith['/repos/alice/budget/git/trees'] = (403, 'forced 403');
    await controller.setFolder('budget');
    expect(controller.folderCheck!.kind, FolderCheckKind.error);
    expect(folderCheckEnglish(controller.folderCheck), 'forced 403');
    expect(controller.connectError, isNull);
  });

  test('the repository root is checked when the folder is empty', () async {
    gitHub = FakeGitHub()..addCommit('main', {'2026-03-march.yaml': 'a', 'budget/2026-09-september.yaml': 'b'});
    controller = make();
    await controller.connect(gitHub.validToken);
    await controller.selectRepo(controller.repos.single);

    await controller.setFolder('');

    expect(controller.folder, '');
    expect(controller.folderCheck!.kind, FolderCheckKind.periodFiles);
    expect(controller.folderCheck!.count, 1);
    expect(gitHub.calls.last, 'GET /repos/alice/budget/git/trees/${gitHub.head('main')}');
  });

  test('a truncated listing is an error, never a count', () async {
    await controller.connect(gitHub.validToken);
    gitHub.truncateTrees = true;

    await controller.selectRepo(controller.repos.single);

    expect(controller.folderCheck!.kind, FolderCheckKind.error);
    expect(folderCheckEnglish(controller.folderCheck), "GitHub listed 'budget' only in part, so FlatPlan will not sync it.");
  });

  test('a branch that is gone shows in the folder status', () async {
    await controller.connect(gitHub.validToken);
    await controller.selectRepo(controller.repos.single);

    controller.selectBranch('vanished');
    await pumpEventQueue();

    expect(controller.folderCheck!.kind, FolderCheckKind.error);
    expect(folderCheckEnglish(controller.folderCheck), "Branch 'vanished' was not found in alice/budget.");
    expect(controller.connectError, isNull);
  });

  test('folder check follows the chosen branch', () async {
    gitHub.addCommit('develop', {'budget/2026-01-january.yaml': 'a', 'budget/2026-02-february.yaml': 'b'});
    await controller.connect(gitHub.validToken);
    await controller.selectRepo(controller.repos.single);
    expect(controller.folderCheck!.count, 1);

    controller.selectBranch('develop');
    await pumpEventQueue();

    expect(controller.branch, 'develop');
    expect(gitHub.calls, contains('GET /repos/alice/budget/git/ref/heads/develop'));
    expect(controller.folderCheck!.count, 2);
    expect(controller.toSettings().branch, 'develop');
  });

  test('a failed folder check shows in the folder status, and a good retry leaves no error', () async {
    var offline = false;
    controller = make(
      client: MockClient((request) async {
        if (offline && request.url.path.contains('/git/')) throw const SocketException('network down');
        return forward(gitHub.client, request);
      }),
    );
    await controller.connect(gitHub.validToken);
    await controller.selectRepo(controller.repos.single);

    offline = true;
    await controller.setFolder('budget');
    expect(controller.folderCheck!.kind, FolderCheckKind.error, reason: 'no spinner outlives the check');
    expect(folderCheckEnglish(controller.folderCheck), unreachable('network down'));
    expect(controller.connectError, isNull);

    offline = false;
    await controller.setFolder('budget');
    expect(controller.connectError, isNull);
    expect(controller.folderCheck!.kind, FolderCheckKind.periodFiles);
    expect(controller.folderCheck!.count, 1);

    // A token rejected meanwhile is a folder status too.
    gitHub.failWith['/repos/alice/budget/git/ref'] = (401, 'Bad credentials');
    controller.selectBranch('main');
    await pumpEventQueue();
    expect(controller.folderCheck!.kind, FolderCheckKind.error);
    expect(folderCheckEnglish(controller.folderCheck), tokenRejected);
    expect(controller.connectError, isNull);
    expect(controller.busy, isFalse);
  });

  test('a slow check of a previous folder does not overwrite the current one', () async {
    gitHub = FakeGitHub()..addCommit('main', {'old/2026-01-january.yaml': 'a', 'notes/readme.md': 'b'});
    final gate = Completer<void>();
    controller = make(
      client: pausing(gitHub.client, when: (r) => Uri.decodeComponent(r.url.path).endsWith(':old'), gate: gate),
    );
    await controller.connect(gitHub.validToken);
    await controller.selectRepo(controller.repos.single);

    final slow = controller.setFolder('old');
    await controller.setFolder('notes');
    expect(controller.folderCheck!.kind, FolderCheckKind.empty);

    gate.complete();
    await slow;

    expect(controller.folder, 'notes');
    expect(controller.folderCheck!.kind, FolderCheckKind.empty);
  });

  test('toSettings follows the folder field as it is typed', () async {
    await controller.connect(gitHub.validToken);
    expect(controller.canSave, isFalse);
    await controller.selectRepo(controller.repos.single);
    controller.updateFolder(' money/2026/ ');

    expect(controller.canSave, isTrue);
    expect(controller.toSettings().toSettings(), {
      'owner': 'alice',
      'repo': 'budget',
      'repo_id': 42,
      'branch': 'main',
      'folder': 'money/2026',
    });
  });

  test('a slow answer for an earlier pick never replaces the current one', () async {
    gitHub.otherRepos.add(FakeGitHub.repoEntry(id: 7, fullName: 'alice/other'));
    final gate = Completer<void>();
    controller = make(
      client: pausing(gitHub.client, when: (r) => r.method == 'GET' && r.url.path == '/repos/alice/budget', gate: gate),
    );
    await controller.connect(gitHub.validToken);
    final budget = controller.repos.singleWhere((r) => r.name == 'budget');
    final other = controller.repos.singleWhere((r) => r.name == 'other');

    // The first pick's read of alice/budget is held until the second pick
    // has landed.
    final first = controller.selectRepo(budget);
    await controller.selectRepo(other);
    expect(controller.repo!.fullName, 'alice/other');
    gate.complete();
    await first;

    expect(controller.step, ConnectStep.target);
    expect(controller.repo!.fullName, 'alice/other');
    expect(controller.suggestedName, 'other');
    expect(controller.connectError, isNull);
    expect(controller.busy, isFalse);
    expect(controller.toSettings().toSettings()['repo_id'], 7);
  });

  test('busy stays true while an overlapping lookup finishes before a slower selection', () async {
    final gate = Completer<void>();
    controller = make(
      client: pausing(gitHub.client, when: (r) => r.url.path.endsWith('/branches'), gate: gate),
    );
    await controller.connect(gitHub.validToken);

    final selecting = controller.selectRepo(controller.repos.single);
    await Future<void>.delayed(Duration.zero);
    expect(controller.busy, isTrue);

    await controller.filter('bob/nothing');
    expect(controller.busy, isTrue, reason: 'selectRepo is still awaiting the paused branches call');

    gate.complete();
    await selecting;
    expect(controller.busy, isFalse);
  });

  test('back during a repository selection does not reach the location step', () async {
    final gate = Completer<void>();
    controller = make(
      client: pausing(gitHub.client, when: (r) => r.url.path.endsWith('/branches'), gate: gate),
    );
    await controller.connect(gitHub.validToken);

    final selecting = controller.selectRepo(controller.repos.single);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    controller.back();
    gate.complete();
    await selecting;

    expect(controller.step, ConnectStep.token);
    expect(controller.repo, isNull);
    expect(controller.branch, isNull);
    expect(controller.canSave, isFalse);
  });

  test('back during a folder check leaves the location step without a stale result', () async {
    var hold = false;
    final gate = Completer<void>();
    controller = make(
      client: pausing(gitHub.client, when: (r) => hold && r.url.path.contains('/git/ref/'), gate: gate),
    );
    await controller.connect(gitHub.validToken);
    await controller.selectRepo(controller.repos.single);

    hold = true;
    final pending = controller.setFolder('budget');
    await Future<void>.delayed(Duration.zero);
    expect(controller.busy, isTrue);
    expect(controller.folderCheck!.kind, FolderCheckKind.checking);

    controller.back();
    expect(controller.step, ConnectStep.project);

    gate.complete();
    await pending;
    expect(controller.step, ConnectStep.project);
    expect(controller.folderCheck, isNull);
  });

  test('back from the location step returns to the repository list, keeping the token and repository', () async {
    gitHub.tokenExpiration = '2027-01-09 12:00:00 UTC';
    await controller.connect(gitHub.validToken);
    await controller.selectRepo(controller.repos.single);
    expect(controller.step, ConnectStep.target);

    controller.back();

    expect(controller.step, ConnectStep.project);
    expect(controller.token, gitHub.validToken);
    expect(controller.tokenExpiresAt, isNotNull);
    expect(controller.repos, isNotEmpty);
    expect(controller.visibleRepos, isNotEmpty);
    expect(controller.listHint, GitHubListHint.publicRepository);
    expect(listHintText(controller.listHint), publicHint);
    expect(controller.repo, isNotNull);
    expect(controller.folderCheck, isNull);
    expect(controller.canSave, isFalse);
  });

  test('back from the repository list returns to the token step and drops the connection', () async {
    gitHub.tokenExpiration = '2027-01-09 12:00:00 UTC';
    await controller.connect(gitHub.validToken);
    expect(controller.step, ConnectStep.project);

    controller.back();

    expect(controller.step, ConnectStep.token);
    expect(controller.token, isNull);
    expect(controller.tokenExpiresAt, isNull);
    expect(controller.repos, isEmpty);
    expect(controller.visibleRepos, isEmpty);
    expect(controller.listHint, isNull);
    expect(controller.repo, isNull);
    expect(controller.canSave, isFalse);
  });

  test('back on the token step is a no-op', () {
    controller.back();
    expect(controller.step, ConnectStep.token);
  });

  test('back from the repository list drops a lookup still in flight', () async {
    gitHub.otherRepos.add(FakeGitHub.repoEntry(id: 7, fullName: 'bob/shared', private: false));
    final gate = Completer<void>();
    controller = make(
      client: pausing(gitHub.client, when: (r) => r.url.path == '/repos/bob/shared', gate: gate),
    );
    await controller.connect(gitHub.validToken);

    final lookup = controller.filter('bob/shared');
    await Future<void>.delayed(const Duration(milliseconds: 350));
    controller.back();
    gate.complete();
    await lookup;
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(controller.step, ConnectStep.token);
    expect(controller.visibleRepos, isEmpty);
  });

  test('of two overlapping connects, the later one wins', () async {
    final gate = Completer<void>();
    var requests = 0;
    // Only the first request is held; the second connect goes straight through.
    controller = make(
      client: pausing(gitHub.client, when: (_) => ++requests == 1, gate: gate),
    );

    final first = controller.connect(gitHub.validToken);
    await Future<void>.delayed(Duration.zero);
    await controller.connect('wrong');
    expect(connectErrorText(controller.connectError), tokenRejected);

    gate.complete();
    await first;

    expect(controller.step, ConnectStep.token);
    expect(controller.token, isNull, reason: 'the earlier, slower answer must not become the connection');
    expect(connectErrorText(controller.connectError), tokenRejected);
    expect(controller.repos, isEmpty);
    expect(controller.busy, isFalse);
  });

  test('back from the repository list drops a connect-time answer still in flight', () async {
    // Back leaves the repository list, so a connect started again from the token
    // step and then abandoned must not resurrect it.
    final gate = Completer<void>();
    var requests = 0;
    controller = make(
      client: pausing(gitHub.client, when: (_) => ++requests == 2, gate: gate),
    );
    await controller.connect(gitHub.validToken);
    expect(controller.step, ConnectStep.project);

    final again = controller.connect(gitHub.validToken);
    await Future<void>.delayed(Duration.zero);
    controller.back();
    expect(controller.step, ConnectStep.token);
    gate.complete();
    await again;

    expect(controller.step, ConnectStep.token);
    expect(controller.token, isNull);
    expect(controller.repos, isEmpty);
  });

  test('an untyped failure is reported instead of escaping _run', () async {
    final busyHistory = <bool>[];
    controller = GitHubConnectController(apiFactory: ({required token}) => ThrowingApi());
    controller.addListener(() => busyHistory.add(controller.busy));

    await controller.connect('t');

    expect(connectErrorText(controller.connectError), contains('Unexpected error'));
    expect(controller.busy, isFalse);
    expect(busyHistory.last, isFalse);
  });

  test('the edit form starts at the location step with the stored repository', () {
    controller = make(existing: existing);

    expect(controller.step, ConnectStep.target);
    expect(controller.repo!.fullName, 'alice/budget');
    expect(controller.repo!.id, 42);
    expect(controller.branch, 'main');
    expect(controller.branches, ['main']);
    expect(controller.folder, 'budget');
    expect(controller.canSave, isFalse, reason: 'no token verified yet');
  });

  test('verifyReplacementToken accepts a token for the same repository and updates the expiry', () async {
    gitHub.tokenExpiration = '2027-01-09 12:00:00 UTC';
    controller = make(existing: existing);

    await controller.verifyReplacementToken(gitHub.validToken);

    expect(controller.connectError, isNull);
    expect(controller.token, gitHub.validToken);
    expect(controller.tokenExpiresAt, localDate(DateTime.utc(2027, 1, 9, 12)));
    expect(controller.canSave, isTrue);
    expect(gitHub.calls, [
      'GET /user/repos?visibility=private&per_page=100&sort=pushed',
      'GET /repos/alice/budget',
      'POST /repos/alice/budget/git/blobs',
    ]);
    expect(gitHub.commitMessages, isEmpty);
    expect(controller.toSettings().repoId, 42);
    expect(controller.toSettings().folder, 'budget');
    expect(controller.toSettings().tokenExpiresAt, localDate(DateTime.utc(2027, 1, 9, 12)));

    // A token that never expires clears the date.
    gitHub.tokenExpiration = null;
    await controller.verifyReplacementToken(gitHub.validToken);
    expect(controller.token, gitHub.validToken);
    expect(controller.tokenExpiresAt, isNull);
  });

  test('verifyReplacementToken keeps the expiry the listing reported when the write probe carries none', () async {
    gitHub.tokenExpiration = '2027-01-09 12:00:00 UTC';
    final inner = gitHub.client;
    // Only the probe's answer lacks the header; a later answer without it
    // would make the API forget the date it read from the listing.
    final client = MockClient((request) async {
      final response = await forward(inner, request);
      if (request.method != 'POST' || !request.url.path.endsWith('/git/blobs')) return response;
      return http.Response.bytes(
        response.bodyBytes,
        response.statusCode,
        headers: {...response.headers}..remove('github-authentication-token-expiration'),
      );
    });
    controller = make(client: client, existing: existing);

    await controller.verifyReplacementToken(gitHub.validToken);

    expect(controller.connectError, isNull);
    expect(controller.token, gitHub.validToken);
    expect(controller.tokenExpiresAt, localDate(DateTime.utc(2027, 1, 9, 12)));
    expect(controller.toSettings().tokenExpiresAt, localDate(DateTime.utc(2027, 1, 9, 12)));
    expect(gitHub.calls.last, 'POST /repos/alice/budget/git/blobs');
  });

  test('verifyReplacementToken trims the token', () async {
    gitHub.validToken = 'tok';
    final sent = <String?>[];
    controller = GitHubConnectController(
      existing: existing,
      apiFactory: ({required token}) =>
          GitHubApi(client: recording(gitHub.client, sent), baseUrl: FakeGitHub.baseUrl, token: token),
    );

    await controller.verifyReplacementToken(' tok\n');

    expect(controller.connectError, isNull);
    expect(controller.token, 'tok');
    expect(sent, isNotEmpty);
    expect(sent, everyElement('Bearer tok'));
  });

  test('verifyReplacementToken refuses a token whose repository id differs', () async {
    controller = make(existing: existing);
    gitHub.repoId = 77;

    await controller.verifyReplacementToken(gitHub.validToken);

    expect(connectErrorText(controller.connectError), differentRepository);
    expect(controller.token, isNull);
    expect(controller.tokenExpiresAt, isNull);
    expect(controller.canSave, isFalse);
    expect(gitHub.calls.where((c) => c.startsWith('POST')), isEmpty, reason: 'refused before the write probe');
  });

  test('a replacement token is checked like a new one', () async {
    controller = make(existing: existing);

    await controller.verifyReplacementToken('wrong');
    expect(connectErrorText(controller.connectError), tokenRejected);
    expect(controller.token, isNull);

    gitHub.classicScopes = 'gist';
    await controller.verifyReplacementToken(gitHub.validToken);
    expect(connectErrorText(controller.connectError), classicWithoutRepo);
    expect(controller.token, isNull);
    gitHub.classicScopes = null;

    gitHub.throwOnRequest[''] = const SocketException('network down');
    await controller.verifyReplacementToken(gitHub.validToken);
    expect(connectErrorText(controller.connectError), unreachable('network down'));
    expect(controller.token, isNull);
    gitHub.throwOnRequest.clear();

    await controller.verifyReplacementToken(gitHub.readOnlyToken);
    expect(connectErrorText(controller.connectError), readOnly);
    expect(controller.token, isNull);
    expect(controller.canSave, isFalse);

    await controller.verifyReplacementToken(gitHub.validToken);
    expect(controller.connectError, isNull);
    expect(controller.token, gitHub.validToken);
  });

  test('a replacement token that cannot see the stored repository says so', () async {
    controller = make(existing: existing);
    // The token sees zed/budget, not alice/budget.
    gitHub.owner = 'zed';

    await controller.verifyReplacementToken(gitHub.validToken);

    expect(connectErrorText(controller.connectError), repositoryMissing);
    expect(controller.token, isNull);
  });

  test('a replacement token for an empty repository is accepted: the probe cannot tell', () async {
    gitHub = FakeGitHub();
    controller = make(existing: existing);

    await controller.verifyReplacementToken(gitHub.validToken);

    expect(controller.connectError, isNull);
    expect(controller.token, gitHub.validToken);
  });
}
