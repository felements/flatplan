/// Why the selected vault cannot be opened, as a typed value.
///
/// The resolver reports one of these, `VaultUnavailable` carries it and the
/// views name it in the language of the app (`vaultAccessProblemText`). A
/// path or a platform message travels untranslated, as a field; the view puts
/// it into the translated sentence.
sealed class VaultAccessProblem {
  const VaultAccessProblem();

  /// The values that make two problems equal.
  List<Object?> get _fields;

  @override
  bool operator ==(Object other) {
    if (other is! VaultAccessProblem || other.runtimeType != runtimeType) {
      return false;
    }
    final mine = _fields;
    final theirs = other._fields;
    for (var i = 0; i < mine.length; i++) {
      if (mine[i] != theirs[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(runtimeType, Object.hashAll(_fields));

  /// A debug form, never shown to a person.
  @override
  String toString() => '$runtimeType(${_fields.join(', ')})';
}

/// The vault's kind is not one this build can open (a provider the app does
/// not ship, or a vault made by a newer version).
final class VaultKindUnsupported extends VaultAccessProblem {
  /// The vault kind id, such as `gitlab`.
  final String kind;

  const VaultKindUnsupported(this.kind);

  @override
  List<Object?> get _fields => [kind];
}

/// A remote vault's secret (its token) is gone from secure storage.
final class VaultSecretMissing extends VaultAccessProblem {
  const VaultSecretMissing();

  @override
  List<Object?> get _fields => const [];
}

/// A user-picked folder no longer exists.
final class VaultFolderMissing extends VaultAccessProblem {
  final String path;

  const VaultFolderMissing(this.path);

  @override
  List<Object?> get _fields => [path];
}

/// The system refused access to a user-picked folder: a macOS bookmark that
/// no longer resolves, or permission that was not granted.
final class VaultFolderDenied extends VaultAccessProblem {
  final String path;

  /// The platform's own message, when it gave one (a bookmark that fails to
  /// resolve); null when access was refused without a reason.
  final String? detail;

  const VaultFolderDenied(this.path, {this.detail});

  @override
  List<Object?> get _fields => [path, detail];
}

/// The vault could not be opened for a reason that has no text of its own
/// (a provider that could not build its store).
final class VaultOpenFailed extends VaultAccessProblem {
  /// What the failure reported, untranslated.
  final String? detail;

  const VaultOpenFailed({this.detail});

  @override
  List<Object?> get _fields => [detail];
}
