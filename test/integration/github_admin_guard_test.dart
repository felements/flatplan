@Tags(['integration'])
library;

import 'dart:convert';

import 'package:flatplan/src/sync/github/github_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../sync/github/fake_github.dart';
import 'support/github.dart';
import 'support/github_admin.dart';

/// The harness promises to change no repository but the ones it made. These
/// check that against a stand-in for github.com, with placeholder tokens, so
/// they need no network and make no request that is not recorded.
void main() {
  const it = GitHubIntegration(
    owner: 'probe-owner',
    repo: 'probe',
    token: 'placeholder',
    readOnlyToken: 'placeholder',
    adminToken: 'placeholder',
  );
  late List<String> requests;
  late GitHubAdmin admin;

  setUp(() {
    requests = [];
    var serial = 0;
    admin = GitHubAdmin(
      it,
      client: MockClient((request) async {
        requests.add('${request.method} ${request.url.path}');
        if (request.method == 'POST' && request.url.path == '/user/repos') {
          final name = (jsonDecode(request.body) as Map<String, dynamic>)['name'] as String;
          final entry = FakeGitHub.repoEntry(id: ++serial, fullName: 'probe-owner/$name');
          return http.Response(jsonEncode(entry), 201);
        }
        return http.Response(request.method == 'DELETE' ? '' : '{}', request.method == 'DELETE' ? 204 : 200);
      }),
    );
    addTearDown(admin.close);
  });

  /// The requests made after the setup's [createRepo]s, as `METHOD path`.
  List<String> changes() => [
    for (final r in requests)
      if (r != 'POST /user/repos') r,
  ];

  group('a repository the harness did not create', () {
    test('is not deleted, though its name starts with it-', () async {
      await admin.createRepo();

      await expectLater(admin.deleteRepo('it-somebody-elses'), throwsArgumentError);

      expect(changes(), isEmpty);
    });

    test('is not renamed, to or from an it- name', () async {
      final repo = await admin.createRepo();

      await expectLater(admin.renameRepo('it-somebody-elses', 'it-new'), throwsArgumentError);
      await expectLater(admin.renameRepo(repo.name, 'budget'), throwsArgumentError);

      expect(changes(), isEmpty);
    });

    test('gets no store and no file', () async {
      await admin.createRepo();
      final other = GitHubRepo.fromJson(FakeGitHub.repoEntry(id: 99, fullName: 'probe-owner/it-somebody-elses'));

      expect(() => admin.storeOn(other), throwsArgumentError);
      await expectLater(admin.putFile('main', 'a.yaml', 'a', repo: other), throwsArgumentError);

      expect(changes(), isEmpty);
    });

    test('is refused when nothing was created at all', () async {
      await expectLater(admin.deleteRepo('it-anything'), throwsA(anything));

      expect(requests, isEmpty);
    });
  });

  group('a repository the harness created', () {
    test('is deleted', () async {
      final repo = await admin.createRepo();

      await admin.deleteRepo(repo.name);

      expect(changes(), ['DELETE /repos/probe-owner/${repo.name}']);
    });

    test('is renamed, and then known, and deleted, by its new name only', () async {
      final repo = await admin.createRepo();
      const renamed = 'it-renamed';

      await admin.renameRepo(repo.name, renamed);
      expect(changes(), ['PATCH /repos/probe-owner/${repo.name}']);

      await expectLater(admin.deleteRepo(repo.name), throwsArgumentError);
      await admin.deleteRepo(renamed);

      expect(changes(), ['PATCH /repos/probe-owner/${repo.name}', 'DELETE /repos/probe-owner/$renamed']);
    });

    test('gets a store', () async {
      final repo = await admin.createRepo();

      expect(admin.storeOn(repo).settings.repo, repo.name);
    });
  });
}
