import 'dart:async';
import 'dart:io';

import 'package:flatplan/src/sync/gitlab/gitlab_api.dart';
import 'package:flatplan/src/sync/http/pinned_client.dart';
import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'gitlab_http_test.dart' show derOf;

/// Where a GitLab token goes when a server redirects, over real sockets: a
/// fake client never shows what `dart:io` sends on by itself.
void main() {
  const token = 'glpat-secret';
  const projectJson =
      '{"id": 42, "name": "x", "path_with_namespace": "g/x", "default_branch": "main", "empty_repo": false}';
  const oldPath = '/api/v4/projects/g%2Fold';
  const newPath = '/api/v4/projects/42';

  final fingerprint = certificateFingerprint(derOf(File('test/fixtures/self_signed.pem').readAsStringSync()));

  /// Starts a server on [host] and returns it with every request it got, as
  /// `METHOD path token`.
  Future<(HttpServer, List<String>)> serve(
    FutureOr<void> Function(HttpRequest request) answer, {
    String host = '127.0.0.1',
    bool secure = false,
  }) async {
    final server = secure
        ? await HttpServer.bindSecure(
            host,
            0,
            SecurityContext()
              ..useCertificateChain('test/fixtures/self_signed.pem')
              ..usePrivateKey('test/fixtures/self_signed.key'),
          )
        : await HttpServer.bind(host, 0);
    addTearDown(() => server.close(force: true));
    final seen = <String>[];
    server.listen((request) async {
      seen.add('${request.method} ${request.uri} ${request.headers.value('private-token')}');
      await answer(request);
      await request.response.close();
    });
    return (server, seen);
  }

  void sendProject(HttpRequest request) => request.response
    ..headers.contentType = ContentType.json
    ..write(projectJson);

  void redirect(HttpRequest request, String location, {int status = 301}) => request.response
    ..statusCode = status
    ..headers.set('location', location);

  GitLabApi apiAt(String baseUrl, {Duration timeout = const Duration(seconds: 10)}) {
    final pinned = buildPinnedClient(host: Uri.parse(baseUrl).host, certFingerprint: fingerprint);
    addTearDown(pinned.close);
    return GitLabApi(client: pinned.client, baseUrl: baseUrl, token: token, timeout: timeout);
  }

  Matcher redirectsTo(String? location, {int status = 301}) => throwsA(
    isA<RemoteRedirected>()
        .having((e) => e.provider, 'provider', RemoteProvider.gitlab)
        .having((e) => e.status, 'status', status)
        .having((e) => e.location, 'location', location),
  );

  group('a redirect to another origin is not followed:', () {
    test('another host', () async {
      final (other, otherSaw) = await serve(sendProject, host: 'localhost');
      final target = 'http://localhost:${other.port}$newPath';
      final (server, _) = await serve((r) => redirect(r, target, status: 302));

      await expectLater(
        apiAt('http://127.0.0.1:${server.port}').projectByPath('g/old'),
        redirectsTo(target, status: 302),
      );
      expect(otherSaw, isEmpty);
    });

    test('another port of the same host', () async {
      final (other, otherSaw) = await serve(sendProject);
      final target = 'http://127.0.0.1:${other.port}$newPath';
      final (server, _) = await serve((r) => redirect(r, target));

      await expectLater(apiAt('http://127.0.0.1:${server.port}').projectByPath('g/old'), redirectsTo(target));
      expect(otherSaw, isEmpty);
    });

    test('http where the vault uses https', () async {
      final (plain, plainSaw) = await serve(sendProject, host: 'localhost');
      final target = 'http://localhost:${plain.port}$newPath';
      final (server, serverSaw) = await serve((r) => redirect(r, target), host: 'localhost', secure: true);

      await expectLater(apiAt('https://localhost:${server.port}').projectByPath('g/old'), redirectsTo(target));
      expect(serverSaw, ['GET $oldPath $token']);
      expect(plainSaw, isEmpty);
    });

    test('http on the very same host and port', () async {
      late final String target;
      final (server, serverSaw) = await serve((r) => redirect(r, target), host: 'localhost', secure: true);
      target = 'http://localhost:${server.port}$newPath';

      // Followed, it would be plain http to a TLS port: a network error.
      await expectLater(apiAt('https://localhost:${server.port}').projectByPath('g/old'), redirectsTo(target));
      expect(serverSaw, ['GET $oldPath $token']);
    });

    test('after a first redirect that stayed', () async {
      final (other, otherSaw) = await serve(sendProject, host: 'localhost');
      final target = 'http://localhost:${other.port}$newPath';
      final (server, serverSaw) = await serve(
        (r) => redirect(r, r.uri.path == newPath ? target : newPath),
      );

      await expectLater(apiAt('http://127.0.0.1:${server.port}').projectByPath('g/old'), redirectsTo(target));
      expect(serverSaw, ['GET $oldPath $token', 'GET $newPath $token']);
      expect(otherSaw, isEmpty);
    });
  });

  group('a redirect on the same origin is followed with the token:', () {
    for (final status in [301, 302, 303, 307, 308]) {
      test('$status', () async {
        final (server, seen) = await serve(
          (r) => r.uri.path == newPath ? sendProject(r) : redirect(r, newPath, status: status),
        );

        final project = await apiAt('http://127.0.0.1:${server.port}').projectByPath('g/old');

        expect(project.id, 42);
        expect(seen, ['GET $oldPath $token', 'GET $newPath $token']);
      });
    }

    test('named by its whole address, as GitLab does for a moved project', () async {
      late final int port;
      final (server, seen) = await serve(
        (r) => r.uri.path == newPath ? sendProject(r) : redirect(r, 'http://127.0.0.1:$port$newPath'),
      );
      port = server.port;

      final project = await apiAt('http://127.0.0.1:$port').projectByPath('g/old');

      expect(project.id, 42);
      expect(seen, ['GET $oldPath $token', 'GET $newPath $token']);
    });

    test('five in a row, as many as before', () async {
      var left = 5;
      final (server, seen) = await serve((r) => left-- > 0 ? redirect(r, '/hop$left') : sendProject(r));

      final project = await apiAt('http://127.0.0.1:${server.port}').projectByPath('g/old');

      expect(project.id, 42);
      expect(seen, hasLength(6));
    });
  });

  test('a redirect loop ends in an error that names it', () async {
    final (server, seen) = await serve((r) => redirect(r, r.uri.path == newPath ? oldPath : newPath));

    await expectLater(
      apiAt('http://127.0.0.1:${server.port}').projectByPath('g/old'),
      redirectsTo('http://127.0.0.1:${server.port}$oldPath'),
    );
    expect(seen, hasLength(6));
  });

  test('all the redirects of one request share its deadline', () async {
    final (server, _) = await serve((r) async {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      redirect(r, newPath);
    });

    await expectLater(
      apiAt('http://127.0.0.1:${server.port}', timeout: const Duration(seconds: 1)).project(42),
      throwsA(
        isA<RemoteUnreachable>()
            .having((e) => e.reason, 'reason', UnreachableReason.timeout)
            .having((e) => e.seconds, 'seconds', 1),
      ),
    );
  });

  test('a redirected push is not sent again, not even on the same origin', () async {
    for (final status in [301, 302, 303, 307, 308]) {
      final (server, seen) = await serve((r) async {
        await r.drain<void>();
        redirect(r, '/elsewhere', status: status);
      });

      await expectLater(
        apiAt('http://127.0.0.1:${server.port}').commit(42, 'main', 'msg', const [
          CommitAction(action: 'create', filePath: 'a.yaml', content: 'a'),
        ]),
        redirectsTo('http://127.0.0.1:${server.port}/elsewhere', status: status),
      );
      expect(seen, ['POST $newPath/repository/commits $token']);
    }
  });

  test('a redirect without an address is an error', () async {
    final (server, seen) = await serve((r) => r.response.statusCode = 302);

    await expectLater(
      apiAt('http://127.0.0.1:${server.port}').project(42),
      redirectsTo(null, status: 302),
    );
    expect(seen, hasLength(1));
  });
}
