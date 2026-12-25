import 'dart:async';
import 'dart:io';

import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'workspace_contract.dart';

/// Records each notification and whether the file existed at that moment,
/// which proves the mark happens before the write lands.
class _RecordingListener implements WorkspaceChangeListener {
  _RecordingListener(this.dir);
  final String dir;
  final List<String> names = [];
  final List<bool> existedAtNotify = [];

  @override
  Future<void> onChanged(String name) async {
    names.add(name);
    existedAtNotify.add(File(p.join(dir, name)).existsSync());
  }
}

/// Fails every notification, as a sync journal that cannot be saved does;
/// first runs [before], if set.
class _FailingListener implements WorkspaceChangeListener {
  void Function(String name)? before;

  @override
  Future<void> onChanged(String name) async {
    before?.call(name);
    throw const FileSystemException('Journal could not be saved');
  }
}

void main() {
  runWorkspaceContract(
    'MemoryWorkspace',
    ({listener}) async => MemoryWorkspace(changeListener: listener),
  );

  group('DirectoryWorkspace', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('flatplan_ws_');
    });

    tearDown(() {
      if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
    });

    runWorkspaceContract(
      'DirectoryWorkspace',
      ({listener}) async => DirectoryWorkspace(
        p.join(tempDir.path, 'files'),
        changeListener: listener,
      ),
    );

    /// Every entry in [dir] as the file system has it, temporary files too.
    List<String> rawNames(String dir) =>
        [for (final e in Directory(dir).listSync()) p.basename(e.path)]..sort();

    test('a write leaves no temporary file behind', () async {
      final ws = DirectoryWorkspace(tempDir.path);

      await ws.writeString('a.yaml', 'one');
      await ws.writeStringIf('a.yaml', 'two', expected: 'one');
      await ws.writeStringIf('a.yaml', 'x', expected: 'nope');
      await ws.writeStringIf('b.yaml', 'new', expected: null);
      await ws.writeStringIf('b.yaml', 'x', expected: null);

      expect(rawNames(tempDir.path), ['a.yaml', 'b.yaml']);
      expect(File(p.join(tempDir.path, 'a.yaml')).readAsStringSync(), 'two');
      expect(File(p.join(tempDir.path, 'b.yaml')).readAsStringSync(), 'new');
    });

    test('temporary files are never listed, and are named as such', () async {
      File(p.join(tempDir.path, '.flatplan-ab12.tmp')).writeAsStringSync('x');
      File(p.join(tempDir.path, 'a.yaml')).writeAsStringSync('x');

      expect(await DirectoryWorkspace(tempDir.path).listFiles(), ['a.yaml']);
      expect(DirectoryWorkspace.isTemporaryName('.flatplan-ab12.tmp'), isTrue);
      expect(DirectoryWorkspace.isTemporaryName('a.yaml'), isFalse);
      expect(DirectoryWorkspace.isTemporaryName('.flatplan-x.yaml'), isFalse);
    });

    test('a temporary file names the file it was written for', () {
      expect(
        DirectoryWorkspace.targetOfTemporary(
          '.flatplan-ab12~2026-12-december.yaml.tmp',
        ),
        '2026-12-december.yaml',
      );
      expect(
        DirectoryWorkspace.targetOfTemporary('.flatplan-ab12.tmp'),
        isNull,
      );
      expect(
        DirectoryWorkspace.targetOfTemporary('.flatplan-ab12~.tmp'),
        isNull,
      );
      expect(DirectoryWorkspace.targetOfTemporary('a.yaml'), isNull);
    });

    test(
      'a write in progress carries its target in the temporary name',
      () async {
        final names = <String>[];
        final ws = DirectoryWorkspace(
          tempDir.path,
          changeListener: _CallbackListener((_) {
            names.addAll(rawNames(tempDir.path));
          }),
        );

        await ws.writeString('2026-12-december.yaml', 'x');

        final temps = names.where(DirectoryWorkspace.isTemporaryName).toList();
        expect(temps, hasLength(1));
        expect(
          DirectoryWorkspace.targetOfTemporary(temps.single),
          '2026-12-december.yaml',
        );
      },
    );

    test('lists a temporary file left by a crash once it is old', () async {
      final ws = DirectoryWorkspace(tempDir.path);
      final old = File(p.join(tempDir.path, '.flatplan-old.tmp'))
        ..writeAsStringSync('id: p1');
      old.setLastModifiedSync(
        DateTime.now().subtract(const Duration(minutes: 5)),
      );
      File(p.join(tempDir.path, '.flatplan-fresh.tmp')).writeAsStringSync('x');

      expect(await ws.listInterruptedWrites(), ['.flatplan-old.tmp']);
      expect(await ws.readString('.flatplan-old.tmp'), 'id: p1');
    });

    test('watch hints at a file another program writes', () async {
      final ws = DirectoryWorkspace(tempDir.path);
      final hint = Completer<void>();
      final sub = ws.watch().listen((_) {
        if (!hint.isCompleted) hint.complete();
      });
      addTearDown(sub.cancel);
      // Give the watcher a moment to start before the outside write.
      await Future<void>.delayed(const Duration(milliseconds: 100));

      File(p.join(tempDir.path, 'outside.yaml')).writeAsStringSync('x');

      await hint.future.timeout(const Duration(seconds: 5));
    });

    test('a write whose change mark fails leaves no temporary file', () async {
      final ws = DirectoryWorkspace(
        tempDir.path,
        changeListener: _FailingListener(),
      );
      File(p.join(tempDir.path, 'a.yaml')).writeAsStringSync('one');

      await expectLater(
        ws.writeString('a.yaml', 'two'),
        throwsA(isA<FileSystemException>()),
      );
      await expectLater(
        ws.writeStringIf('a.yaml', 'two', expected: 'one'),
        throwsA(isA<FileSystemException>()),
      );
      await expectLater(
        ws.writeStringIf('b.yaml', 'new', expected: null),
        throwsA(isA<FileSystemException>()),
      );

      expect(tempDir.listSync().map((e) => p.basename(e.path)), ['a.yaml']);
      expect(File(p.join(tempDir.path, 'a.yaml')).readAsStringSync(), 'one');
    });

    test(
      'a failed create leaves a file another program filled meanwhile',
      () async {
        final listener = _FailingListener();
        final ws = DirectoryWorkspace(tempDir.path, changeListener: listener);
        listener.before = (name) =>
            File(p.join(tempDir.path, name)).writeAsStringSync('theirs');

        await expectLater(
          ws.writeStringIf('b.yaml', 'mine', expected: null),
          throwsA(isA<FileSystemException>()),
        );

        expect(
          File(p.join(tempDir.path, 'b.yaml')).readAsStringSync(),
          'theirs',
        );
      },
    );

    test('a long name in a non-Latin script can be written', () async {
      final ws = DirectoryWorkspace(tempDir.path);
      // 240 bytes in UTF-8: a valid file name, too long to carry inside a
      // temporary file's name.
      final name = '${'я' * 120}.yaml';

      await ws.writeString(name, 'x');

      expect(await ws.readString(name), 'x');
      expect(await ws.listFiles(), [name]);
    });

    test('a cancelled watch lets go of the folder at once', () async {
      final ws = DirectoryWorkspace(tempDir.path);
      final sub = ws.watch().listen((_) {});
      await Future<void>.delayed(const Duration(milliseconds: 100));

      // No file event follows: the cancel must not wait for one.
      await sub.cancel().timeout(const Duration(seconds: 1));
    });

    test('watch of a missing folder ends quietly', () async {
      final ws = DirectoryWorkspace(p.join(tempDir.path, 'nowhere'));

      expect(await ws.watch().toList(), isEmpty);
    });

    group('a folder the app may not create', () {
      late String missing;
      late DirectoryWorkspace ws;

      setUp(() {
        missing = p.join(tempDir.path, 'unmounted');
        ws = DirectoryWorkspace(missing, createFolder: false);
      });

      test('reports itself missing on list and on every write', () async {
        Matcher folderMissing() => throwsA(
          isA<WorkspaceFolderMissing>().having((e) => e.path, 'path', missing),
        );
        await expectLater(ws.listFiles(), folderMissing());
        await expectLater(ws.writeString('a.yaml', 'x'), folderMissing());
        await expectLater(
          ws.writeStringIf('a.yaml', 'x', expected: null),
          folderMissing(),
        );
        expect(Directory(missing).existsSync(), isFalse);
      });

      test('works as usual once the folder is there', () async {
        Directory(missing).createSync();

        await ws.writeString('a.yaml', 'x');

        expect(await ws.listFiles(), ['a.yaml']);
      });
    });

    test('creates the folder on first write', () async {
      final dir = p.join(tempDir.path, 'fresh');
      final ws = DirectoryWorkspace(dir);
      expect(Directory(dir).existsSync(), isFalse);

      await ws.writeString('a.yaml', 'x');

      expect(File(p.join(dir, 'a.yaml')).readAsStringSync(), 'x');
    });

    test('lists only regular files, not subfolders', () async {
      final ws = DirectoryWorkspace(tempDir.path);
      Directory(p.join(tempDir.path, 'sub')).createSync();
      await ws.writeString('a.yaml', 'x');

      expect(await ws.listFiles(), ['a.yaml']);
    });

    test('displayPath is the folder path', () {
      expect(DirectoryWorkspace('/tmp/x').displayPath, '/tmp/x');
    });

    test('notifies the listener before a write lands and on delete', () async {
      final listener = _RecordingListener(tempDir.path);
      final ws = DirectoryWorkspace(tempDir.path, changeListener: listener);

      await ws.writeString('a.yaml', 'x');
      expect(listener.names, ['a.yaml']);
      expect(listener.existedAtNotify, [false]);

      await ws.delete('a.yaml');
      expect(listener.names, ['a.yaml', 'a.yaml']);
    });

    test('does not notify when deleting a missing file', () async {
      final listener = _RecordingListener(tempDir.path);
      final ws = DirectoryWorkspace(tempDir.path, changeListener: listener);

      await ws.delete('missing.yaml');

      expect(listener.names, isEmpty);
    });
  });

  group('MemoryWorkspace', () {
    test('notifies the listener on write and delete', () async {
      final calls = <String>[];
      final ws = MemoryWorkspace(changeListener: _CallbackListener(calls.add));

      await ws.writeString('a.yaml', 'x');
      await ws.delete('a.yaml');
      await ws.delete('a.yaml');

      expect(calls, ['a.yaml', 'a.yaml']);
    });

    test('watch hints after writes, deletes and notifyChanged', () async {
      final ws = MemoryWorkspace();
      var hints = 0;
      final sub = ws.watch().listen((_) => hints++);
      addTearDown(sub.cancel);

      await ws.writeString('a.yaml', 'x');
      await ws.writeStringIf('a.yaml', 'y', expected: 'x');
      await ws.delete('a.yaml');
      ws.files['b.yaml'] = 'outside';
      ws.notifyChanged();
      await Future<void>.delayed(Duration.zero);

      expect(hints, 4);
    });

    test('has no interrupted writes', () async {
      expect(await MemoryWorkspace().listInterruptedWrites(), isEmpty);
    });

    test('two instances over one map see each other\'s files', () async {
      final shared = <String, String>{};
      final a = MemoryWorkspace(files: shared);
      final b = MemoryWorkspace(files: shared);

      await a.writeString('x.yaml', 'from a');

      expect(await b.readString('x.yaml'), 'from a');
      await b.delete('x.yaml');
      expect(await a.exists('x.yaml'), isFalse);
    });
  });
}

class _CallbackListener implements WorkspaceChangeListener {
  _CallbackListener(this.callback);
  final void Function(String) callback;

  @override
  Future<void> onChanged(String name) async => callback(name);
}
