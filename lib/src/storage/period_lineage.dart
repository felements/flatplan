import '../models/period.dart';

/// One version of a period file: the vault it is in ([location], the
/// workspace's display path), the file's name and its content hash.
class PeriodRevision {
  final String location;
  final String fileName;
  final String hash;

  const PeriodRevision({
    required this.location,
    required this.fileName,
    required this.hash,
  });

  @override
  bool operator ==(Object other) =>
      other is PeriodRevision &&
      other.location == location &&
      other.fileName == fileName &&
      other.hash == hash;

  @override
  int get hashCode => Object.hash(location, fileName, hash);

  /// A debug form, never shown to a person.
  @override
  String toString() => 'PeriodRevision($location/$fileName, $hash)';
}

/// Where a period value came from: the file version it was read from or
/// written as, and the period it was edited from.
///
/// The lineage tells the repository whether a save may replace what a file
/// holds: it may when the file still holds a version the saved period was
/// made from. Each period object has its own node, keyed by identity, so two
/// equal periods keep separate histories.
class _Node {
  _Node? parent;
  PeriodRevision? revision;
}

final _nodes = Expando<_Node>('period lineage');

_Node _nodeOf(Period period) => _nodes[period] ??= _Node();

/// [period] was just parsed from [revision].
void markRead(Period period, PeriodRevision revision) {
  _nodeOf(period)
    ..revision = revision
    ..parent = null;
}

/// [edited] was made from [original]. Returns [edited], so a notifier can
/// write `state = AsyncData(markEdited(current, current.copyWith(...)))`.
Period markEdited(Period original, Period edited) {
  if (identical(original, edited) || descendsFrom(original, edited)) {
    return edited;
  }
  _nodeOf(edited).parent = _nodeOf(original);
  return edited;
}

/// [period] was just written as [revision]. Its link to older versions is
/// cut: a later save of a descendant meets this revision first, and a file
/// that went back to an older version of ours was reverted by someone, which
/// the repository then treats as a conflict and keeps both.
void markWritten(Period period, PeriodRevision revision) {
  _nodeOf(period)
    ..revision = revision
    ..parent = null;
}

/// The file versions [period] was made from, nearest first. With [location],
/// only those of that vault.
Iterable<PeriodRevision> revisionsOf(Period period, {String? location}) sync* {
  for (_Node? node = _nodes[period]; node != null; node = node.parent) {
    final revision = node.revision;
    if (revision == null) continue;
    if (location != null && revision.location != location) continue;
    yield revision;
  }
}

/// Whether [later] is [earlier] or was edited, step by step, from it.
bool descendsFrom(Period later, Period earlier) {
  if (identical(later, earlier)) return true;
  final target = _nodes[earlier];
  if (target == null) return false;
  for (_Node? node = _nodes[later]; node != null; node = node.parent) {
    if (identical(node, target)) return true;
  }
  return false;
}
