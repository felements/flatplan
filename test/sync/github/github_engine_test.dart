import 'dart:io' show SocketException;

import 'package:flatplan/src/components/sync_texts.dart';
import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flatplan/src/sync/conflict_policy.dart';
import 'package:flatplan/src/sync/git_host/git_blob.dart';
import 'package:flatplan/src/sync/github/github_api.dart';
import 'package:flatplan/src/sync/github/github_remote_store.dart';
import 'package:flatplan/src/sync/github/github_settings.dart';
import 'package:flatplan/src/sync/sync_engine.dart';
import 'package:flatplan/src/sync/sync_journal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../helpers/localized_app.dart';
import 'fake_github.dart';

final fixedNow = DateTime(2026, 9, 16, 14, 32);

String period(String lastModified, {String note = ''}) => 'id: p1\nlast_modified: $lastModified\nnote: $note\n';

void main() {
  late FakeGitHub github;
  late Map<String, String> files;
  late MemoryWorkspace app;
  late SyncJournal journal;
  late SyncEngine engine;

  /// An engine over the mirror [files] and its [journal], talking to GitHub
  /// through [client]; another device's own mirror and journal when given.
  SyncEngine engineOver(http.Client client, {Map<String, String>? mirror, SyncJournal? journalOf}) => SyncEngine(
    mirror: MemoryWorkspace(files: mirror ?? files),
    remote: GitHubRemoteStore(
      api: GitHubApi(client: client, baseUrl: FakeGitHub.baseUrl, token: github.validToken),
      settings: const GitHubSettings(owner: 'alice', repo: 'budget', repoId: 42, branch: 'main', folder: 'budget'),
    ),
    journal: journalOf ?? journal,
    policy: ConflictPolicy(timestampOf: periodLastModified, derivedFiles: {'current_stats.md'}, now: () => fixedNow),
  );

  /// The whole tree at the head of `main`.
  Map<String, String> remote() => github.commits[github.head('main')]?.tree ?? const {};

  /// How many commits `main` holds.
  int commitCount() {
    var count = 0;
    for (String? c = github.head('main'); c != null; c = github.commits[c]!.parent) {
      count++;
    }
    return count;
  }

  bool hasConflictCopy(Iterable<String> names) => names.any((k) => k.contains('.conflict-'));

  /// Every request that could change the repository: anything but a GET.
  List<String> writes() => [
    for (final c in github.calls)
      if (!c.startsWith('GET ')) c,
  ];

  setUp(() {
    github = FakeGitHub();
    files = {};
    journal = SyncJournal();
    app = MemoryWorkspace(files: files, changeListener: journal);
    engine = engineOver(github.client);
  });

  test('first pull mirrors the folder and ignores other paths', () async {
    github.addCommit('main', {'budget/a.yaml': period('2026-09-01T00:00:00'), 'README.md': 'not a period'});

    expect(await engine.pull(), isNull);
    expect(files.keys, ['a.yaml']);
    expect(journal.baseline['a.yaml']?.version, gitBlobSha(period('2026-09-01T00:00:00')));
  });

  test('a push creates the folder in an empty repository', () async {
    await app.writeString('a.yaml', period('2026-09-01T00:00:00'));

    expect(await engine.push(), isNull);
    expect(remote(), {'budget/a.yaml': period('2026-09-01T00:00:00')});
    expect(github.refs.keys, ['main']);
    expect(writes(), ['PUT /repos/alice/budget/contents/budget/a.yaml']);
    expect(journal.dirty, isEmpty);
  });

  test('a second push after a local edit updates in place', () async {
    await app.writeString('a.yaml', period('2026-09-01T00:00:00'));
    await engine.push();
    await app.writeString('a.yaml', period('2026-09-02T00:00:00'));

    expect(await engine.push(), isNull);
    expect(remote(), {'budget/a.yaml': period('2026-09-02T00:00:00')});
    expect(commitCount(), 2);
    expect(journal.dirty, isEmpty);
  });

  test('a local delete reaches the remote', () async {
    await app.writeString('a.yaml', 'x');
    await engine.push();
    await app.delete('a.yaml');

    expect(await engine.push(), isNull);
    expect(remote(), isEmpty);
    expect(journal.baseline, isEmpty);
  });

  test('deleting the only period file empties the repository, and another device follows', () async {
    await app.writeString('a.yaml', period('2026-09-01T00:00:00'));
    expect(await engine.push(), isNull);
    final otherFiles = <String, String>{};
    final otherJournal = SyncJournal();
    final other = engineOver(github.client, mirror: otherFiles, journalOf: otherJournal);
    expect(await other.pull(), isNull);
    expect(otherFiles.keys, ['a.yaml']);

    await app.delete('a.yaml');
    expect(await engine.push(), isNull);

    // GitHub refuses a tree with no entries: the push commits the empty tree.
    expect(remote(), isEmpty);
    expect(commitCount(), 2);
    expect(github.head('main'), isNotNull);
    expect(files, isEmpty);
    expect(journal.baseline, isEmpty);
    expect(journal.dirty, isEmpty);

    expect(await other.pull(), isNull);

    expect(otherFiles, isEmpty);
    expect(otherJournal.baseline, isEmpty);
    expect(hasConflictCopy(otherFiles.keys), isFalse);
    expect(hasConflictCopy(remote().keys), isFalse);
    expect(await other.push(), isNull);
    expect(remote(), isEmpty);
  });

  test('a remote edit that is newer wins and keeps a side file', () async {
    await app.writeString('a.yaml', period('2026-09-01T00:00:00', note: 'mine'));
    await engine.push();
    github.addCommit('main', {'budget/a.yaml': period('2026-09-05T00:00:00', note: 'theirs')});
    await app.writeString('a.yaml', period('2026-09-03T00:00:00', note: 'mine2'));

    expect(await engine.push(), isNull);
    expect(files['a.yaml'], contains('theirs'));
    expect(hasConflictCopy(files.keys), isTrue);
    expect(remote()['budget/a.yaml'], contains('theirs'));
    expect(hasConflictCopy(remote().keys), isTrue);
  });

  test('a rejected token is an error, not offline', () async {
    github.validToken = 'rotated';
    await app.writeString('a.yaml', 'x');

    final failure = await engine.push();
    expect(failure, isNotNull);
    expect(failure!.isOffline, isFalse);
    expect(failure.needsAttention, isTrue);
    expect(syncProblemText(enL10n, failure.problem), 'GitHub rejected the token. Replace it in the vault settings.');
    expect(journal.dirty, contains('a.yaml'));
  });

  test('a dropped connection is offline and keeps everything dirty', () async {
    github.throwOnRequest[''] = const SocketException('connection refused');
    await app.writeString('a.yaml', 'x');

    final failure = await engine.push();
    expect(failure!.isOffline, isTrue);
    expect(journal.dirty, contains('a.yaml'));
  });

  test('a renamed repository fails the pull and keeps the mirror', () async {
    github.addCommit('main', {'budget/a.yaml': period('2026-09-01T00:00:00')});
    expect(await engine.pull(), isNull);
    github.renamedTo = 'alice/money';

    final failure = await engine.pull();

    expect(failure, isNotNull);
    expect(failure!.needsAttention, isTrue);
    expect(failure.isOffline, isFalse);
    expect(syncProblemText(enL10n, failure.problem), 'alice/budget was renamed to alice/money. Create a new vault for it.');
    expect(files.keys, ['a.yaml']);
    expect(journal.baseline.keys, ['a.yaml']);
  });

  test('a repository recreated at the same path fails the pull and keeps the mirror', () async {
    github.addCommit('main', {'budget/a.yaml': period('2026-09-01T00:00:00')});
    expect(await engine.pull(), isNull);
    github.recreatedId = 99;

    final failure = await engine.pull();

    expect(failure, isNotNull);
    expect(failure!.needsAttention, isTrue);
    expect(
      syncProblemText(enL10n, failure.problem),
      'alice/budget is no longer the repository this vault was created with. Create a new vault.',
    );
    expect(files.keys, ['a.yaml']);
    expect(journal.baseline.keys, ['a.yaml']);

    await app.writeString('b.yaml', period('2026-09-02T00:00:00'));
    final pushed = await engine.push();

    expect(pushed!.needsAttention, isTrue);
    expect(writes(), isEmpty);
    expect(files.keys, unorderedEquals(['a.yaml', 'b.yaml']));
    expect(journal.dirty, contains('b.yaml'));
  });

  test('an archived repository still pulls but keeps local edits dirty', () async {
    github.addCommit('main', {'budget/a.yaml': period('2026-09-01T00:00:00')});
    github.archived = true;
    expect(await engine.pull(), isNull);
    await app.writeString('b.yaml', period('2026-09-02T00:00:00'));

    final failure = await engine.push();

    expect(failure!.needsAttention, isTrue);
    expect(syncProblemText(enL10n, failure.problem), 'alice/budget is archived on GitHub, so nothing can be pushed to it.');
    expect(writes(), isEmpty);
    expect(journal.dirty, contains('b.yaml'));
  });

  test('a three-file first push into an empty repository completes in two commits', () async {
    for (final name in ['c.yaml', 'a.yaml', 'b.yaml']) {
      await app.writeString(name, period('2026-09-01T00:00:00', note: name));
    }

    expect(await engine.push(), isNull);

    expect(remote(), {
      for (final name in ['a.yaml', 'b.yaml', 'c.yaml']) 'budget/$name': period('2026-09-01T00:00:00', note: name),
    });
    expect(commitCount(), 2);
    expect(github.commitMessages, ['FlatPlan sync: 1 file', 'FlatPlan sync: 2 files']);
    expect(writes(), [
      'PUT /repos/alice/budget/contents/budget/a.yaml',
      'POST /repos/alice/budget/git/trees',
      'POST /repos/alice/budget/git/commits',
      'PATCH /repos/alice/budget/git/refs/heads/main',
    ]);
    expect(hasConflictCopy(files.keys), isFalse);
    expect(hasConflictCopy(remote().keys), isFalse);
    expect(journal.dirty, isEmpty);
    expect(journal.baseline.keys, unorderedEquals(['a.yaml', 'b.yaml', 'c.yaml']));
  });

  test('an interrupted first push completes on the next sync without a conflict copy', () async {
    // GitHub applies the first file, and the answer is lost on the way back.
    var dropped = false;
    engine = engineOver(
      MockClient((request) async {
        final copy = http.Request(request.method, request.url)
          ..headers.addAll(request.headers)
          ..bodyBytes = request.bodyBytes;
        final answer = await http.Response.fromStream(await github.client.send(copy));
        if (request.method == 'PUT' && !dropped) {
          dropped = true;
          throw http.ClientException('Connection closed while receiving data', request.url);
        }
        return answer;
      }),
    );
    for (final name in ['a.yaml', 'b.yaml', 'c.yaml']) {
      await app.writeString(name, period('2026-09-01T00:00:00', note: name));
    }

    final failure = await engine.push();

    expect(failure!.isOffline, isTrue);
    expect(remote(), {'budget/a.yaml': period('2026-09-01T00:00:00', note: 'a.yaml')});
    expect(journal.dirty, containsAll(['a.yaml', 'b.yaml', 'c.yaml']));

    expect(await engine.push(), isNull);

    expect(remote(), {
      for (final name in ['a.yaml', 'b.yaml', 'c.yaml']) 'budget/$name': period('2026-09-01T00:00:00', note: name),
    });
    expect(commitCount(), 2);
    expect(hasConflictCopy(files.keys), isFalse);
    expect(hasConflictCopy(remote().keys), isFalse);
    expect(journal.dirty, isEmpty);
  });

  test('another device initialising the repository first keeps its files', () async {
    await app.writeString('a.yaml', period('2026-09-01T00:00:00', note: 'mine a'));
    await app.writeString('c.yaml', period('2026-09-01T00:00:00', note: 'mine c'));
    // Between this device's listing (empty) and its first file, another
    // device pushes a file of another name and a newer copy of a shared one.
    github.beforeCreateFile = () {
      github.beforeCreateFile = null;
      github.addCommit('main', {
        'budget/b.yaml': period('2026-09-02T00:00:00', note: 'theirs b'),
        'budget/c.yaml': period('2026-09-05T00:00:00', note: 'theirs c'),
      });
    };

    expect(await engine.push(), isNull);

    final tree = remote();
    expect(tree['budget/a.yaml'], contains('mine a'));
    expect(tree['budget/b.yaml'], contains('theirs b'));
    expect(tree['budget/c.yaml'], contains('theirs c'), reason: 'newest wins');
    final copies = [
      for (final k in tree.keys)
        if (k.contains('.conflict-')) k,
    ];
    expect(copies, [startsWith('budget/c.conflict-')]);
    expect(tree[copies.single], contains('mine c'), reason: 'the older version is kept beside it');
    expect(files, {for (final e in tree.entries) e.key.substring('budget/'.length): e.value});
    expect(journal.dirty, isEmpty);
  });
}
