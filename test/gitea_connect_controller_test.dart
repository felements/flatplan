import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flatplan/src/providers/connect_problem.dart';
import 'package:flatplan/src/providers/gitea_connect_controller.dart';
import 'package:flatplan/src/providers/remote_connect.dart';
import 'package:flatplan/src/sync/gitea/gitea_api.dart';
import 'package:flatplan/src/sync/gitea/gitea_settings.dart';
import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'helpers/connect_english.dart';
import 'sync/gitea/fake_gitea.dart';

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
http.Client pausing(
  http.Client inner, {
  required bool Function(http.Request) when,
  required Completer<void> gate,
}) {
  return MockClient((request) async {
    if (when(request)) await gate.future;
    return forward(inner, request);
  });
}

/// Fails the first request with a handshake error, then forwards to [inner].
http.Client handshakeFailsOnce(http.Client inner) {
  var calls = 0;
  return MockClient((request) async {
    if (++calls == 1) throw const HandshakeException('untrusted');
    return forward(inner, request);
  });
}

/// A [GiteaApi] whose `version` throws an exception type `_run` does not
/// handle specifically, to prove `busy` still falls back to false.
class ThrowingApi extends GiteaApi {
  ThrowingApi()
    : super(
        client: MockClient((_) async => http.Response('', 500)),
        baseUrl: 'https://example.test',
        token: 't',
      );

  @override
  Future<String> version() => throw StateError('boom');
}

const tokenRejected = 'The server rejected this token. Check it and try again.';
const noPush = 'You can read this repository but not push to it.';
const readOnly = 'This token can read but not write. Create a token with Repository: Read and Write.';
const archived = 'This repository is archived, so nothing can be pushed to it.';
const noToken = 'Enter an access token first.';

void main() {
  late FakeGitea gitea;
  late GiteaConnectController controller;

  const existing = GiteaSettings(
    baseUrl: FakeGitea.baseUrl,
    owner: 'alice',
    repo: 'budget',
    repoId: 42,
    branch: 'main',
    folder: 'budget',
  );

  GiteaConnectController make({http.Client? client, CertificateRejected? offer, GiteaSettings? existing}) {
    var offered = false;
    return GiteaConnectController(
      existing: existing,
      apiFactory: ({required settings, required token}) => GiteaApi(
        client: client ?? gitea.client,
        baseUrl: settings.baseUrl,
        token: token,
        takeRejectedCertificate: () {
          if (offer == null || offered) return null;
          offered = true;
          return offer;
        },
      ),
    );
  }

  setUp(() {
    gitea = FakeGitea();
    controller = make()..setBaseUrl(FakeGitea.baseUrl);
  });

  test('the default factory builds a pinned client for the vault', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final api = container.read(giteaApiFactoryProvider)(settings: existing, token: 'tok');

    expect(api.baseUrl, FakeGitea.baseUrl);
    expect(api.token, 'tok');
    expect(api.takeRejectedCertificate, isNotNull, reason: 'a rejected certificate becomes an offer to trust');
  });

  test('starts at the token step with no address', () {
    final fresh = make();
    expect(fresh.baseUrl, '');
    expect(fresh.step, ConnectStep.token);
    expect(fresh.folder, 'budget');
    expect(fresh.serverLabel, isNull);
    expect(fresh.canSave, isFalse);
  });

  test('connect without an address asks for one', () async {
    final fresh = make();
    await fresh.connect(gitea.validToken);
    expect(connectErrorText(fresh.connectError), 'Enter the server address first.');
    expect(fresh.step, ConnectStep.token);

    // A blank field normalises to `https://`, which names no server either.
    fresh.setBaseUrl('   ');
    await fresh.connect(gitea.validToken);
    expect(connectErrorText(fresh.connectError), 'Enter the server address first.');
    expect(gitea.calls, isEmpty);
  });

  test('an empty token is refused without a request', () async {
    for (final blank in ['', '   ']) {
      await controller.connect(blank);
      expect(connectErrorText(controller.connectError), noToken, reason: "'$blank'");
      expect(controller.step, ConnectStep.token);
      expect(controller.token, isNull);
    }

    controller = make(existing: existing);
    await controller.verifyReplacementToken('');
    expect(connectErrorText(controller.connectError), noToken);
    expect(controller.token, isNull);
    expect(controller.canSave, isFalse);

    expect(gitea.calls, isEmpty);
  });

  test('connect reaches the repository step and names the server', () async {
    await controller.connect(gitea.validToken);

    expect(controller.connectError, isNull);
    expect(controller.step, ConnectStep.project);
    expect(controller.serverLabel, 'Gitea 28.4.0');
    expect(controller.token, gitea.validToken);
    expect(controller.repos.single.fullName, 'alice/budget');
    expect(gitea.calls[0], 'GET /api/v1/version');
    expect(gitea.calls[1], contains('is_private=true'));
    expect(gitea.calls, hasLength(2));
  });

  test('a Forgejo version is labelled Forgejo', () async {
    gitea = FakeGitea(flavor: GiteaFlavor.forgejo);
    controller = make()..setBaseUrl(FakeGitea.baseUrl);

    await controller.connect(gitea.validToken);

    expect(controller.serverLabel, 'Forgejo 16.0.7');
    expect(GiteaConnectController.describeServer('1.20.1-0'), 'Forgejo 1.20.1-0');
    expect(GiteaConnectController.describeServer('1.20.6+1'), 'Forgejo 1.20.6+1');
    expect(GiteaConnectController.describeServer('1.21.0-rc1'), 'Gitea 1.21.0-rc1');
    expect(GiteaConnectController.describeServer('28.4.0'), 'Gitea 28.4.0');
    expect(GiteaConnectController.describeServer('16.0.7+gitea-1.22.0'), 'Forgejo 16.0.7');
  });

  test('isSupportedVersion accepts 1.20 and later, and every 7+ version', () {
    for (final v in ['1.20.0', '1.20.1-0', '1.20.6+1', '7.0.0', '16.0.7+gitea-1.22.0', '28.4.0']) {
      expect(GiteaConnectController.isSupportedVersion(v), isTrue, reason: v);
    }
    for (final v in ['1.19.4', '1.19.4-0']) {
      expect(GiteaConnectController.isSupportedVersion(v), isFalse, reason: v);
    }
  });

  test('an old server is refused', () async {
    gitea.version = '1.19.4';

    await controller.connect(gitea.validToken);

    expect(
      connectErrorText(controller.connectError),
      'This server runs version 1.19.4; FlatPlan needs Gitea or Forgejo 1.20 or newer.',
    );
    expect(controller.step, ConnectStep.token);
    expect(controller.token, isNull);
    expect(gitea.calls, ['GET /api/v1/version']);
  });

  test('a server without the API is named as such', () async {
    gitea.failWith['/api/v1/version'] = 404;
    await controller.connect(gitea.validToken);
    expect(connectErrorText(controller.connectError), 'No Gitea or Forgejo API found at https://git.test. Check the address.');
    expect(controller.step, ConnectStep.token);

    // A web page answering where the API should be is no API either.
    controller = make(client: MockClient((_) async => http.Response('<html></html>', 200)))
      ..setBaseUrl(FakeGitea.baseUrl);
    await controller.connect(gitea.validToken);
    expect(connectErrorText(controller.connectError), 'No Gitea or Forgejo API found at https://git.test. Check the address.');
  });

  test('a redirecting address names the target', () async {
    gitea.redirects['/api/v1/version'] = 'https://git.test/api/v1/version';
    controller = make()..setBaseUrl('http://git.test');

    await controller.connect(gitea.validToken);

    expect(connectErrorText(controller.connectError), 'The server redirects to https://git.test. Use that address instead.');
    expect(controller.step, ConnectStep.token);
    expect(controller.token, isNull);
  });

  test('an address that redirects without saying where to is no API either', () async {
    controller = make(client: MockClient((_) async => http.Response('', 302)))..setBaseUrl(FakeGitea.baseUrl);

    await controller.connect(gitea.validToken);

    expect(connectErrorText(controller.connectError), 'No Gitea or Forgejo API found at https://git.test. Check the address.');
    expect(controller.step, ConnectStep.token);
  });

  test('a redirect after the address was accepted is shown as the server\'s own', () async {
    await controller.connect(gitea.validToken);
    gitea.renamedTo = 'alice/money';

    await controller.selectRepo(controller.repos.single);

    expect(connectErrorText(controller.connectError), 'The server redirects to https://git.test/api/v1/repos/alice/money.');
    expect(controller.step, ConnectStep.project);
  });

  test('a redirect without a Location after the address was accepted says so', () async {
    var redirecting = false;
    controller = make(
      client: MockClient((request) async {
        if (redirecting && request.url.path == '/api/v1/repos/alice/budget') return http.Response('', 302);
        return forward(gitea.client, request);
      }),
    )..setBaseUrl(FakeGitea.baseUrl);
    await controller.connect(gitea.validToken);
    redirecting = true;

    await controller.selectRepo(controller.repos.single);

    expect(connectErrorText(controller.connectError), 'The server answered HTTP 302 without saying where to.');
    expect(controller.step, ConnectStep.project);
  });

  test('an unreachable server says which host and why', () async {
    gitea.throwOnRequest = const SocketException('connection refused');
    await controller.connect(gitea.validToken);
    // Fix 2: the problem's own sentence, without "Could not reach https://git.test." before it.
    expect(connectErrorText(controller.connectError), 'Could not reach git.test: connection refused');
    expect(
      controller.connectError,
      isA<ConnectRemoteFailed>().having((p) => p.problem, 'problem', isA<RemoteUnreachable>()),
    );
  });

  test('a certificate the version probe rejects is offered, not shown as an error', () async {
    const offer = CertificateRejected(host: 'git.test', subject: 'CN=git.test', fingerprint: 'AA:BB');
    controller = make(client: handshakeFailsOnce(gitea.client), offer: offer)..setBaseUrl(FakeGitea.baseUrl);

    await controller.connect(gitea.validToken);

    expect(controller.pendingCertificate, same(offer));
    expect(controller.connectError, isNull);
    expect(controller.step, ConnectStep.token);
  });

  test('a certificate offer, then trust, then success', () async {
    const offer = CertificateRejected(host: 'git.test', subject: 'CN=git.test', fingerprint: 'AA:BB');
    controller = make(client: handshakeFailsOnce(gitea.client), offer: offer)..setBaseUrl(FakeGitea.baseUrl);

    await controller.connect(gitea.validToken);
    expect(controller.pendingCertificate, same(offer));
    expect(controller.step, ConnectStep.token);
    expect(controller.certFingerprint, isNull);

    await controller.trustCertificate();
    expect(controller.pendingCertificate, isNull);
    expect(controller.certFingerprint, 'AA:BB');
    expect(controller.step, ConnectStep.project);
    expect(controller.serverLabel, 'Gitea 28.4.0');

    await controller.selectRepo(controller.repos.single);
    expect(controller.toSettings().certFingerprint, 'AA:BB');
  });

  test('a rejected token', () async {
    await controller.connect('wrong');
    expect(connectErrorText(controller.connectError), tokenRejected);
    expect(controller.step, ConnectStep.token);
    expect(controller.token, isNull);
  });

  test("a 403 shows the server's message", () async {
    gitea.failWith['/api/v1/repos/search'] = 403;
    await controller.connect(gitea.validToken);
    expect(connectErrorText(controller.connectError), 'forced 403');
    expect(controller.step, ConnectStep.token);
    expect(controller.token, isNull);
  });

  test('the first list shows private repositories only and a query adds public ones', () async {
    gitea.otherRepos.add(FakeGitea.repoEntry(id: 7, fullName: 'bob/shared-budget', private: false));

    await controller.connect(gitea.validToken);
    expect(controller.repos.map((r) => r.fullName), ['alice/budget']);

    gitea.calls.clear();
    await controller.search('budget');
    expect(controller.repos.map((r) => r.fullName), ['alice/budget', 'bob/shared-budget']);
    expect(gitea.calls, hasLength(2));
    expect(gitea.calls[0], contains('is_private=true'));
    expect(gitea.calls[1], isNot(contains('is_private')));
  });

  test('typed owner/repo resolves a repository the search missed', () async {
    gitea.searchable = false;
    await controller.connect(gitea.validToken);
    expect(controller.repos, isEmpty);

    await controller.search(' alice/budget ');

    expect(controller.repos.single.fullName, 'alice/budget');
    expect(controller.repos.single.id, 42);
    expect(gitea.calls.last, 'GET /api/v1/repos/alice/budget');

    // A path that names nothing leaves the list empty, without an error.
    await controller.search('alice/nothing');
    expect(controller.repos, isEmpty);
    expect(controller.connectError, isNull);
  });

  test('a search by owner/repo that fails for another reason than 404 is shown', () async {
    gitea.searchable = false;
    await controller.connect(gitea.validToken);
    gitea.failWith['/api/v1/repos/alice/nothing'] = 403;

    await controller.search('alice/nothing');

    expect(connectErrorText(controller.connectError), 'forced 403');
  });

  test('a malformed answer to a repository read is shown as the server\'s unexpected answer', () async {
    var garbled = false;
    controller = make(
      client: MockClient((request) async {
        if (garbled && request.url.path == '/api/v1/repos/alice/budget') {
          return http.Response('<html>Sign in</html>', 200);
        }
        return forward(gitea.client, request);
      }),
    )..setBaseUrl(FakeGitea.baseUrl);
    await controller.connect(gitea.validToken);
    garbled = true;

    await controller.selectRepo(controller.repos.single);

    expect(connectErrorText(controller.connectError), startsWith('Unexpected answer from the server: '));
    expect(connectErrorText(controller.connectError), contains('Unexpected character'));
    expect(controller.step, ConnectStep.project);
  });

  test('selecting a repository loads branches, preselects the default and checks the folder', () async {
    gitea.branches.add('develop');
    gitea.files['budget/2026-09-september.yaml'] = 'id: p\n';
    await controller.connect(gitea.validToken);

    await controller.selectRepo(controller.repos.single);

    expect(controller.connectError, isNull);
    expect(controller.step, ConnectStep.target);
    expect(controller.repo!.fullName, 'alice/budget');
    expect(controller.branches, ['main', 'develop']);
    expect(controller.branch, 'main');
    expect(controller.branchIsNew, isFalse);
    expect(controller.suggestedName, 'budget');
    expect(controller.folderCheck!.kind, FolderCheckKind.periodFiles);
    expect(controller.canSave, isTrue);
  });

  test('selecting a repository without push permission stops', () async {
    await controller.connect(gitea.validToken);
    // The search said push; the repository itself, read again, says no.
    gitea.canPush = false;

    await controller.selectRepo(controller.repos.single);

    expect(connectErrorText(controller.connectError), noPush);
    expect(controller.step, ConnectStep.project);
    expect(controller.canSave, isFalse);
    expect(gitea.calls.where((c) => c.startsWith('POST')), isEmpty);
  });

  test('a read-only token is caught before the location step', () async {
    gitea.writeScope = false;
    await controller.connect(gitea.validToken);

    await controller.selectRepo(controller.repos.single);

    expect(connectErrorText(controller.connectError), readOnly);
    expect(controller.step, ConnectStep.project);
    expect(controller.canSave, isFalse);

    // Picking again once the token can write clears the message.
    gitea.writeScope = true;
    await controller.selectRepo(controller.repos.single);
    expect(controller.connectError, isNull);
    expect(controller.step, ConnectStep.target);
  });

  test('an archived repository found by owner/repo is refused', () async {
    gitea.archived = true;
    await controller.connect(gitea.validToken);
    expect(controller.repos, isEmpty, reason: 'the search leaves archived repositories out');
    await controller.search('alice/budget');
    expect(controller.repos.single.fullName, 'alice/budget', reason: 'the typed fallback reads it by name');

    await controller.selectRepo(controller.repos.single);

    expect(connectErrorText(controller.connectError), archived);
    expect(controller.step, ConnectStep.project);
    expect(controller.repo, isNull);
    expect(controller.canSave, isFalse);
    expect(gitea.calls.where((c) => c.startsWith('POST')), isEmpty, reason: 'refused before the write probe');
  });

  test('every action clears the last error', () async {
    await controller.connect(gitea.validToken);
    gitea.canPush = false;
    await controller.selectRepo(controller.repos.single);
    expect(connectErrorText(controller.connectError), noPush);

    await controller.search('');

    expect(controller.connectError, isNull);
  });

  test('an inconclusive write probe continues', () async {
    gitea.failWith['POST /api/v1/repos/alice/budget/contents'] = 500;
    await controller.connect(gitea.validToken);

    await controller.selectRepo(controller.repos.single);

    expect(controller.connectError, isNull);
    expect(controller.step, ConnectStep.target);
  });

  test('the write probe never commits', () async {
    gitea.files['budget/2026-09-september.yaml'] = 'id: p\n';
    final before = Map.of(gitea.files);
    await controller.connect(gitea.validToken);

    await controller.selectRepo(controller.repos.single);

    expect(gitea.calls, contains('POST /api/v1/repos/alice/budget/contents'));
    expect(gitea.commitBodies.single.containsKey('files'), isFalse);
    expect(gitea.emptyCommits, 0);
    expect(gitea.commitMessages, isEmpty);
    expect(gitea.files, before);
  });

  for (final flavor in GiteaFlavor.values) {
    test('an empty repository offers its default branch as new (${flavor.name})', () async {
      gitea = FakeGitea(flavor: flavor)..empty = true;
      controller = make()..setBaseUrl(FakeGitea.baseUrl);
      await controller.connect(gitea.validToken);

      await controller.selectRepo(controller.repos.single);

      expect(controller.step, ConnectStep.target);
      expect(controller.branches, ['main']);
      expect(controller.branch, 'main');
      expect(controller.branchIsNew, isTrue);
      expect(controller.folderCheck!.kind, FolderCheckKind.newRepository);
      expect(controller.canSave, isTrue);
    });
  }

  test('folder check: period files, empty, missing, error', () async {
    gitea.files['budget/2026-01-january.yaml'] = 'a';
    gitea.files['budget/2026-05-may.yaml'] = 'b';
    gitea.files['budget/2026-05-may.conflict-2026-05-02-1200.yaml'] = 'c';
    gitea.files['budget/notes.md'] = 'd';
    gitea.files['budget/archive/2025-12-december.yaml'] = 'e';
    gitea.files['notes/readme.md'] = 'f';
    await controller.connect(gitea.validToken);
    await controller.selectRepo(controller.repos.single);

    final found = controller.folderCheck!;
    expect(found.kind, FolderCheckKind.periodFiles);
    expect(found.count, 2);
    expect(found.detail, '2026-01-january … 2026-05-may');
    expect(gitea.calls.last, 'GET /api/v1/repos/alice/budget/contents/budget?ref=main');

    await controller.setFolder('/notes/');
    expect(controller.folder, 'notes');
    expect(controller.folderCheck!.kind, FolderCheckKind.empty);

    await controller.setFolder('nowhere');
    expect(controller.folderCheck!.kind, FolderCheckKind.missing);

    await controller.setFolder('budget/notes.md');
    expect(controller.folderCheck!.kind, FolderCheckKind.error);
    expect(folderCheckEnglish(controller.folderCheck), "'budget/notes.md' is a file, not a folder.");

    gitea.failWith['/api/v1/repos/alice/budget/contents'] = 403;
    await controller.setFolder('budget');
    expect(controller.folderCheck!.kind, FolderCheckKind.error);
    expect(folderCheckEnglish(controller.folderCheck), 'forced 403');
    expect(controller.connectError, isNull);
  });

  test('a malformed folder answer is shown as the check\'s error', () async {
    var garbled = false;
    controller = make(
      client: MockClient((request) async {
        if (garbled && request.url.path.contains('/contents/')) return http.Response('<html>Sign in</html>', 200);
        return forward(gitea.client, request);
      }),
    )..setBaseUrl(FakeGitea.baseUrl);
    gitea.files['budget/2026-09-september.yaml'] = 'id: p\n';
    await controller.connect(gitea.validToken);
    await controller.selectRepo(controller.repos.single);
    garbled = true;

    await controller.setFolder('budget');

    expect(controller.folderCheck!.kind, FolderCheckKind.error);
    expect(folderCheckEnglish(controller.folderCheck), startsWith('Unexpected answer from the server: '));
    expect(controller.connectError, isNull);
  });

  test('folder check follows the chosen branch', () async {
    gitea.branches.add('develop');
    await controller.connect(gitea.validToken);
    await controller.selectRepo(controller.repos.single);

    controller.selectBranch('develop');
    await Future<void>.delayed(Duration.zero);

    expect(controller.branch, 'develop');
    expect(gitea.calls.last, 'GET /api/v1/repos/alice/budget/contents/budget?ref=develop');
  });

  test('a failed folder check shows in the folder status, and a good retry leaves no error', () async {
    gitea.files['budget/2026-09-september.yaml'] = 'id: p\n';
    var offline = false;
    controller = make(
      client: MockClient((request) async {
        if (offline && request.method == 'GET' && request.url.path.contains('/contents/')) {
          throw const SocketException('network down');
        }
        return forward(gitea.client, request);
      }),
    )..setBaseUrl(FakeGitea.baseUrl);
    await controller.connect(gitea.validToken);
    await controller.selectRepo(controller.repos.single);

    offline = true;
    await controller.setFolder('budget');
    expect(controller.folderCheck!.kind, FolderCheckKind.error, reason: 'no spinner outlives the check');
    expect(folderCheckEnglish(controller.folderCheck), 'Could not reach git.test: network down');
    expect(controller.connectError, isNull);

    offline = false;
    await controller.setFolder('budget');
    expect(controller.connectError, isNull);
    expect(controller.folderCheck!.kind, FolderCheckKind.periodFiles);
    expect(controller.folderCheck!.count, 1);

    // A token rejected meanwhile is a folder status too.
    gitea.failWith['/api/v1/repos/alice/budget/contents/'] = 401;
    controller.selectBranch('main');
    await pumpEventQueue();
    expect(controller.folderCheck!.kind, FolderCheckKind.error);
    expect(folderCheckEnglish(controller.folderCheck), tokenRejected);
    expect(controller.connectError, isNull);
    expect(controller.busy, isFalse);
  });

  test('a slow check of a previous folder does not overwrite the current one', () async {
    gitea.files['old/2026-01-january.yaml'] = 'a';
    gitea.files['notes/readme.md'] = 'b';
    final gate = Completer<void>();
    controller = make(
      client: pausing(gitea.client, when: (r) => r.url.path.endsWith('/contents/old'), gate: gate),
    )..setBaseUrl(FakeGitea.baseUrl);
    await controller.connect(gitea.validToken);
    await controller.selectRepo(controller.repos.single);

    final slow = controller.setFolder('old');
    await controller.setFolder('notes');
    expect(controller.folderCheck!.kind, FolderCheckKind.empty);

    gate.complete();
    await slow;

    expect(controller.folder, 'notes');
    expect(controller.folderCheck!.kind, FolderCheckKind.empty);
  });

  test('toSettings records the repository id', () async {
    await controller.connect(gitea.validToken);
    expect(controller.canSave, isFalse);
    await controller.selectRepo(controller.repos.single);
    controller.updateFolder(' money/2026 ');

    expect(controller.canSave, isTrue);
    expect(controller.toSettings().toSettings(), {
      'base_url': 'https://git.test',
      'owner': 'alice',
      'repo': 'budget',
      'repo_id': 42,
      'branch': 'main',
      'folder': 'money/2026',
    });
  });

  test('changing the address drops the pin and the connection', () async {
    const offer = CertificateRejected(host: 'git.test', subject: 'CN=git.test', fingerprint: 'AA:BB');
    controller = make(client: handshakeFailsOnce(gitea.client), offer: offer)..setBaseUrl(FakeGitea.baseUrl);
    await controller.connect(gitea.validToken);
    await controller.trustCertificate();
    await controller.selectRepo(controller.repos.single);
    expect(controller.canSave, isTrue);

    controller.setBaseUrl('other.test/');

    expect(controller.baseUrl, 'https://other.test');
    expect(controller.certFingerprint, isNull, reason: 'a pin belongs to one host');
    expect(controller.serverLabel, isNull);
    expect(controller.canSave, isFalse);
    expect(controller.step, ConnectStep.token);
    expect(controller.token, isNull);
    expect(controller.repos, isEmpty);
    expect(controller.repo, isNull);
    expect(controller.branch, isNull);
    expect(controller.branches, isEmpty);
    expect(controller.branchIsNew, isFalse);
    expect(controller.folderCheck, isNull);
  });

  test('setBaseUrl before any connect stays quiet', () {
    final fresh = make();
    fresh.setBaseUrl('https://example.test/api/v1/');
    expect(fresh.baseUrl, 'https://example.test');
    expect(fresh.step, ConnectStep.token);
    expect(fresh.connectError, isNull);
  });

  test('a server change during connect discards the answer', () async {
    final gate = Completer<void>();
    gitea.pauseSearch = gate;
    final connecting = controller.connect(gitea.validToken);
    await Future<void>.delayed(Duration.zero);

    controller.setBaseUrl('https://other.test');
    gate.complete();
    await connecting;

    expect(controller.step, ConnectStep.token);
    expect(controller.token, isNull);
    expect(controller.repos, isEmpty);
    expect(controller.serverLabel, isNull);
  });

  test('the edit form starts at the location step with the stored repository', () {
    controller = make(existing: existing);
    expect(controller.step, ConnectStep.target);
    expect(controller.baseUrl, FakeGitea.baseUrl);
    expect(controller.repo!.fullName, 'alice/budget');
    expect(controller.branch, 'main');
    expect(controller.folder, 'budget');
    expect(controller.canSave, isFalse, reason: 'no token verified yet');
  });

  test('replacing the token checks the stored repository', () async {
    controller = make(existing: existing);
    gitea.recreatedId = 77;

    await controller.verifyReplacementToken(gitea.validToken);

    expect(
      connectErrorText(controller.connectError),
      'alice/budget is no longer the repository this vault was created with. Create a new vault.',
    );
    expect(controller.token, isNull);
  });

  test('a replacement token is checked like a new one', () async {
    controller = make(existing: existing);

    await controller.verifyReplacementToken('wrong');
    expect(connectErrorText(controller.connectError), tokenRejected);
    expect(controller.token, isNull);

    gitea.canPush = false;
    await controller.verifyReplacementToken(gitea.validToken);
    expect(connectErrorText(controller.connectError), noPush);
    expect(controller.token, isNull);

    gitea
      ..canPush = true
      ..writeScope = false;
    await controller.verifyReplacementToken(gitea.validToken);
    expect(connectErrorText(controller.connectError), readOnly);
    expect(controller.token, isNull);

    gitea
      ..writeScope = true
      ..calls.clear();
    await controller.verifyReplacementToken(gitea.validToken);
    expect(controller.connectError, isNull);
    expect(controller.token, gitea.validToken);
    expect(controller.serverLabel, 'Gitea 28.4.0');
    expect(gitea.calls, [
      'GET /api/v1/version',
      'GET /api/v1/repos/alice/budget',
      'POST /api/v1/repos/alice/budget/contents',
    ]);
    expect(gitea.commitMessages, isEmpty);
    expect(controller.canSave, isTrue);
    expect(controller.toSettings().toSettings(), existing.toSettings());
  });

  test('a replacement token is refused for a repository archived since', () async {
    controller = make(existing: existing);
    gitea.archived = true;

    await controller.verifyReplacementToken(gitea.validToken);

    expect(connectErrorText(controller.connectError), archived);
    expect(controller.token, isNull);
    expect(controller.canSave, isFalse);
    expect(gitea.calls.where((c) => c.startsWith('POST')), isEmpty, reason: 'refused before the write probe');
  });

  test('fetching the current certificate offers a changed one', () async {
    final pinned = existing.copyWith(certFingerprint: 'OLD');
    const offer = CertificateRejected(host: 'git.test', subject: 'CN=git.test', fingerprint: 'NEW');
    controller = make(client: handshakeFailsOnce(gitea.client), offer: offer, existing: pinned);

    await controller.fetchCurrentCertificate(gitea.validToken);
    expect(controller.pendingCertificate, same(offer));
    expect(controller.certFingerprint, 'OLD');

    await controller.trustCertificate();
    expect(controller.pendingCertificate, isNull);
    expect(controller.certFingerprint, 'NEW');
    expect(controller.token, gitea.validToken);
    expect(controller.toSettings().certFingerprint, 'NEW');
  });

  test('an offer arriving after the form moved to another server is neither shown nor pinned', () async {
    const offer = CertificateRejected(host: 'git.test', subject: 'CN=git.test', fingerprint: 'AA:BB');
    // Another host, and the same host on another port, which a host
    // comparison alone would let through.
    for (final next in ['https://other.test', 'https://git.test:8443']) {
      final gate = Completer<void>();
      controller = make(
        client: MockClient((request) async {
          await gate.future;
          throw const HandshakeException('untrusted');
        }),
        offer: offer,
      )..setBaseUrl(FakeGitea.baseUrl);

      final connecting = controller.connect(gitea.validToken);
      await Future<void>.delayed(Duration.zero);
      controller.setBaseUrl(next);
      gate.complete();
      await connecting;

      expect(controller.pendingCertificate, isNull, reason: next);
      expect(controller.connectError, isNull, reason: next);
      await controller.trustCertificate();
      expect(controller.certFingerprint, isNull, reason: next);
      expect(controller.step, ConnectStep.token, reason: next);
    }
  });

  test('busy stays true while an overlapping search finishes before a slower selection', () async {
    final gate = Completer<void>();
    controller = make(
      client: pausing(gitea.client, when: (r) => r.url.path.endsWith('/branches'), gate: gate),
    )..setBaseUrl(FakeGitea.baseUrl);
    await controller.connect(gitea.validToken);

    final selecting = controller.selectRepo(controller.repos.single);
    await Future<void>.delayed(Duration.zero);
    expect(controller.busy, isTrue);

    await controller.search('');
    expect(controller.busy, isTrue, reason: 'selectRepo is still awaiting the paused branches call');

    gate.complete();
    await selecting;
    expect(controller.busy, isFalse);
  });

  test('back during a repository selection does not reach the location step', () async {
    final gate = Completer<void>();
    controller = make(
      client: pausing(gitea.client, when: (r) => r.url.path.endsWith('/branches'), gate: gate),
    )..setBaseUrl(FakeGitea.baseUrl);
    await controller.connect(gitea.validToken);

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

  test('of two overlapping repository picks, the later one wins', () async {
    gitea.otherRepos.add(FakeGitea.repoEntry(id: 7, fullName: 'alice/other'));
    final gate = Completer<void>();
    // FakeGitea serves one repository, so alice/other is served as a copy
    // of alice/budget under its own id and name. The first pick's read of
    // alice/budget is held until the second pick has landed.
    controller = make(
      client: MockClient((request) async {
        final path = request.url.path;
        final isOther = path.startsWith('/api/v1/repos/alice/other');
        if (!isOther && path == '/api/v1/repos/alice/budget') await gate.future;
        if (!isOther) return forward(gitea.client, request);
        final served = await forward(
          gitea.client,
          http.Request(request.method, request.url.replace(path: path.replaceFirst('alice/other', 'alice/budget')))
            ..headers.addAll(request.headers)
            ..bodyBytes = request.bodyBytes,
        );
        if (path != '/api/v1/repos/alice/other' || served.statusCode != 200) return served;
        final json = jsonDecode(served.body) as Map<String, dynamic>
          ..['id'] = 7
          ..['name'] = 'other'
          ..['full_name'] = 'alice/other';
        return http.Response(jsonEncode(json), 200, headers: {'content-type': 'application/json'});
      }),
    )..setBaseUrl(FakeGitea.baseUrl);
    await controller.connect(gitea.validToken);
    final budget = controller.repos.singleWhere((r) => r.name == 'budget');
    final other = controller.repos.singleWhere((r) => r.name == 'other');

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

  test('a disposed controller ignores a debounced search finishing later', () async {
    final gate = Completer<void>();
    controller = make(
      client: pausing(gitea.client, when: (r) => r.url.queryParameters['q'] == 'x', gate: gate),
    )..setBaseUrl(FakeGitea.baseUrl);
    await controller.connect(gitea.validToken);

    final future = controller.search('x').timeout(const Duration(seconds: 2));
    await Future<void>.delayed(const Duration(milliseconds: 350));
    controller.dispose();
    gate.complete();

    // Must resolve without throwing: notifyListeners() must not fire on a
    // disposed ChangeNotifier once the paused request finally answers.
    await future;
  });

  test('search does not hang when a later query supersedes it', () async {
    await controller.connect(gitea.validToken);
    gitea.calls.clear();

    final first = controller.search('a').timeout(const Duration(seconds: 2));
    final second = controller.search('ab').timeout(const Duration(seconds: 2));
    await Future.wait([first, second]);

    expect(gitea.calls.where((c) => c.contains('q=a&')), isEmpty);
    expect(gitea.calls.where((c) => c.contains('q=ab&')), hasLength(2));
  });

  test('a search awaited across dispose does not hang', () async {
    await controller.connect(gitea.validToken);

    final pending = controller.search('x');
    controller.dispose();

    await pending.timeout(const Duration(seconds: 1));
  });

  test('a stale search response does not overwrite newer results', () async {
    gitea.otherRepos
      ..add(FakeGitea.repoEntry(id: 1, fullName: 'alice/apple'))
      ..add(FakeGitea.repoEntry(id: 2, fullName: 'alice/crab'));
    final gate = Completer<void>();
    // Only the q=a requests pause; connect's q= and the later q=ab go
    // straight through.
    controller = make(
      client: pausing(gitea.client, when: (r) => r.url.queryParameters['q'] == 'a', gate: gate),
    )..setBaseUrl(FakeGitea.baseUrl);
    await controller.connect(gitea.validToken);

    final first = controller.search('a');
    await Future<void>.delayed(const Duration(milliseconds: 350));

    await controller.search('ab');
    expect(controller.repos.single.name, 'crab');

    // The paused 'a' answer is now stale and must not replace the 'ab' one.
    gate.complete();
    await first;
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(controller.repos.single.name, 'crab');
  });

  test('an untyped failure is reported instead of escaping _run', () async {
    final busyHistory = <bool>[];
    controller = GiteaConnectController(apiFactory: ({required settings, required token}) => ThrowingApi())
      ..setBaseUrl('https://example.test');
    controller.addListener(() => busyHistory.add(controller.busy));

    await controller.connect('t');

    expect(connectErrorText(controller.connectError), contains('Unexpected error'));
    expect(controller.busy, isFalse);
    expect(busyHistory.last, isFalse);
  });

  test('back from the location step returns to the repository, keeping the token and repository', () async {
    await controller.connect(gitea.validToken);
    await controller.selectRepo(controller.repos.single);
    expect(controller.step, ConnectStep.target);

    controller.back();

    expect(controller.step, ConnectStep.project);
    expect(controller.token, gitea.validToken);
    expect(controller.serverLabel, 'Gitea 28.4.0');
    expect(controller.repos, isNotEmpty);
    expect(controller.repo, isNotNull);
    expect(controller.folderCheck, isNull);
    expect(controller.canSave, isFalse);
  });

  test('back from the repository step returns to the token step and drops the connection', () async {
    await controller.connect(gitea.validToken);
    expect(controller.step, ConnectStep.project);

    controller.back();

    expect(controller.step, ConnectStep.token);
    expect(controller.token, isNull);
    expect(controller.serverLabel, isNull);
    expect(controller.repos, isEmpty);
    expect(controller.repo, isNull);
  });

  test('back on the token step is a no-op', () {
    controller.back();
    expect(controller.step, ConnectStep.token);
  });

  test('Back clears an error shown on the location step', () async {
    const offer = CertificateRejected(host: 'git.test', subject: 'CN=git.test', fingerprint: 'AA:BB');
    var handshakeOnList = false;
    controller = make(
      offer: offer,
      client: MockClient((request) async {
        if (handshakeOnList && request.method == 'GET' && request.url.path.contains('/contents/')) {
          handshakeOnList = false;
          throw const HandshakeException('untrusted');
        }
        return forward(gitea.client, request);
      }),
    )..setBaseUrl(FakeGitea.baseUrl);
    await controller.connect(gitea.validToken);
    await controller.selectRepo(controller.repos.single);

    // The certificate changes while the location step is open...
    handshakeOnList = true;
    await controller.setFolder('budget');
    expect(controller.pendingCertificate, same(offer));
    expect(controller.folderCheck?.kind, isNot(FolderCheckKind.checking), reason: 'no spinner outlives the check');
    // ...and the token, checked again after Trust, may no longer push.
    gitea.canPush = false;
    await controller.trustCertificate();
    expect(controller.step, ConnectStep.target);
    expect(connectErrorText(controller.connectError), noPush);

    controller.back();

    expect(controller.step, ConnectStep.project);
    expect(controller.connectError, isNull);
  });

  test('back during a folder check leaves the repository step without a stale result', () async {
    gitea.files['budget/2026-05-may.yaml'] = 'b';
    await controller.connect(gitea.validToken);
    await controller.selectRepo(controller.repos.single);

    final gate = Completer<void>();
    gitea.pauseList = gate;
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
}
