import 'package:flatplan/src/components/sync_texts.dart';
import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/localized_app.dart';

/// One store under test on a repository of its own, and what the contract
/// needs to look at and change that repository behind the store's back.
class StoreHarness {
  /// Folder `budget` on branch `main` of a fresh, empty repository, or on a
  /// new branch with no files that the harness uses in place of `main`.
  final RemoteStore store;

  /// Another store on the same repository.
  final RemoteStore Function({String folder, String branch}) storeFor;

  /// Creates or replaces the file at the repository path [path] on `main`
  /// in a commit of its own, the way another client or the web UI would.
  final Future<void> Function(String path, String content) putRemote;

  /// The commit `main` points at; null before the first commit.
  final Future<String?> Function() head;

  final Future<void> Function() dispose;

  /// Whether the repository has no commit before the first push, so that
  /// [head] starts out null. False for a new branch with no files in a
  /// repository that has commits: the branch already points at a commit.
  final bool startsWithoutCommits;

  /// Whether the first push into an empty repository lands only the first
  /// file by name and throws [RemoteConflict] for the rest, as GitHub's store
  /// does by design (its contents API is the only write an empty repository
  /// accepts). The contract then writes its multi-file batches the way the
  /// engine does: it catches the conflict, lists the repository and sends
  /// what is left. False for every provider that lands the batch whole.
  final bool firstPushLandsOneFile;

  const StoreHarness({
    required this.store,
    required this.storeFor,
    required this.putRemote,
    required this.head,
    required this.dispose,
    this.startsWithoutCommits = true,
    this.firstPushLandsOneFile = false,
  });
}

RemotePut _create(String name, String content) => RemotePut(name: name, content: content, expectedVersion: null);

/// Creates [files] in the harness's empty repository and returns their
/// versions, however many requests the provider needs. A provider that
/// lands a batch whole gets one `writeBatch`. One that lands the first file
/// and throws [RemoteConflict] for the rest ([StoreHarness.firstPushLandsOneFile])
/// gets what the engine does next: list the repository, take what has landed
/// with its listed version, and send the rest again, against that listing.
Future<Map<String, String>> _createAll(StoreHarness h, List<RemotePut> files) async {
  if (!h.firstPushLandsOneFile) return h.store.writeBatch(files);
  final versions = <String, String>{};
  var batch = files;
  // The engine gives a sync three rounds.
  for (var round = 0; round < 3; round++) {
    try {
      return {...versions, ...await h.store.writeBatch(batch)};
    } on RemoteConflict catch (conflict) {
      final listed = await h.store.listTree();
      final left = conflict.names.toSet();
      for (final file in batch) {
        final landed = listed[file.name];
        if (!left.contains(file.name) && landed != null) versions[file.name] = landed;
      }
      batch = [
        for (final file in batch)
          if (left.contains(file.name))
            RemotePut(name: file.name, content: file.content, expectedVersion: listed[file.name]),
      ];
    }
  }
  throw StateError('Still in conflict after three rounds: ${batch.map((f) => f.name).join(', ')}');
}

Matcher _throwsConflict(List<String> names) =>
    throwsA(isA<RemoteConflict>().having((c) => c.names, 'names', names));

/// The error a store gives for a branch the repository does not have, as
/// the view words it for every provider (a provider that has not been
/// retyped yet still carries the sentence in the exception's own text).
Matcher _throwsBranchMissing(String branch) => throwsA(
  isA<Exception>().having(
    (e) => e is SyncProblem ? syncProblemText(enL10n, e) : e.toString(),
    'message',
    contains("Branch '$branch' was not found"),
  ),
);

/// What every [RemoteStore] must do against a real server, whatever the
/// provider: the engine's safety rests on these answers. [create] makes a
/// harness on a new repository for each test. The tests are skipped, with
/// [skip] as the reason, when it is not null.
void runStoreContract(String label, Future<StoreHarness> Function() create, {String? skip}) {
  group(label, skip: skip, () {
    late StoreHarness h;

    setUp(() async {
      h = await create();
      addTearDown(h.dispose);
    });

    test('a new empty repository lists as empty', () async {
      if (h.startsWithoutCommits) expect(await h.head(), isNull);
      expect(await h.store.listTree(), isEmpty);
      expect(await h.storeFor(folder: '').listTree(), isEmpty);
    });

    test('the first push creates the branch and the folder', () async {
      final versions = await h.store.writeBatch([_create('2026-09-september.yaml', 'id: p1\n')]);

      expect(await h.head(), isNotNull);
      expect(await h.store.listTree(), versions);
      // The folder is a folder: the root holds no file of its own.
      expect(await h.storeFor(folder: '').listTree(), isEmpty);
      final file = await h.store.read('2026-09-september.yaml');
      expect(file.content, 'id: p1\n');
      expect(file.version, versions['2026-09-september.yaml']);
    });

    test('returned versions equal the listed versions', () async {
      final created = await _createAll(h, [_create('a.yaml', 'a'), _create('b.yaml', 'b'), _create('c.yaml', 'c')]);
      expect(created.keys, unorderedEquals(['a.yaml', 'b.yaml', 'c.yaml']));
      expect(await h.store.listTree(), created);

      final changed = await h.store.writeBatch([
        RemotePut(name: 'a.yaml', content: 'a2', expectedVersion: created['a.yaml']),
        RemoteDelete(name: 'b.yaml', expectedVersion: created['b.yaml']!),
        _create('d.yaml', 'd'),
      ]);

      expect(changed.keys, unorderedEquals(['a.yaml', 'd.yaml']));
      expect(changed['a.yaml'], isNot(created['a.yaml']));
      final listed = await h.store.listTree();
      expect(listed, {'a.yaml': changed['a.yaml'], 'c.yaml': created['c.yaml'], 'd.yaml': changed['d.yaml']});
      for (final MapEntry(key: name, value: version) in listed.entries) {
        expect((await h.store.read(name)).version, version, reason: name);
      }
    });

    test('multi-byte content round-trips', () async {
      const content = 'note: Café – 5 €, Бюджет\n';

      final versions = await h.store.writeBatch([_create('2026-09-september.yaml', content)]);

      final file = await h.store.read('2026-09-september.yaml');
      expect(file.content, content);
      expect(file.version, versions['2026-09-september.yaml']);
      expect(await h.store.listTree(), versions);
    });

    test('a folder with a space and non-ASCII name round-trips', () async {
      final store = h.storeFor(folder: 'мой бюджет');

      final created = await store.writeBatch([_create('2026-09-september.yaml', 'id: p1\n')]);
      expect(await store.listTree(), created);
      final updated = await store.writeBatch([
        RemotePut(name: '2026-09-september.yaml', content: 'id: p2\n', expectedVersion: created['2026-09-september.yaml']),
      ]);

      expect(await store.listTree(), updated);
      expect((await store.read('2026-09-september.yaml')).content, 'id: p2\n');
      expect(await h.store.listTree(), isEmpty, reason: 'the budget folder does not exist');
    });

    test('a stale put is a conflict and the head does not move', () async {
      final versions = await h.store.writeBatch([_create('a.yaml', 'v1')]);
      await h.putRemote('budget/a.yaml', 'theirs');
      await h.putRemote('budget/b.yaml', 'theirs too');
      final head = await h.head();

      await expectLater(
        h.store.writeBatch([
          RemotePut(name: 'a.yaml', content: 'mine', expectedVersion: versions['a.yaml']),
          _create('b.yaml', 'mine too'),
        ]),
        _throwsConflict(['a.yaml', 'b.yaml']),
      );
      expect(await h.head(), head);
      expect((await h.store.read('a.yaml')).content, 'theirs');
      expect((await h.store.read('b.yaml')).content, 'theirs too');
    });

    test('a stale delete is a conflict and the head does not move', () async {
      final versions = await h.store.writeBatch([_create('a.yaml', 'v1')]);
      await h.putRemote('budget/a.yaml', 'theirs');
      final head = await h.head();

      await expectLater(
        h.store.writeBatch([RemoteDelete(name: 'a.yaml', expectedVersion: versions['a.yaml']!)]),
        _throwsConflict(['a.yaml']),
      );
      expect(await h.head(), head);
      expect((await h.store.read('a.yaml')).content, 'theirs');
    });

    test('an identical push sends nothing and the head does not move', () async {
      final versions = await _createAll(h, [_create('a.yaml', 'a'), _create('b.yaml', 'b')]);
      final head = await h.head();

      final again = await h.store.writeBatch([
        RemotePut(name: 'a.yaml', content: 'a', expectedVersion: versions['a.yaml']),
        RemotePut(name: 'b.yaml', content: 'b', expectedVersion: versions['b.yaml']),
      ]);

      expect(again, versions);
      expect(await h.head(), head);
    });

    test('a missing folder on an existing branch is empty', () async {
      await h.putRemote('README.md', 'not a period');

      expect(await h.store.listTree(), isEmpty);
      expect(await h.storeFor(folder: 'elsewhere/deeper').listTree(), isEmpty);
    });

    // On a repository with commits, so the answer for an unknown ref is
    // the server's own and not an empty repository's.
    test('a missing branch is an error', () async {
      await h.store.writeBatch([_create('a.yaml', 'a')]);
      final head = await h.head();

      for (final folder in ['budget', '', 'missing']) {
        await expectLater(
          h.storeFor(folder: folder, branch: 'nope').listTree(),
          _throwsBranchMissing('nope'),
          reason: "folder '$folder'",
        );
      }
      await expectLater(h.storeFor(branch: 'nope').writeBatch([_create('b.yaml', 'b')]), _throwsBranchMissing('nope'));
      expect(await h.head(), head);
    });

    test('a 120-file folder lists completely', () async {
      final versions = await _createAll(h, [
        for (var i = 0; i < 120; i++) _create('period-${i.toString().padLeft(3, '0')}.yaml', 'id: p$i\n'),
      ]);

      final tree = await h.store.listTree();

      expect(tree.length, 120);
      expect(tree, versions);
    });
  });
}
