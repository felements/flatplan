import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/providers/period_notifier_provider.dart';
import 'package:flatplan/src/providers/repository_provider.dart';
import 'package:flatplan/src/storage/period_repository.dart';
import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

Period _period({bool rentPaid = false, List<FactExpense> facts = const []}) =>
    Period(
      id: 'p1',
      name: 'September 2026',
      startDate: DateTime(2026, 9, 1),
      baseCurrency: 'EUR',
      lastModified: DateTime(2026, 9, 1),
      categories: [
        Category(
          id: 'bills',
          name: 'Bills',
          type: CategoryType.mandatoryExpense,
          limit: 1000,
          plannedExpenses: [
            PlannedExpense(
              id: 'rent',
              description: 'Rent',
              amount: 600,
              dueDate: const DueDate.dayOfMonth(day: 5),
              isCompleted: rentPaid,
            ),
          ],
          factExpenses: facts,
        ),
      ],
    );

void main() {
  late ProviderContainer container;

  Future<PeriodNotifier> notifierFor(Period period) async {
    final repo = PeriodRepository(workspace: MemoryWorkspace());
    await repo.savePeriod(period);
    container = ProviderContainer(
      overrides: [periodRepositoryProvider.overrideWith((ref) => repo)],
    );
    container.listen(periodProvider('p1'), (_, _) {});
    await container.read(periodProvider('p1').future);
    return container.read(periodProvider('p1').notifier);
  }

  Category bills() =>
      container.read(periodProvider('p1')).value!.categories.single;

  tearDown(() => container.dispose());

  test('marks the payment paid with the amount actually paid', () async {
    final notifier = await notifierFor(_period());

    notifier.completePlannedExpense('bills', 'rent', amount: 615.40);

    final category = bills();
    expect(category.plannedExpenses.single.isCompleted, isTrue);
    final fact = category.factExpenses.single;
    expect(fact.amount, 615.40);
    expect(fact.description, 'Rent');
    expect(fact.linkedPlannedExpenseId, 'rent');
  });

  test('leaves the planned amount as it was', () async {
    final notifier = await notifierFor(_period());

    notifier.completePlannedExpense('bills', 'rent', amount: 615.40);

    expect(bills().plannedExpenses.single.amount, 600);
  });

  test('a payment already marked paid gets no second record', () async {
    final notifier = await notifierFor(
      _period(
        rentPaid: true,
        facts: [
          FactExpense(
            id: 'f1',
            amount: 610,
            description: 'Rent',
            timestamp: DateTime(2026, 9, 5),
            linkedPlannedExpenseId: 'rent',
          ),
        ],
      ),
    );

    notifier.completePlannedExpense('bills', 'rent', amount: 999);

    expect(bills().factExpenses.single.amount, 610);
  });

  test('unmarking removes the record of what was paid', () async {
    final notifier = await notifierFor(
      _period(
        rentPaid: true,
        facts: [
          FactExpense(
            id: 'f1',
            amount: 610,
            description: 'Rent',
            timestamp: DateTime(2026, 9, 5),
            linkedPlannedExpenseId: 'rent',
          ),
          FactExpense(
            id: 'f2',
            amount: 20,
            description: 'Stamps',
            timestamp: DateTime(2026, 9, 6),
          ),
        ],
      ),
    );

    notifier.reopenPlannedExpense('bills', 'rent');

    final category = bills();
    expect(category.plannedExpenses.single.isCompleted, isFalse);
    expect(category.factExpenses.map((f) => f.id), ['f2']);
  });
}
