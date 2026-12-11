import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

import '../models/models.dart';
import 'all_periods_provider.dart';
import 'current_period_provider.dart';
import 'repository_provider.dart';

part 'period_notifier_provider.g.dart';

/// A family provider that loads and mutates any period by its [periodId].
///
/// Use this instead of [currentPeriodProvider] when operating on a
/// period that may not be the latest one (e.g. historical periods).
@riverpod
class PeriodNotifier extends _$PeriodNotifier {
  Timer? _debounceTimer;

  @override
  FutureOr<Period?> build(String periodId) async {
    final repo = await ref.watch(periodRepositoryProvider.future);
    final periods = await repo.loadAllPeriods();
    return periods.where((p) => p.id == periodId).firstOrNull;
  }

  /// Mutates the state and triggers a debounced save.
  void updatePeriod(Period newPeriod) {
    if (state.value == null) return;

    final updatedPeriod = newPeriod.copyWith(lastModified: DateTime.now());
    state = AsyncData(updatedPeriod);
    _debouncedSave(updatedPeriod);
  }

  /// Renames the period and moves its start date, saving at once rather than
  /// after the debounce so the caller can rely on the edit being on disk.
  ///
  /// The new start date reorders periods and so shifts end dates and which
  /// period is current; the period list and current period are reloaded.
  Future<void> updateDetails({
    required String name,
    required DateTime startDate,
  }) async {
    // A fast caller may arrive before the period has loaded.
    final current = state.value ?? await future;
    if (current == null) return;

    // The edit below supersedes any save still waiting on the debounce;
    // letting it fire afterwards would write the old name back.
    _debounceTimer?.cancel();
    final updated = current.copyWith(
      name: name,
      startDate: startDate,
      lastModified: DateTime.now(),
    );
    state = AsyncData(updated);

    final repo = await ref.read(periodRepositoryProvider.future);
    await repo.savePeriod(updated);
    // See _debouncedSave for why these two are invalidated.
    ref.invalidate(periodLoadResultProvider);
    ref.invalidate(currentPeriodProvider);
  }

  /// Adds a fact expense to a specific category.
  void addFactExpense(String categoryId, FactExpense expense) {
    final current = state.value;
    if (current == null) return;

    final updatedCategories = current.categories.map((cat) {
      if (cat.id == categoryId) {
        return cat.copyWith(factExpenses: [...cat.factExpenses, expense]);
      }
      return cat;
    }).toList();

    updatePeriod(current.copyWith(categories: updatedCategories));
  }

  /// Checks off a planned expense as paid, recording [amount] — what was
  /// actually paid, which may differ from the plan — as a linked
  /// FactExpense. The planned amount itself is left alone, so the next period
  /// still plans the usual figure.
  ///
  /// A payment already checked off is left as it is.
  void completePlannedExpense(
    String categoryId,
    String expenseId, {
    required double amount,
  }) {
    final current = state.value;
    if (current == null) return;

    final updatedCategories = current.categories.map((cat) {
      if (cat.id != categoryId) return cat;

      final planned = cat.plannedExpenses
          .where((p) => p.id == expenseId)
          .firstOrNull;
      if (planned == null || planned.isCompleted) return cat;

      return cat.copyWith(
        plannedExpenses: [
          for (final p in cat.plannedExpenses)
            p.id == expenseId ? p.copyWith(isCompleted: true) : p,
        ],
        factExpenses: [
          ...cat.factExpenses,
          FactExpense(
            id: const Uuid().v4(),
            amount: amount,
            description: planned.description,
            timestamp: DateTime.now(),
            linkedPlannedExpenseId: planned.id,
          ),
        ],
      );
    }).toList();

    updatePeriod(current.copyWith(categories: updatedCategories));
  }

  /// Unchecks a paid planned expense and removes the FactExpense that
  /// recorded its payment.
  void reopenPlannedExpense(String categoryId, String expenseId) {
    final current = state.value;
    if (current == null) return;

    final updatedCategories = current.categories.map((cat) {
      if (cat.id != categoryId) return cat;

      return cat.copyWith(
        plannedExpenses: [
          for (final p in cat.plannedExpenses)
            p.id == expenseId ? p.copyWith(isCompleted: false) : p,
        ],
        factExpenses: cat.factExpenses
            .where((f) => f.linkedPlannedExpenseId != expenseId)
            .toList(),
      );
    }).toList();

    updatePeriod(current.copyWith(categories: updatedCategories));
  }

  /// Adds a planned expense to a specific category.
  void addPlannedExpense(String categoryId, PlannedExpense expense) {
    final current = state.value;
    if (current == null) return;

    final updatedCategories = current.categories.map((cat) {
      if (cat.id == categoryId) {
        return cat.copyWith(plannedExpenses: [...cat.plannedExpenses, expense]);
      }
      return cat;
    }).toList();

    updatePeriod(current.copyWith(categories: updatedCategories));
  }

  /// Replaces a planned expense by matching its `id` in the given category.
  void updatePlannedExpense(String categoryId, PlannedExpense updated) {
    final current = state.value;
    if (current == null) return;

    final updatedCategories = current.categories.map((cat) {
      if (cat.id == categoryId) {
        final updatedPlanned = cat.plannedExpenses.map((p) {
          return p.id == updated.id ? updated : p;
        }).toList();
        return cat.copyWith(plannedExpenses: updatedPlanned);
      }
      return cat;
    }).toList();

    updatePeriod(current.copyWith(categories: updatedCategories));
  }

  /// Removes a planned expense by `id` and cascade-deletes any linked fact
  /// expense.
  void removePlannedExpense(String categoryId, String expenseId) {
    final current = state.value;
    if (current == null) return;

    final updatedCategories = current.categories.map((cat) {
      if (cat.id == categoryId) {
        return cat.copyWith(
          plannedExpenses: cat.plannedExpenses
              .where((p) => p.id != expenseId)
              .toList(),
          factExpenses: cat.factExpenses
              .where((f) => f.linkedPlannedExpenseId != expenseId)
              .toList(),
        );
      }
      return cat;
    }).toList();

    updatePeriod(current.copyWith(categories: updatedCategories));
  }

  /// Appends a new category to the period.
  void addCategory(Category category) {
    final current = state.value;
    if (current == null) return;

    updatePeriod(
      current.copyWith(categories: [...current.categories, category]),
    );
  }

  /// Replaces a category by matching its `id`.
  void updateCategory(Category updated) {
    final current = state.value;
    if (current == null) return;

    final updatedCategories = current.categories.map((cat) {
      return cat.id == updated.id ? updated : cat;
    }).toList();

    updatePeriod(current.copyWith(categories: updatedCategories));
  }

  /// Removes a category by `id`.
  void removeCategory(String categoryId) {
    final current = state.value;
    if (current == null) return;

    final updatedCategories = current.categories
        .where((cat) => cat.id != categoryId)
        .toList();

    updatePeriod(current.copyWith(categories: updatedCategories));
  }

  /// Removes a fact expense by `expenseId` from the given category.
  /// If the removed fact has a `linkedPlannedExpenseId`, the corresponding
  /// planned expense is unchecked.
  void removeFactExpense(String categoryId, String expenseId) {
    final current = state.value;
    if (current == null) return;

    final updatedCategories = current.categories.map((cat) {
      if (cat.id == categoryId) {
        final removedFact = cat.factExpenses
            .where((e) => e.id == expenseId)
            .firstOrNull;

        final updatedFacts = cat.factExpenses
            .where((e) => e.id != expenseId)
            .toList();

        var updatedPlanned = cat.plannedExpenses;
        if (removedFact?.linkedPlannedExpenseId != null) {
          final linkedId = removedFact!.linkedPlannedExpenseId;
          updatedPlanned = cat.plannedExpenses.map((p) {
            if (p.id == linkedId) {
              return p.copyWith(isCompleted: false);
            }
            return p;
          }).toList();
        }

        return cat.copyWith(
          factExpenses: updatedFacts,
          plannedExpenses: updatedPlanned,
        );
      }
      return cat;
    }).toList();

    updatePeriod(current.copyWith(categories: updatedCategories));
  }

  void _debouncedSave(Period period) {
    _debounceTimer?.cancel();
    // Resolve the repository now, not when the timer fires: an edit belongs
    // to the vault that was open when it was made, and a vault switch within
    // the debounce window would otherwise write it into the new vault.
    final repoFuture = ref.read(periodRepositoryProvider.future);
    _debounceTimer = Timer(const Duration(milliseconds: 500), () async {
      try {
        final repo = await repoFuture;
        await repo.savePeriod(period);
        // Invalidate global providers so the rest of the app stays in sync.
        // This must target periodLoadResultProvider, the single disk read:
        // allPeriodsProvider only derives from it, and the dashboard's load
        // warning banner holds it alive, so invalidating the derived provider
        // alone would just replay the cached, pre-save result.
        ref.invalidate(periodLoadResultProvider);
        // currentPeriodProvider reads the repository directly, so it needs
        // its own invalidation.
        ref.invalidate(currentPeriodProvider);
      } catch (_) {
        // Handle error visually via a separate notification provider if needed.
      }
    });
  }
}
