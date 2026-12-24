import 'package:flatplan/src/storage/period_repository.dart';
import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flutter_test/flutter_test.dart';

import 'period_fixtures.dart';

const _main = '2026-12-december.yaml';

void main() {
  late MemoryWorkspace ws;
  late PeriodRepository repo;

  setUp(() async {
    ws = MemoryWorkspace();
    await repositoryOver(ws).savePeriod(december(categories: [food()]));
    repo = repositoryOver(ws);
    await repo.loadAll();
  });

  Future<void> outsideEdit(String expense) async {
    final other = repositoryOver(MemoryWorkspace(files: ws.files));
    await other.savePeriod(
      withExpense((await other.loadAllPeriods()).single, expense),
    );
  }

  test('nothing changed after the first load', () async {
    expect(await repo.changedFiles(), isEmpty);
  });

  test('the repository\'s own saves are not changes', () async {
    final loaded = (await repo.loadAllPeriods()).single;
    await repo.savePeriod(withExpense(loaded, 'a'));
    await repo.savePeriod(december(id: 'p2', name: 'Winter'));

    expect(await repo.changedFiles(), isEmpty);
  });

  test('an outside write, a new file and a removed file are changes', () async {
    await outsideEdit('b');
    ws.files['2027-01-january.yaml'] = ws.files[_main]!.replaceFirst(
      'id: p1',
      'id: p3',
    );

    expect(await repo.changedFiles(), {_main, '2027-01-january.yaml'});
    expect(await repo.changedFiles(), isEmpty);

    ws.files.remove('2027-01-january.yaml');
    expect(await repo.changedFiles(), {'2027-01-january.yaml'});
  });

  test('a reload that read the change first does not hide it', () async {
    await outsideEdit('b');
    await repo.loadAll();

    expect(await repo.changedFiles(), {_main});
  });

  test('other files are not period files', () async {
    ws.files['current_stats.md'] = '# stats';

    expect(await repo.changedFiles(), isEmpty);
  });

  test('a file that becomes readable is a change', () async {
    final unreadable = _ToggleWorkspace(ws.files);
    final watched = repositoryOver(unreadable);
    await watched.loadAll();
    unreadable.blocked = true;
    expect(await watched.changedFiles(), {_main});

    unreadable.blocked = false;
    expect(await watched.changedFiles(), {_main});
  });

  test('a check saves what waits first', () async {
    final loaded = (await repo.loadAllPeriods()).single;
    final mine = withExpense(loaded, 'a');
    // Waiting, then an outside change lands: the check saves the edit
    // against it. The conflict, not the check, tells the screens: both
    // files it wrote are its own.
    final events = <PeriodRepositoryEvent>[];
    repo.events.listen(events.add);
    final waiting = repo.saveLater(mine, delay: const Duration(hours: 1));
    await outsideEdit('b');

    expect(await repo.changedFiles(), isEmpty);
    await waiting;
    expect(repo.hasWaitingEdit('p1'), isFalse);
    expect(
      events.whereType<PeriodSaveConflict>().single.sideFileName,
      sideName,
    );
  });
}

class _ToggleWorkspace extends MemoryWorkspace {
  _ToggleWorkspace(Map<String, String> files) : super(files: files);

  bool blocked = false;

  @override
  Future<String> readString(String name) =>
      blocked ? Future.error(StateError('busy')) : super.readString(name);
}
