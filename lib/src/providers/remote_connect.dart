/// The step a remote vault provider's connect wizard is on.
enum ConnectStep { server, token, project, target }

enum FolderCheckKind { checking, periodFiles, empty, missing, newRepository, error }

/// What the chosen folder holds on the remote, as the form shows it.
class FolderCheck {
  final FolderCheckKind kind;
  final int count;
  final String? message;

  /// First and last period file names (without `.yaml`), sorted; set for
  /// [FolderCheckKind.periodFiles] so a wrong path is caught before it is
  /// saved, when it is still cheap to fix.
  final String? first;
  final String? last;

  const FolderCheck.checking()
    : kind = FolderCheckKind.checking,
      count = 0,
      message = null,
      first = null,
      last = null;
  const FolderCheck.periodFiles(this.count, {required this.first, required this.last})
    : kind = FolderCheckKind.periodFiles,
      message = null;
  const FolderCheck.empty()
    : kind = FolderCheckKind.empty,
      count = 0,
      message = null,
      first = null,
      last = null;
  const FolderCheck.missing()
    : kind = FolderCheckKind.missing,
      count = 0,
      message = null,
      first = null,
      last = null;
  const FolderCheck.newRepository()
    : kind = FolderCheckKind.newRepository,
      count = 0,
      message = null,
      first = null,
      last = null;
  const FolderCheck.error(this.message)
    : kind = FolderCheckKind.error,
      count = 0,
      first = null,
      last = null;

  /// The check for a listing of file names: the period files among them
  /// (`.yaml`, not a `.conflict-` copy), counted with their first and last
  /// name, or [FolderCheck.empty] when there are none.
  factory FolderCheck.fromFileNames(Iterable<String> names) {
    final periods = names
        .where((n) => n.endsWith('.yaml') && !n.contains('.conflict-'))
        .map((n) => n.substring(0, n.length - '.yaml'.length))
        .toList()
      ..sort();
    if (periods.isEmpty) return const FolderCheck.empty();
    return FolderCheck.periodFiles(periods.length, first: periods.first, last: periods.last);
  }

  String describe() => switch (kind) {
    FolderCheckKind.checking => 'Checking folder…',
    FolderCheckKind.periodFiles =>
      '$count period ${count == 1 ? 'file' : 'files'} found',
    FolderCheckKind.empty =>
      'No period files here yet, they will be created on first sync',
    FolderCheckKind.missing => 'Folder not found, it will be created on first sync',
    FolderCheckKind.newRepository =>
      'New repository, the branch will be created on first sync',
    FolderCheckKind.error => message ?? 'Could not read the folder',
  };

  /// "first … last" for found period files, the one name when there is a
  /// single file, null otherwise.
  String? get detail {
    final a = first;
    final b = last;
    if (a == null || b == null) return null;
    return a == b ? a : '$a … $b';
  }
}
