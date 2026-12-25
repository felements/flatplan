import '../sync/sync_problem.dart';
import 'connect_problem.dart';

/// The step a remote vault provider's connect wizard is on.
enum ConnectStep { server, token, project, target }

enum FolderCheckKind { checking, periodFiles, empty, missing, newRepository, error }

/// The period files among [names] (`.yaml`, not a `.conflict-` copy), sorted,
/// each without its `.yaml`.
List<String> periodNamesIn(Iterable<String> names) => names
    .where((n) => n.endsWith('.yaml') && !n.contains('.conflict-'))
    .map((n) => n.substring(0, n.length - '.yaml'.length))
    .toList()
  ..sort();

/// "first … last" for found period files, the one name when both are the
/// same, null without any.
String? periodRange(String? first, String? last) {
  if (first == null || last == null) return null;
  return first == last ? first : '$first … $last';
}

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
    final periods = periodNamesIn(names);
    if (periods.isEmpty) return const FolderCheck.empty();
    return FolderCheck.periodFiles(periods.length, first: periods.first, last: periods.last);
  }

  /// "first … last" for found period files, the one name when there is a
  /// single file, null otherwise.
  String? get detail => periodRange(first, last);
}

/// What a failure [error] is to the user of [provider]'s connect wizard.
///
/// A server answers a bad token with 401 on every endpoint (the version
/// check included), so the token wording covers every step. A typed problem is
/// named as the sync status names it; anything else (an exception from a
/// plugin or the platform) is an unexpected error carrying its own text.
///
/// A [CertificateRejected] is not a failure to show: each controller catches
/// it in front of this and offers the certificate for trust.
ConnectProblem connectProblemOf(Object error, RemoteProvider provider) => switch (error) {
  RemoteAuthRejected() => ConnectTokenRejected(provider),
  final SyncProblem problem => ConnectRemoteFailed(problem),
  _ => ConnectUnexpected('$error'),
};
