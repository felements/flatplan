import 'package:flatplan/src/sync/conflict_policy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('periodLastModified reads last_modified from period yaml', () {
    final ts = periodLastModified(
      '2026-09-september.yaml',
      'id: p1\nlast_modified: 2026-09-10T08:30:00.000\nname: September\n',
    );

    expect(ts, DateTime(2026, 9, 10, 8, 30));
  });

  test('periodLastModified is null for non-yaml, broken yaml, or no field', () {
    expect(periodLastModified('current_stats.md', 'last_modified: x'), isNull);
    expect(periodLastModified('a.yaml', 'foo: [1, 2'), isNull);
    expect(periodLastModified('a.yaml', 'id: p1\n'), isNull);
    expect(periodLastModified('a.yaml', '- a\n- b\n'), isNull);
  });

  test('periodConflictPolicy treats the stats file as derived', () {
    expect(periodConflictPolicy.derivedFiles, {'current_stats.md'});
  });

  test('conflictFileName keeps stem and extension around a timestamp', () {
    expect(
      conflictFileName('2026-09-september.yaml', DateTime(2026, 9, 16, 14, 32)),
      '2026-09-september.conflict-2026-09-16-1432.yaml',
    );
    expect(
      conflictFileName('notes', DateTime(2026, 1, 2, 3, 4)),
      'notes.conflict-2026-01-02-0304',
    );
  });

  group('theirsWin', () {
    final policy = ConflictPolicy(timestampOf: periodLastModified);
    String at(String stamp) => 'id: p1\nlast_modified: $stamp\n';

    test('only for a newer version on their side', () {
      expect(
        policy.theirsWin(
          'a.yaml',
          at('2026-09-10T08:00:00'),
          at('2026-09-11T08:00:00'),
        ),
        isTrue,
      );
      expect(
        policy.theirsWin(
          'a.yaml',
          at('2026-09-11T08:00:00'),
          at('2026-09-10T08:00:00'),
        ),
        isFalse,
      );
      expect(
        policy.theirsWin(
          'a.yaml',
          at('2026-09-10T08:00:00'),
          at('2026-09-10T08:00:00'),
        ),
        isFalse,
      );
    });

    test('never when either timestamp is missing', () {
      expect(
        policy.theirsWin('a.yaml', 'id: p1\n', at('2026-09-11T08:00:00')),
        isFalse,
      );
      expect(
        policy.theirsWin('a.yaml', at('2026-09-11T08:00:00'), 'foo: [1'),
        isFalse,
      );
    });
  });

  group('freeConflictFileName', () {
    final at = DateTime(2026, 9, 16, 14, 32);

    test('is the plain side name when it is free', () async {
      expect(
        await freeConflictFileName('p.yaml', at, (_) async => false),
        'p.conflict-2026-09-16-1432.yaml',
      );
    });

    test('numbers the side name past every taken one', () async {
      final taken = {
        'p.conflict-2026-09-16-1432.yaml',
        'p.conflict-2026-09-16-1432-2.yaml',
      };
      expect(
        await freeConflictFileName(
          'p.yaml',
          at,
          (n) async => taken.contains(n),
        ),
        'p.conflict-2026-09-16-1432-3.yaml',
      );
    });
  });
}
