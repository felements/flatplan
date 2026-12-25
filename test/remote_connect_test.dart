import 'package:flatplan/src/providers/remote_connect.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fromFileNames counts period files and skips conflict copies and other files', () {
    final check = FolderCheck.fromFileNames([
      '2026-10-october.yaml',
      'README.md',
      '2026-09-september.yaml',
      '2026-09-september.conflict-2026-10-01-1200.yaml',
    ]);
    expect(check.kind, FolderCheckKind.periodFiles);
    expect(check.count, 2);
    expect(check.first, '2026-09-september');
    expect(check.last, '2026-10-october');
  });

  test('fromFileNames without period files is empty', () {
    expect(FolderCheck.fromFileNames(['README.md']).kind, FolderCheckKind.empty);
  });

  test('period names are the .yaml files that are no conflict copy, sorted', () {
    expect(
      periodNamesIn(['2026-10-b.yaml', 'current_stats.md', '2026-09-a.yaml', '2026-09-a.conflict-2026-10-01.yaml']),
      ['2026-09-a', '2026-10-b'],
    );
  });

  test('a range of periods names both ends, one period once, none nothing', () {
    expect(periodRange('2026-09-a', '2026-10-b'), '2026-09-a … 2026-10-b');
    expect(periodRange('2026-09-a', '2026-09-a'), '2026-09-a');
    expect(periodRange(null, null), isNull);
  });
}
