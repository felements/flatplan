import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/storage/period_lineage.dart';
import 'package:flatplan/src/storage/period_repository.dart';
import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flatplan/src/sync/conflict_policy.dart';

/// The moment side files are stamped with in these tests.
final conflictNow = DateTime(2026, 12, 24, 14, 32);

/// Side files of `2026-12-december.yaml` made at [conflictNow].
const sideName = '2026-12-december.conflict-2026-12-24-1432.yaml';

final testPolicy = ConflictPolicy(
  timestampOf: periodLastModified,
  now: () => conflictNow,
);

Period december({
  String id = 'p1',
  String name = 'December',
  DateTime? lastModified,
  List<Category> categories = const [],
}) => Period(
  id: id,
  name: name,
  startDate: DateTime(2026, 12),
  baseCurrency: 'EUR',
  lastModified: lastModified ?? DateTime(2026, 12, 24, 9),
  categories: categories,
);

Category food({List<FactExpense> facts = const []}) =>
    Category(id: 'food', name: 'Food', limit: 400, factExpenses: facts);

FactExpense fact(String id, double amount) =>
    FactExpense(id: id, amount: amount, timestamp: DateTime(2026, 12, 20));

/// [period] edited by [change] at [at], as a notifier records it.
Period edit(Period period, Period Function(Period) change, {DateTime? at}) =>
    markEdited(
      period,
      change(period).copyWith(lastModified: at ?? DateTime(2026, 12, 24, 12)),
    );

/// [period] with one more food expense [id].
Period withExpense(Period period, String id, {DateTime? at}) => edit(
  period,
  (p) => p.copyWith(
    categories: [
      for (final c in p.categories)
        c.id == 'food'
            ? c.copyWith(factExpenses: [...c.factExpenses, fact(id, 10)])
            : c,
    ],
  ),
  at: at,
);

/// The food expense ids in [period].
List<String> expenseIds(Period period) => [
  for (final c in period.categories)
    if (c.id == 'food') ...c.factExpenses.map((f) => f.id),
];

PeriodRepository repositoryOver(
  VaultWorkspace workspace, {
  bool folderMayVanish = false,
}) => PeriodRepository(
  workspace: workspace,
  policy: testPolicy,
  folderMayVanish: folderMayVanish,
  rereadDelay: const Duration(milliseconds: 1),
  retryDelay: (_) => const Duration(hours: 1),
);

/// Every period file in [workspace] parsed, by name.
Future<Map<String, Period>> periodsOnDisk(VaultWorkspace workspace) async {
  final reader = PeriodRepository(workspace: workspace);
  final result = await reader.loadAll();
  final byName = <String, Period>{};
  for (final period in result.periods) {
    byName[reader.filenameForPeriod(period.id)!] = period;
  }
  for (final copy in result.copies) {
    final other = PeriodRepository(
      workspace: MemoryWorkspace(
        files: {copy.fileName: await workspace.readString(copy.fileName)},
      ),
    );
    byName[copy.fileName] = (await other.loadAllPeriods()).single;
  }
  return byName;
}
