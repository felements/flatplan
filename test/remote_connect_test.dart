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
}
