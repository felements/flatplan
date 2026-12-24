import 'package:flatplan/src/models/period.dart';
import 'package:flatplan/src/storage/period_lineage.dart';
import 'package:flutter_test/flutter_test.dart';

Period _period([String name = 'December 2026']) => Period(
  id: 'p1',
  name: name,
  startDate: DateTime(2026, 12, 1),
  baseCurrency: 'EUR',
  lastModified: DateTime(2026, 12, 24, 14, 5),
);

const _here = '/vault';
PeriodRevision _rev(String hash, {String location = _here}) =>
    PeriodRevision(location: location, fileName: 'a.yaml', hash: hash);

void main() {
  test('a period read from a file carries that revision', () {
    final read = _period();
    markRead(read, _rev('r1'));

    expect(revisionsOf(read), [_rev('r1')]);
  });

  test('an edit of an edit still reaches the revision it was read from', () {
    final read = _period();
    markRead(read, _rev('r1'));
    final once = markEdited(read, read.copyWith(name: 'one'));
    final twice = markEdited(once, once.copyWith(name: 'two'));

    expect(revisionsOf(twice), [_rev('r1')]);
    expect(descendsFrom(twice, read), isTrue);
    expect(descendsFrom(twice, once), isTrue);
  });

  test('a written period starts a fresh history', () {
    final read = _period();
    markRead(read, _rev('r1'));
    final edited = markEdited(read, read.copyWith(name: 'one'));
    markWritten(edited, _rev('w1'));
    final next = markEdited(edited, edited.copyWith(name: 'two'));

    expect(revisionsOf(next), [_rev('w1')]);
    expect(revisionsOf(edited), [_rev('w1')]);
    expect(descendsFrom(next, read), isFalse);
  });

  test('two edits of one original both reach it', () {
    final read = _period();
    markRead(read, _rev('r1'));
    final a = markEdited(read, read.copyWith(name: 'a'));
    final b = markEdited(read, read.copyWith(name: 'b'));
    markWritten(a, _rev('wa'));

    expect(revisionsOf(b), [_rev('r1')]);
    expect(descendsFrom(b, a), isFalse);
    expect(descendsFrom(a, b), isFalse);
  });

  test('equal periods keep their own histories', () {
    final first = _period();
    final second = _period();
    markRead(first, _rev('r1'));

    expect(first, second);
    expect(revisionsOf(second), isEmpty);
    expect(descendsFrom(second, first), isFalse);
  });

  test('a period with no history has no revisions', () {
    expect(revisionsOf(_period()), isEmpty);
  });

  test('marking a period as an edit of itself changes nothing', () {
    final read = _period();
    markRead(read, _rev('r1'));

    expect(markEdited(read, read), same(read));
    expect(revisionsOf(read), [_rev('r1')]);
    expect(descendsFrom(read, read), isTrue);
  });

  test('revisions of another vault are not offered for this one', () {
    final read = _period();
    markRead(read, _rev('r1', location: '/elsewhere'));
    final edited = markEdited(read, read.copyWith(name: 'x'));

    expect(revisionsOf(edited, location: _here), isEmpty);
    expect(revisionsOf(edited, location: '/elsewhere'), [
      _rev('r1', location: '/elsewhere'),
    ]);
  });

  test('nearest revision first along a chain read twice', () {
    final read = _period();
    markRead(read, _rev('r1'));
    final edited = markEdited(read, read.copyWith(name: 'x'));
    // A later load hands back a period read from a newer file version, and
    // an edit is made from it; the older chain stays reachable only through
    // its own values.
    final reread = _period('x');
    markRead(reread, _rev('r2'));
    final again = markEdited(reread, reread.copyWith(name: 'y'));

    expect(revisionsOf(edited), [_rev('r1')]);
    expect(revisionsOf(again), [_rev('r2')]);
  });
}
