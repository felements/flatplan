import 'dart:async';
import 'dart:convert';

import 'package:flatplan/src/sync/git_host/git_host_exchange.dart';
import 'package:flatplan/src/sync/gitea/gitea_api.dart';
import 'package:flatplan/src/sync/github/github_api.dart';
import 'package:flatplan/src/sync/github/github_api.dart' as github show RepoFile;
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

/// Never answers, and keeps the requests it was sent.
class _SilentClient extends http.BaseClient {
  final requests = <http.BaseRequest>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    requests.add(request);
    return Completer<http.StreamedResponse>().future;
  }
}

/// A host's API over a client.
typedef _Host = ({
  RemoteProvider provider,
  Future<Object?> Function(http.Client client, GitAnswerLimits limits, Duration timeout) branches,
  Future<Object?> Function(http.Client client, GitAnswerLimits limits) file,
  Future<Object?> Function(http.Client client, Duration timeout) commit,
});

GitLabApi _gitlab(http.Client client, {GitAnswerLimits limits = const GitAnswerLimits(), Duration? timeout}) =>
    GitLabApi(
      client: client,
      baseUrl: 'https://git.example.org',
      token: 't',
      limits: limits,
      timeout: timeout ?? const Duration(seconds: 30),
    );

GiteaApi _gitea(http.Client client, {GitAnswerLimits limits = const GitAnswerLimits(), Duration? timeout}) => GiteaApi(
  client: client,
  baseUrl: 'https://git.example.org',
  token: 't',
  limits: limits,
  timeout: timeout ?? const Duration(seconds: 30),
);

GitHubApi _github(http.Client client, {GitAnswerLimits limits = const GitAnswerLimits(), Duration? timeout}) =>
    GitHubApi(client: client, token: 't', limits: limits, timeout: timeout ?? const Duration(seconds: 30));

final _hosts = <_Host>[
  (
    provider: RemoteProvider.gitlab,
    branches: (client, limits, timeout) => _gitlab(client, limits: limits, timeout: timeout).branches(1),
    file: (client, limits) => _gitlab(client, limits: limits).rawFile(1, 'main', 'budget/a.yaml'),
    commit: (client, timeout) => _gitlab(client, timeout: timeout).commit(1, 'main', 'm', const []),
  ),
  (
    provider: RemoteProvider.gitea,
    branches: (client, limits, timeout) => _gitea(client, limits: limits, timeout: timeout).branches('o', 'r'),
    file: (client, limits) => _gitea(client, limits: limits).readFile('o', 'r', 'main', 'budget/a.yaml'),
    commit: (client, timeout) => _gitea(client, timeout: timeout).changeFiles('o', 'r', 'main', 'm', const [
      FileChange(operation: 'create', path: 'budget/a.yaml', content: 'x'),
    ]),
  ),
  (
    provider: RemoteProvider.github,
    branches: (client, limits, timeout) => _github(client, limits: limits, timeout: timeout).branches('o', 'r'),
    file: (client, limits) => _github(client, limits: limits).readFile('o', 'r', 'main', 'budget/a.yaml'),
    commit: (client, timeout) => _github(client, timeout: timeout).moveBranch('o', 'r', 'main', 'c1'),
  ),
];

const _mib = 1024 * 1024;
const _patience = Duration(seconds: 30);

void main() {
  const defaults = GitAnswerLimits();

  Matcher tooLarge(RemoteProvider provider, int limit, {String of = ''}) => throwsA(
    isA<RemoteUnexpectedAnswer>()
        .having((e) => e.provider, 'provider', provider)
        .having((e) => e.detail, 'detail', '${of}an answer of more than $limit bytes'),
  );

  test('the limits', () {
    expect(defaults.answer, 16 * _mib);
    expect(defaults.file, 160 * _mib);
    expect(defaults.listing, 512 * _mib);
  });

  test('a file may be the largest GitHub and the free tier of gitlab.com take', () {
    // 100 MiB as base64, a line break every 60 characters, each `\n` two
    // bytes in JSON, and room for the fields around it.
    const file = 100 * _mib;
    const base64Length = (file + 2) ~/ 3 * 4;
    const encoded = base64Length + base64Length ~/ 60 * 2;
    expect(encoded + 64 * 1024, lessThan(defaults.file));
  });

  for (final host in _hosts) {
    group(host.provider.name, () {
      test('an answer that sends more than the limit is cut off', () async {
        final server = _Server('[${' ' * 5000}]');

        await expectLater(
          host.branches(server.client, const GitAnswerLimits(answer: 1000), _patience),
          tooLarge(host.provider, 1000),
        );
        expect(server.pulled, lessThan(20));
      });

      test('an answer within the limit is read', () async {
        expect(
          await host.branches(_Server('[${' ' * 998}]').client, const GitAnswerLimits(answer: 1000), _patience),
          isEmpty,
        );
      });

      test('a file may hold more than other answers, and is named when it holds too much', () async {
        // 200: over what an ordinary answer may hold here, under a file's.
        await expectLater(
          host.file(_Server('x', declared: 200).client, const GitAnswerLimits(answer: 100, file: 1000)),
          throwsA(
            isNot(isA<RemoteUnexpectedAnswer>().having((e) => e.detail, 'detail', contains('an answer of more'))),
          ),
        );
        await expectLater(
          host.file(_Server('x', declared: 1001).client, const GitAnswerLimits(answer: 100, file: 1000)),
          tooLarge(host.provider, 1000, of: 'budget/a.yaml: '),
        );
      });

      test('a read is aborted at the deadline; a write goes on, for it may still land', () async {
        final client = _SilentClient();
        const soon = Duration(milliseconds: 20);
        final timedOut = throwsA(
          isA<RemoteUnreachable>().having((e) => e.reason, 'reason', UnreachableReason.timeout),
        );

        await expectLater(host.branches(client, defaults, soon), timedOut);
        await expectLater(host.commit(client, soon), timedOut);

        final [read, write] = client.requests;
        await (read as http.Abortable).abortTrigger!.timeout(const Duration(seconds: 5));
        expect(write is http.Abortable && write.abortTrigger != null, isFalse);
      });
    });
  }

  group('GitHub: a file whose content comes as a blob', () {
    // Over 1 MB the contents API leaves the content out.
    Future<Object?> read(int declared) {
      final client = MockClient.streaming((request, _) async {
        final body = request.url.path.contains('/git/blobs/')
            ? '{"encoding":"base64","content":"eA=="}'
            : '{"encoding":"none","sha":"s1"}';
        return http.StreamedResponse(
          Stream.value(utf8.encode(body)),
          200,
          contentLength: request.url.path.contains('/git/blobs/') ? declared : body.length,
        );
      });
      return _github(
        client,
        limits: const GitAnswerLimits(answer: 100, file: 1000),
      ).readFile('o', 'r', 'main', 'budget/a.yaml');
    }

    test('may hold more than other answers', () async {
      expect(await read(200), isA<github.RepoFile>().having((f) => f.content, 'content', 'x'));
    });

    test('is named when it holds too much', () async {
      await expectLater(read(1001), tooLarge(RemoteProvider.github, 1000, of: 'budget/a.yaml: '));
    });
  });

  group('a whole folder may hold as much as a file', () {
    const limits = GitAnswerLimits(answer: 100, file: 1000);

    test('Gitea: a listing, which has no pages', () async {
      final folder = _Server('[${' ' * 498}]');
      expect(await _gitea(folder.client, limits: limits).list('o', 'r', 'main', 'budget'), isEmpty);
    });

    test('Gitea: the answer to a push, which repeats the files', () async {
      await _gitea(_Server('{${' ' * 498}}').client, limits: limits).changeFiles('o', 'r', 'main', 'm', const [
        FileChange(operation: 'create', path: 'budget/a.yaml', content: 'x'),
      ]);
    });

    test('GitHub: a tree, read or made', () async {
      final tree = _Server('{"sha":"s","tree":[],"truncated":false${' ' * 498}}');
      final api = _github(tree.client, limits: limits);
      expect((await api.folderTree('o', 'r', 'c1', 'budget')).entries, isEmpty);
      expect((await api.fullTree('o', 'r', 'c1')).entries, isEmpty);
      expect(
        await api.createTree('o', 'r', 'c1', const [TreeChange.put('budget/a.yaml', 'x')]),
        's',
      );
    });
  });

  group('the pages of a listing have a limit together', () {
    // Every page is 100 bytes and names another one.
    test('GitLab: a folder', () async {
      var page = 1;
      final client = MockClient((_) async => http.Response('[${' ' * 98}]', 200, headers: {'x-next-page': '${++page}'}));

      await expectLater(
        _gitlab(client, limits: const GitAnswerLimits(listing: 1000)).tree(1, 'main', 'budget'),
        tooLarge(RemoteProvider.gitlab, 1000),
      );
      expect(page, 12, reason: 'the eleventh page passed the limit');
    });

    test('Gitea: the branches', () async {
      final server = _Server('[{"name":"b"}${' ' * 86}]');

      await expectLater(
        _gitea(server.client, limits: const GitAnswerLimits(listing: 1000)).branches('o', 'r'),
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
        _github(server.client, limits: const GitAnswerLimits(listing: 500)).branches('o', 'r'),
        tooLarge(RemoteProvider.github, 500),
      );
      expect(server.pulled, 6);
    });
  });

  group('GitLab: a listing whose next page makes no sense is an error, never a shorter listing', () {
    Future<int> requestsUntilError(String Function(int request) next) async {
      var requests = 0;
      final client = MockClient((_) async => http.Response('[]', 200, headers: {'x-next-page': next(++requests)}));
      await expectLater(
        _gitlab(client).tree(1, 'main', 'budget'),
        throwsA(isA<RemoteUnexpectedAnswer>().having((e) => e.provider, 'provider', RemoteProvider.gitlab)),
      );
      return requests;
    }

    test('a page named again', () async {
      expect(await requestsUntilError((_) => '2'), 2);
    });

    test('something that is no page number', () async {
      expect(await requestsUntilError((_) => 'abc'), 1);
    });

    test('ever another page, however empty each is', () async {
      expect(await requestsUntilError((request) => '${request + 1}'), GitLabApi.maxTreePages);
    });
  });

  test('GitLab: an avatar has a small limit, for the picker loads one for every project', () async {
    await expectLater(
      _gitlab(_Server('x', declared: GitLabApi.maxAvatarBytes + 1).client).projectAvatar(1),
      tooLarge(RemoteProvider.gitlab, GitLabApi.maxAvatarBytes),
    );
    expect(await _gitlab(_Server('x', declared: GitLabApi.maxAvatarBytes).client).projectAvatar(1), [0x78]);
  });
}
