import 'dart:io';

import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/sync/github/github_api.dart';
import 'package:flatplan/src/sync/github/github_provider.dart';
import 'package:flatplan/src/sync/github/github_remote_store.dart';
import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:http/testing.dart';

/// An [HttpClient] that records every use instead of reaching the network.
class _NoNetwork implements HttpClient {
  final List<Symbol> uses;

  _NoNetwork(this.uses);

  @override
  dynamic noSuchMethod(Invocation invocation) {
    uses.add(invocation.memberName);
    throw StateError('No network in this test: ${invocation.memberName}');
  }
}

void main() {
  const location = RemoteVaultLocation(
    kind: 'github',
    settings: {'owner': 'alice', 'repo': 'budget', 'repo_id': 42, 'branch': 'main', 'folder': 'budget'},
    secretNames: ['token'],
  );

  test('registers under the github kind', () {
    final registry = RemoteStoreRegistry();
    registerGitHubProvider(registry);

    expect(registry.supports('github'), isTrue);
    expect(registry.factoryFor('github'), same(gitHubStoreFactory));
  });

  test('the factory makes no request and needs the token', () async {
    final uses = <Symbol>[];

    final store = await HttpOverrides.runZoned(
      () => gitHubStoreFactory(location, {'token': 't'}),
      createHttpClient: (_) => _NoNetwork(uses),
    );

    expect(uses, isEmpty);
    expect(store, isA<GitHubRemoteStore>());
    final github = store as GitHubRemoteStore;
    expect(github.settings.repoId, 42);
    expect(github.settings.fullName, 'alice/budget');
    expect(github.settings.folder, 'budget');
    expect(github.api.token, 't');
    expect(github.api.baseUrl, GitHubApi.apiRoot);

    await expectLater(
      gitHubStoreFactory(location, {}),
      throwsA(
        isA<StateError>().having((e) => e.message, 'message', 'The GitHub vault has no token in secure storage.'),
      ),
    );
  });

  test('gitHubApiFor uses the given client, or a plain one', () {
    final client = MockClient((_) async => http.Response('', 200));

    final given = gitHubApiFor(token: 't', client: client);
    expect(given.client, same(client));
    expect(given.token, 't');
    expect(given.baseUrl, GitHubApi.apiRoot);

    final plain = gitHubApiFor(token: 't');
    expect(plain.client, isA<IOClient>(), reason: 'the system trust store, no pinned certificate');
    expect(plain.baseUrl, GitHubApi.apiRoot);
  });
}
