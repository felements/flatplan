import 'connect_problem.dart';

/// The step a remote vault provider's connect wizard is on.
enum ConnectStep { server, token, project, target }

enum FolderCheckKind { checking, periodFiles, empty, missing, newRepository, error }

/// What the chosen folder holds on the remote, as the form shows it.
class FolderCheck {
  final FolderCheckKind kind;
  final int count;

  /// Why the folder could not be read, for [FolderCheckKind.error]; null when
  /// there is nothing to say beyond that. Named by `folderCheckText`.
  final ConnectProblem? problem;

  /// First and last period file names (without `.yaml`), sorted; set for
  /// [FolderCheckKind.periodFiles] so a wrong path is caught before it is
  /// saved, when it is still cheap to fix.
  final String? first;
  final String? last;

  const FolderCheck.checking()
    : kind = FolderCheckKind.checking,
      count = 0,
      problem = null,
      first = null,
      last = null;
  const FolderCheck.periodFiles(this.count, {required this.first, required this.last})
    : kind = FolderCheckKind.periodFiles,
      problem = null;
  const FolderCheck.empty()
    : kind = FolderCheckKind.empty,
      count = 0,
      problem = null,
      first = null,
      last = null;
  const FolderCheck.missing()
    : kind = FolderCheckKind.missing,
      count = 0,
      problem = null,
      first = null,
      last = null;
  const FolderCheck.newRepository()
    : kind = FolderCheckKind.newRepository,
      count = 0,
      problem = null,
      first = null,
      last = null;
  const FolderCheck.error([this.problem])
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

  /// "first … last" for found period files, the one name when there is a
  /// single file, null otherwise.
  String? get detail {
    final a = first;
    final b = last;
    if (a == null || b == null) return null;
    return a == b ? a : '$a … $b';
  }
}
