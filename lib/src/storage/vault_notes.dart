import 'dart:async';
import 'dart:convert';
import 'dart:developer' show log;
import 'dart:math' show Random;

import '../models/models.dart';
import 'vault_workspace.dart';

/// A period edit that may not have reached the vault, kept so it outlives
/// the repository that holds it: a restart, a vault switch, a rebuild.
///
/// [fileName] and [hash] name the file version the edit was made from, so
/// the next repository saves it cleanly when the file still holds that
/// version, and with a side file when it does not. Both are null for a
/// period that had no file yet. No path is kept: the repository adopting the
/// edit supplies its own vault's location.
class UnsavedEdit {
  final Period period;
  final String? fileName;
  final String? hash;

  const UnsavedEdit({required this.period, this.fileName, this.hash});
}

/// What the app remembers about one vault between sessions, in the vault's
/// private area (`<app support>/vaults/<vault id>/`): the edits that may not
/// have reached the vault, one file each, and whether the vault's folder has
/// held period files.
///
/// One instance serves every repository of the vault. Its operations run one
/// at a time, each a single atomic file write, so two repositories (one being
/// disposed, one new) never undo each other's notes.
class VaultNotes {
  /// The vault's private area; never the vault folder itself.
  final VaultWorkspace area;

  VaultNotes(this.area);

  static final _byArea = <String, VaultNotes>{};

  /// The one instance for the private area at [path], shared by every
  /// repository of that vault in this run of the app.
  factory VaultNotes.forArea(String path) =>
      _byArea.putIfAbsent(path, () => VaultNotes(DirectoryWorkspace(path)));

  static const _editPrefix = 'unsaved-';
  static const _editSuffix = '.json';
  static const _folderFile = 'folder.json';
  static final _random = Random();

  Future<void> _chain = Future.value();
  Object? _owner;
  void Function()? _onLateEdit;

  Future<T> _run<T>(Future<T> Function() action) {
    final result = _chain.then((_) => action());
    _chain = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  /// A new key for [keepEdit]: letters and digits only.
  static String newKey() =>
      DateTime.now().microsecondsSinceEpoch.toRadixString(36) +
      _random.nextInt(1 << 32).toRadixString(36);

  /// Makes [owner] the live repository: an edit kept by anyone else is
  /// reported to it through [onLateEdit].
  void attach(Object owner, void Function() onLateEdit) {
    _owner = owner;
    _onLateEdit = onLateEdit;
  }

  void detach(Object owner) {
    if (!identical(_owner, owner)) return;
    _owner = null;
    _onLateEdit = null;
  }

  /// The kept edits, by key.
  Future<Map<String, UnsavedEdit>> unsavedEdits() => _run(() async {
    final edits = <String, UnsavedEdit>{};
    for (final name in await area.listFiles()) {
      if (!name.startsWith(_editPrefix) || !name.endsWith(_editSuffix)) {
        continue;
      }
      final key = name.substring(
        _editPrefix.length,
        name.length - _editSuffix.length,
      );
      try {
        final raw =
            jsonDecode(await area.readString(name)) as Map<String, dynamic>;
        edits[key] = UnsavedEdit(
          period: Period.fromJson(raw['period'] as Map<String, dynamic>),
          fileName: raw['file_name'] as String?,
          hash: raw['hash'] as String?,
        );
      } catch (e) {
        // Left in place for a person to look at; never adopted or removed.
        log('Unreadable kept edit $name: $e', name: 'flatplan.storage');
      }
    }
    return edits;
  });

  /// Keeps [edit] under [key], replacing what that key held. [by] is the
  /// repository keeping it; when it is not the live one, the live one is
  /// told, so it adopts the edit.
  Future<void> keepEdit(String key, UnsavedEdit edit, {Object? by}) async {
    await _run(
      () => area.writeString(
        '$_editPrefix$key$_editSuffix',
        const JsonEncoder.withIndent('  ').convert({
          'file_name': edit.fileName,
          'hash': edit.hash,
          'period': edit.period.toJson(),
        }),
      ),
    );
    if (_owner != null && !identical(by, _owner)) _onLateEdit?.call();
  }

  /// Forgets the edit kept under [key]; a no-op when there is none.
  Future<void> forgetEdit(String key) =>
      _run(() => area.delete('$_editPrefix$key$_editSuffix'));

  /// Whether the vault's folder has held period files, as last noted.
  Future<bool> hadPeriodFiles() => _run(() async {
    if (!await area.exists(_folderFile)) return false;
    try {
      final raw =
          jsonDecode(await area.readString(_folderFile))
              as Map<String, dynamic>;
      return raw['had_period_files'] == true;
    } catch (_) {
      return false;
    }
  });

  Future<void> setHadPeriodFiles(bool value) => _run(
    () =>
        area.writeString(_folderFile, jsonEncode({'had_period_files': value})),
  );
}
