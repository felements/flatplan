import 'dart:convert';

import 'package:flatplan/src/sync/git_host/answer_limit.dart';
import 'package:flatplan/src/sync/gitea/gitea_api.dart';
import 'package:flatplan/src/sync/github/github_api.dart';
import 'package:flatplan/src/sync/gitlab/gitlab_api.dart';
import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Answers every request 200 with [body], a chunk of 100 bytes at a time,
/// declaring [declared] bytes; [pulled] counts the chunks read.
class _Server {
  final String body;
  final int? declared;
  final Map<String, String> headers;
  int pulled = 0;

  _Server(this.body, {this.declared, this.headers = const {}});

  http.Client get client => MockClient.streaming(
    (request, _) async => http.StreamedResponse(_chunks(), 200, contentLength: declared, headers: headers),
  );

  Stream<List<int>> _chunks() async* {
    final bytes = utf8.encode(body);
    for (var i = 0; i < bytes.length; i += 100) {
      pulled++;
      yield bytes.sublist(i, i + 100 > bytes.length ? bytes.length : i + 100);
    }
  }
}

/// Each host, its API over a client and a request whose answer is JSON.
typedef _Host = ({
  RemoteProvider provider,
  Future<Object?> Function(http.Client client, int? maxAnswerBytes) list,
});

final _hosts = <_Host>[
  (
    provider: RemoteProvider.gitlab,
    list: (client, max) => GitLabApi(
      client: client,
      baseUrl: 'https://git.example.org',
      token: 't',
      maxAnswerBytes: max ?? gitHostMaxAnswerBytes,
    ).branches(1),
  ),
  (
    provider: RemoteProvider.gitea,
    list: (client, max) => GiteaApi(
      client: client,
      baseUrl: 'https://git.example.org',
      token: 't',
      maxAnswerBytes: max ?? gitHostMaxAnswerBytes,
    ).list('o', 'r', 'main', ''),
  ),
  (
    provider: RemoteProvider.github,
    list: (client, max) => GitHubApi(
      client: client,
      token: 't',
      maxAnswerBytes: max ?? gitHostMaxAnswerBytes,
    ).branches('o', 'r'),
  ),
];

void main() {
  Matcher tooLarge(RemoteProvider provider, int limit) => throwsA(
    isA<RemoteUnexpectedAnswer>()
        .having((e) => e.provider, 'provider', provider)
        .having((e) => e.detail, 'detail', 'an answer of more than $limit bytes'),
  );

  for (final host in _hosts) {
    group(host.provider.name, () {
      test('an answer that sends more than the limit is cut off', () async {
        final server = _Server('[${' ' * 5000}]');

        await expectLater(host.list(server.client, 1000), tooLarge(host.provider, 1000));
        expect(server.pulled, lessThan(20));
      });

      test('an answer within the limit is read', () async {
        expect(await host.list(_Server('[${' ' * 998}]').client, 1000), isEmpty);
      });

      test('the limit is $gitHostMaxAnswerBytes bytes', () async {
        expect(
          await host.list(_Server('[]', declared: gitHostMaxAnswerBytes).client, null),
          isEmpty,
        );
        await expectLater(
          host.list(_Server('[]', declared: gitHostMaxAnswerBytes + 1).client, null),
          tooLarge(host.provider, gitHostMaxAnswerBytes),
        );
      });
    });
  }

  test('the limit lets through the largest file GitHub and gitlab.com take', () {
    // 100 MiB as base64, a line break every 60 characters, each `\n` two
    // bytes in JSON, and room for the fields around it.
    const file = 100 * 1024 * 1024;
    const base64Length = (file + 2) ~/ 3 * 4;
    const encoded = base64Length + base64Length ~/ 60 * 2;
    expect(encoded + 64 * 1024, lessThan(gitHostMaxAnswerBytes));
  });

  group('a listing of many pages', () {
    // Every page is 100 bytes and names another one.
    test('GitLab: a folder', () async {
      final server = _Server('[${' ' * 98}]', headers: {'x-next-page': '2'});

      await expectLater(
        GitLabApi(
          client: server.client,
          baseUrl: 'https://git.example.org',
          token: 't',
          maxAnswerBytes: 1000,
        ).tree(1, 'main', 'budget'),
        tooLarge(RemoteProvider.gitlab, 1000),
      );
      expect(server.pulled, 11);
    });

    test('Gitea: the branches', () async {
      final server = _Server('[{"name":"b"}${' ' * 86}]');

      await expectLater(
        GiteaApi(
          client: server.client,
          baseUrl: 'https://git.example.org',
          token: 't',
          maxAnswerBytes: 1000,
        ).branches('o', 'r'),
        tooLarge(RemoteProvider.gitea, 1000),
      );
      expect(server.pulled, 11);
    });

    test('GitHub: the branches', () async {
      final server = _Server(
        '[${' ' * 98}]',
        headers: {'link': '<https://api.github.com/x?page=2>; rel="next"'},
      );

      await expectLater(
        GitHubApi(client: server.client, token: 't', maxAnswerBytes: 500).branches('o', 'r'),
        tooLarge(RemoteProvider.github, 500),
      );
      expect(server.pulled, 6);
    });
  });

  group('GitLab', () {
    test('an avatar has a small limit: the picker loads one for every project', () async {
      GitLabApi api(http.Client client) =>
          GitLabApi(client: client, baseUrl: 'https://git.example.org', token: 't');

      await expectLater(
        api(_Server('x', declared: GitLabApi.maxAvatarBytes + 1).client).projectAvatar(1),
        tooLarge(RemoteProvider.gitlab, GitLabApi.maxAvatarBytes),
      );
      expect(
        await api(_Server('x', declared: GitLabApi.maxAvatarBytes).client).projectAvatar(1),
        [0x78],
      );
    });
  });
}
