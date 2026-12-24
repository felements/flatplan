/// Why a period could not be saved yet, as a typed value the views name in
/// the app language (`periodSaveProblemText`). The edit is kept and saved
/// again later; a path or the system's message travels as a field.
sealed class PeriodSaveProblem {
  const PeriodSaveProblem();
}

/// The user-picked vault folder is not there (an unplugged disk).
final class PeriodSaveFolderMissing extends PeriodSaveProblem {
  final String path;

  const PeriodSaveFolderMissing(this.path);

  @override
  bool operator ==(Object other) =>
      other is PeriodSaveFolderMissing && other.path == path;

  @override
  int get hashCode => Object.hash(PeriodSaveFolderMissing, path);

  /// A debug form, never shown to a person.
  @override
  String toString() => '$runtimeType($path)';
}

/// Every period file of the user-picked vault folder vanished at once, as when
/// a network share is unmounted and leaves its empty mount point. Nothing is
/// written there: it would be hidden once the share is back.
final class PeriodSaveVaultEmptied extends PeriodSaveProblem {
  final String path;

  const PeriodSaveVaultEmptied(this.path);

  @override
  bool operator ==(Object other) =>
      other is PeriodSaveVaultEmptied && other.path == path;

  @override
  int get hashCode => Object.hash(PeriodSaveVaultEmptied, path);

  /// A debug form, never shown to a person.
  @override
  String toString() => '$runtimeType($path)';
}

/// The write failed; [detail] is the system's message, untranslated.
final class PeriodSaveFailedWith extends PeriodSaveProblem {
  final String detail;

  const PeriodSaveFailedWith(this.detail);

  @override
  bool operator ==(Object other) =>
      other is PeriodSaveFailedWith && other.detail == detail;

  @override
  int get hashCode => Object.hash(PeriodSaveFailedWith, detail);

  /// A debug form, never shown to a person.
  @override
  String toString() => '$runtimeType($detail)';
}

/// The vault cannot be opened now, so edits kept from an earlier session
/// wait for it.
final class PeriodSaveVaultUnavailable extends PeriodSaveProblem {
  const PeriodSaveVaultUnavailable();

  @override
  bool operator ==(Object other) => other is PeriodSaveVaultUnavailable;

  @override
  int get hashCode => (PeriodSaveVaultUnavailable).hashCode;

  /// A debug form, never shown to a person.
  @override
  String toString() => '$runtimeType()';
}
