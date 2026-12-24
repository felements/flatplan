import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:path/path.dart' as p;

import '../sync/lock.dart';

/// Told about every write and delete in a workspace, before it happens.
///
/// The sync journal implements this to mark a file dirty, so a crash a
/// millisecond after the write still leaves the change scheduled.
abstract interface class WorkspaceChangeListener {
  Future<void> onChanged(String name);
}

/// Throws [ArgumentError] unless [name] is a plain file name.
///
/// A workspace is flat, and names reach it from a remote store's tree
/// listing, which a provider controls, so `../` or a subfolder must never be
/// joined onto the vault's path.
void assertSafeName(String name) {
  if (name.isEmpty ||
      name == '.' ||
      name == '..' ||
      name.contains('/') ||
      name.contains(r'\') ||
      p.basename(name) != name) {
    throw ArgumentError.value(name, 'name', 'Not a plain file name');
  }
}

/// A user-picked vault folder that is not there (an unplugged disk, an
/// unmounted share). The app never creates such a folder again: files written
/// into an empty mount point would be hidden once the share is back.
class WorkspaceFolderMissing implements Exception {
  final String path;

  const WorkspaceFolderMissing(this.path);

  /// A debug form, never shown to a person.
  @override
  String toString() => '$runtimeType($path)';
}

/// The only surface domain storage code uses to touch a vault's files.
///
/// Flat: names are plain file names, there are no subfolders.
abstract interface class VaultWorkspace {
  /// Human-readable location for the UI and error messages.
  String get displayPath;

  /// Names of regular files, sorted. Empty when nothing exists yet.
  Future<List<String>> listFiles();

  /// Whether the folder behind the workspace is there. A sync engine reads
  /// a file missing from its mirror as a deletion only while the mirror's
  /// folder exists: a mirror deleted under a push must never empty the
  /// remote.
  Future<bool> folderExists();

  Future<bool> exists(String name);

  /// Throws when [name] does not exist.
  Future<String> readString(String name);

  /// Creates the folder when needed.
  Future<void> writeString(String name, String content);

  /// Writes [content] to [name] only if the file holds exactly [expected]
  /// right before it is replaced. A null [expected] means the file must not
  /// exist, and the name is then taken exclusively. Returns false, and writes
  /// nothing, when the file holds anything else.
  Future<bool> writeStringIf(
    String name,
    String content, {
    required String? expected,
  });

  /// A no-op when [name] does not exist.
  Future<void> delete(String name);

  /// Hints that files may have changed. A hint is not a list of changes, and
  /// it may also follow this workspace's own writes. It may never fire: some
  /// file systems cannot be watched, so the app also checks on its own.
  Stream<void> watch();

  /// Files a write left behind when the app stopped in the middle of it,
  /// older than [age]. They never appear in [listFiles], and may hold a
  /// version newer than the file they were meant to replace.
  Future<List<String>> listInterruptedWrites({
    Duration age = const Duration(minutes: 1),
  });

  /// The file an interrupted write from [listInterruptedWrites] was meant to
  /// replace, or null when it does not say.
  String? targetOfInterruptedWrite(String name);

  /// Whether the files live in a place of the person's own that can go away
  /// under the app: a folder they picked, on a disk that may be unplugged
  /// or a share that may be unmounted. Missing, or emptied of every period
  /// file at once, such a place is unavailable rather than empty, and
  /// nothing is written into it. False for the app's own storage.
  bool get mayVanish;
}

/// A workspace over a real folder. Used both for the user's own folder and
/// for the app-private mirror of a remote vault; the [changeListener] is
/// the only difference between the two.
///
/// Every write goes to a temporary file in the folder first and is renamed
/// over its target, so a sync client never sees half a file.
class DirectoryWorkspace implements VaultWorkspace {
  final String path;
  final WorkspaceChangeListener? changeListener;

  /// Shared with the sync engine of a remote vault so a local write can
  /// never land while the engine is comparing or resolving that file.
  final Lock? lock;

  /// False for a folder the user picked: when it is missing, listing and
  /// writing fail with [WorkspaceFolderMissing] instead of creating it.
  final bool createFolder;

  DirectoryWorkspace(
    this.path, {
    this.changeListener,
    this.lock,
    this.createFolder = true,
  });

  static const _tempPrefix = '.flatplan-';
  static const _tempSuffix = '.tmp';
  static final _random = Random();

  /// True for the name of a temporary file this class writes before it
  /// renames it over its target. It never ends in `.yaml`, so it can never
  /// load as a period.
  static bool isTemporaryName(String name) =>
      name.startsWith(_tempPrefix) && name.endsWith(_tempSuffix);

  /// The name of the file a temporary file was written for, or null when
  /// its name does not carry one (a target too long to fit beside it).
  static String? targetOfTemporary(String name) {
    if (!isTemporaryName(name)) return null;
    final inner = name.substring(
      _tempPrefix.length,
      name.length - _tempSuffix.length,
    );
    final mark = inner.indexOf(_targetMark);
    if (mark < 0 || mark == inner.length - 1) return null;
    return inner.substring(mark + 1);
  }

  static const _targetMark = '~';

  /// In UTF-8 bytes: file systems limit a name to 255 bytes, and the rest
  /// of a temporary name takes about 32.
  static const _maxTargetInName = 200;

  /// `.flatplan-<random>~<target>.tmp`: the target is kept in the name, so a
  /// file a crash leaves behind still says which file it was meant to be.
  static String _temporaryName(String target) {
    final stamp = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final noise = _random.nextInt(1 << 32).toRadixString(36);
    final carried = utf8.encode(target).length <= _maxTargetInName
        ? '$_targetMark$target'
        : '';
    return '$_tempPrefix$stamp$noise$carried$_tempSuffix';
  }

  Future<T> _guarded<T>(Future<T> Function() action) =>
      lock?.synchronized(action) ?? action();

  @override
  String get displayPath => path;

  /// A folder the person picked ([createFolder] false) may vanish.
  @override
  bool get mayVanish => !createFolder;

  @override
  String? targetOfInterruptedWrite(String name) => targetOfTemporary(name);

  File _file(String name) => File(p.join(path, name));

  @override
  Future<List<String>> listFiles() async {
    final dir = Directory(path);
    if (!await dir.exists()) {
      if (!createFolder) throw WorkspaceFolderMissing(path);
      return const [];
    }
    final names = <String>[];
    await for (final entity in dir.list(followLinks: false)) {
      if (entity is! File) continue;
      final name = p.basename(entity.path);
      if (!isTemporaryName(name)) names.add(name);
    }
    names.sort();
    return names;
  }

  @override
  Future<bool> folderExists() => Directory(path).exists();

  @override
  Future<bool> exists(String name) {
    assertSafeName(name);
    return _file(name).exists();
  }

  @override
  Future<String> readString(String name) {
    assertSafeName(name);
    return _file(name).readAsString();
  }

  @override
  Future<void> writeString(String name, String content) {
    assertSafeName(name);
    return _guarded(() async {
      await _ensureFolder();
      final temp = await _writeTemporary(name, content);
      await _commit(temp, _file(name));
    });
  }

  @override
  Future<bool> writeStringIf(
    String name,
    String content, {
    required String? expected,
  }) {
    assertSafeName(name);
    return _guarded(() async {
      await _ensureFolder();
      final temp = await _writeTemporary(name, content);
      final target = _file(name);
      if (expected == null) {
        try {
          await target.create(exclusive: true);
        } on FileSystemException {
          await _discard(temp);
          if (await target.exists()) return false;
          rethrow;
        }
        try {
          await _commit(temp, target);
        } catch (_) {
          // The empty file is ours, unless another program filled it
          // meanwhile: then it is theirs and stays.
          await _discardIfEmpty(target);
          rethrow;
        }
        return true;
      }
      String? current;
      try {
        current = await target.readAsString();
      } on FileSystemException {
        current = null; // gone, or no longer readable: not what was expected
      }
      if (current != expected) {
        await _discard(temp);
        return false;
      }
      await _commit(temp, target);
      return true;
    });
  }

  /// Marks [target] changed and renames [temp] over it. When the mark
  /// fails (a sync journal that cannot be saved), [temp] is removed: left
  /// behind, it would later turn into a copy of the period.
  Future<void> _commit(File temp, File target) async {
    try {
      await changeListener?.onChanged(p.basename(target.path));
    } catch (_) {
      await _discard(temp);
      rethrow;
    }
    await _replace(temp, target);
  }

  Future<void> _ensureFolder() async {
    final dir = Directory(path);
    if (await dir.exists()) return;
    if (!createFolder) throw WorkspaceFolderMissing(path);
    await dir.create(recursive: true);
  }

  /// [content] in a new temporary file of the folder for [target], flushed
  /// to disk.
  Future<File> _writeTemporary(String target, String content) async {
    final temp = File(p.join(path, _temporaryName(target)));
    try {
      await temp.writeAsString(content, flush: true);
    } catch (_) {
      await _discard(temp);
      rethrow;
    }
    return temp;
  }

  /// Renames [temp] over [target], deleting [temp] if that fails. On Windows a
  /// sync client reading the target can hold it open for a moment, so the
  /// rename is tried twice more first.
  Future<void> _replace(File temp, File target) async {
    for (var attempt = 0; ; attempt++) {
      try {
        await temp.rename(target.path);
        return;
      } on FileSystemException {
        if (!Platform.isWindows || attempt >= 2) {
          await _discard(temp);
          rethrow;
        }
        await Future<void>.delayed(Duration(milliseconds: 50 * (attempt + 1)));
      }
    }
  }

  static Future<void> _discardIfEmpty(File file) async {
    try {
      if (await file.exists() && await file.length() == 0) await file.delete();
    } on FileSystemException {
      // Best effort: an empty file is skipped by every load.
    }
  }

  static Future<void> _discard(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } on FileSystemException {
      // Best effort: a leftover temporary file is listed, never loaded.
    }
  }

  @override
  Future<void> delete(String name) {
    assertSafeName(name);
    return _guarded(() async {
      final file = _file(name);
      if (!await file.exists()) return;
      await changeListener?.onChanged(name);
      await file.delete();
    });
  }

  @override
  Stream<void> watch() {
    // A controller rather than an async* generator: cancelling a generator
    // that waits inside `await for` only takes effect at the next file event,
    // and until then the system watch stays open.
    StreamSubscription<FileSystemEvent>? inner;
    var cancelled = false;
    late final StreamController<void> hints;
    void end() {
      if (!hints.isClosed) unawaited(hints.close());
    }

    hints = StreamController<void>(
      onListen: () async {
        final dir = Directory(path);
        if (!FileSystemEntity.isWatchSupported || !await dir.exists()) {
          return end();
        }
        if (cancelled) return;
        try {
          inner = dir.watch().listen(
            (_) => hints.add(null),
            // Watching failed or stopped (the folder went away, a watch
            // limit was reached): the stream ends, and the app's own checks
            // remain.
            onError: (Object _) => end(),
            onDone: end,
          );
        } on Exception {
          end();
        }
      },
      onCancel: () {
        cancelled = true;
        return inner?.cancel();
      },
    );
    return hints.stream;
  }

  @override
  Future<List<String>> listInterruptedWrites({
    Duration age = const Duration(minutes: 1),
  }) async {
    final dir = Directory(path);
    if (!await dir.exists()) return const [];
    final now = DateTime.now();
    final names = <String>[];
    await for (final entity in dir.list(followLinks: false)) {
      if (entity is! File) continue;
      final name = p.basename(entity.path);
      if (!isTemporaryName(name)) continue;
      try {
        final modified = (await entity.stat()).modified;
        if (now.difference(modified) >= age) names.add(name);
      } on FileSystemException {
        // Renamed away while we looked: a write that finished.
      }
    }
    names.sort();
    return names;
  }
}

/// An in-memory workspace for tests.
class MemoryWorkspace implements VaultWorkspace {
  /// Pass a shared [files] map to give two instances one view of the same
  /// data, e.g. an unlistened mirror and a journal-listened app workspace.
  final Map<String, String> files;
  final WorkspaceChangeListener? changeListener;

  /// Shared with the sync engine of a remote vault so a local write can
  /// never land while the engine is comparing or resolving that file.
  final Lock? lock;

  /// Stands for a folder the person picked; see [VaultWorkspace.mayVanish].
  @override
  final bool mayVanish;

  MemoryWorkspace({
    Map<String, String>? files,
    this.changeListener,
    this.lock,
    this.mayVanish = false,
  }) : files = files ?? {};

  final _hints = StreamController<void>.broadcast();

  /// Hints watchers that [files] changed, as a folder watcher would after
  /// another program wrote. A test calls it after editing [files] directly.
  void notifyChanged() => _hints.add(null);

  Future<T> _guarded<T>(Future<T> Function() action) =>
      lock?.synchronized(action) ?? action();

  @override
  String get displayPath => 'in-memory';

  /// A memory workspace leaves no interrupted writes.
  @override
  String? targetOfInterruptedWrite(String name) => null;

  @override
  Future<List<String>> listFiles() async => files.keys.toList()..sort();

  @override
  Future<bool> folderExists() async => true;

  @override
  Future<bool> exists(String name) async {
    assertSafeName(name);
    return files.containsKey(name);
  }

  @override
  Future<String> readString(String name) async {
    assertSafeName(name);
    final content = files[name];
    if (content == null) {
      throw FileSystemException('File not found', name);
    }
    return content;
  }

  @override
  Future<void> writeString(String name, String content) {
    assertSafeName(name);
    return _guarded(() async {
      await changeListener?.onChanged(name);
      files[name] = content;
      notifyChanged();
    });
  }

  @override
  Future<bool> writeStringIf(
    String name,
    String content, {
    required String? expected,
  }) {
    assertSafeName(name);
    return _guarded(() async {
      if (files[name] != expected) return false;
      await changeListener?.onChanged(name);
      files[name] = content;
      notifyChanged();
      return true;
    });
  }

  @override
  Future<void> delete(String name) {
    assertSafeName(name);
    return _guarded(() async {
      if (!files.containsKey(name)) return;
      await changeListener?.onChanged(name);
      files.remove(name);
      notifyChanged();
    });
  }

  @override
  Stream<void> watch() => _hints.stream;

  @override
  Future<List<String>> listInterruptedWrites({
    Duration age = const Duration(minutes: 1),
  }) async => const [];
}
