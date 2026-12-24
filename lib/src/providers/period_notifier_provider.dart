import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

import '../models/models.dart';
import '../storage/period_lineage.dart';
import '../storage/period_repository.dart';
import 'all_periods_provider.dart';
import 'current_period_provider.dart';
import 'repository_provider.dart';

part 'period_notifier_provider.g.dart';

/// A family provider that loads and mutates any period by its [periodId].
///
/// Use this instead of [currentPeriodProvider] when operating on a
/// period that may not be the latest one (e.g. historical periods).
///
/// Every edit is recorded as made from the period on screen and handed to
/// the repository at once; the repository saves it after the debounce,
/// keeps it on screen through any reload until it is on disk, and checks it
/// against the file version it was made from.
@Riverpod(retry: retryUnlessVaultUnavailable)
class PeriodNotifier extends _$PeriodNotifier {
  /// The repository the state was loaded from. Edits go there, so an edit
  /// made in the instant after a vault switch stays in its own vault.
  PeriodRepository? _repo;

  @override
  FutureOr<Period?> build(String periodId) async {
    // A build that a newer one replaced may still finish (a slow vault
    // loading after a switch back): it must not hand later edits to its
    // repository. Registered before the first await, so it is told.
    var superseded = false;
    StreamSubscription<PeriodRepositoryEvent>? events;
    ref.onDispose(() {
      superseded = true;
      events?.cancel();
    });
    final repo = await ref.watch(periodRepositoryProvider.future);
    if (superseded) return null;
    // A save that met another version may have left the other one in the
    // file, and an edit taken over from an earlier repository was never on
    // this screen: show what the file holds now.
    events = repo.events.listen((event) {
      final concerned = switch (event) {
        PeriodSaveConflict(periodId: final id) => id == periodId,
        PeriodSaved(periodId: final id, adopted: true) => id == periodId,
        _ => false,
      };
      if (concerned) ref.invalidateSelf();
    });
    final periods = await repo.loadAllPeriods();
    if (!superseded) _repo = repo;
    return periods.where((p) => p.id == periodId).firstOrNull;
  }

  /// Mutates the state and hands the edit to the repository, which saves it
  /// after the debounce.
  ///
  /// [newPeriod] must be built from `state.value` in the same synchronous
  /// turn: it is recorded as made from it.
  void updatePeriod(Period newPeriod) {
    final current = state.value;
    if (current == null) return;

    final updatedPeriod = markEdited(
      current,
      newPeriod.copyWith(lastModified: DateTime.now()),
    );
    state = AsyncData(updatedPeriod);
    _saveLater(updatedPeriod);
  }

  void _saveLater(Period period) {
    final repo = _repo;
    if (repo != null) {
      unawaited(repo.saveLater(period));
      return;
    }
    unawaited(
      ref
          .read(periodRepositoryProvider.future)
          .then((repo) => repo.saveLater(period))
          .catchError((Object _) {}),
    );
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

    // Made from the period on screen, so it replaces any edit of it still
    // waiting on the debounce instead of racing it.
    final updated = markEdited(
      current,
      current.copyWith(
        name: name,
        startDate: startDate,
        lastModified: DateTime.now(),
      ),
    );
    state = AsyncData(updated);

    final PeriodRepository repo =
        _repo ?? await ref.read(periodRepositoryProvider.future);
    await repo.savePeriod(updated);
    // The start date reorders periods: the list and which period is current
    // change with it. periodLoadResultProvider is the single disk read that
    // allPeriodsProvider derives from; currentPeriodProvider reads the
    // repository itself.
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

  /// Applies a dialog's edit of a planned expense: of its description,
  /// amount and due date, those that differ between [before] (what the
  /// dialog opened with) and [after] are set on the payment on screen. The
  /// payment's check-off, and anything another device changed meanwhile,
  /// stay. Returns false, changing nothing, when the payment is gone.
  bool updatePlannedExpense(
    String categoryId,
    PlannedExpense before,
    PlannedExpense after,
  ) {
    final current = state.value;
    if (current == null) return false;
    final category = current.categories
        .where((c) => c.id == categoryId)
        .firstOrNull;
    final onScreen = category?.plannedExpenses
        .where((p) => p.id == before.id)
        .firstOrNull;
    if (category == null || onScreen == null) return false;

    final merged = onScreen.copyWith(
      description: after.description != before.description
          ? after.description
          : onScreen.description,
      amount: after.amount != before.amount ? after.amount : onScreen.amount,
      dueDate: after.dueDate != before.dueDate
          ? after.dueDate
          : onScreen.dueDate,
    );
    updatePeriod(
      current.copyWith(
        categories: [
          for (final cat in current.categories)
            cat.id == categoryId
                ? cat.copyWith(
                    plannedExpenses: [
                      for (final p in cat.plannedExpenses)
                        p.id == before.id ? merged : p,
                    ],
                  )
                : cat,
        ],
      ),
    );
    return true;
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

  /// Applies a dialog's edit of a category: of its name, description,
  /// type, limit, daily allowance and big purchase threshold, those that
  /// differ between [before] (what the dialog opened with) and [after] are
  /// set on the category on screen. Its payments, and anything another
  /// device changed meanwhile, stay. Returns false, changing nothing, when
  /// the category is gone.
  bool updateCategory(Category before, Category after) {
    final current = state.value;
    if (current == null) return false;
    final onScreen = current.categories
        .where((c) => c.id == before.id)
        .firstOrNull;
    if (onScreen == null) return false;

    T pick<T>(T Function(Category c) field) =>
        field(after) != field(before) ? field(after) : field(onScreen);
    final merged = onScreen.copyWith(
      name: pick((c) => c.name),
      description: pick((c) => c.description),
      type: pick((c) => c.type),
      limit: pick((c) => c.limit),
      isDailyAllowance: pick((c) => c.isDailyAllowance),
      bigPurchaseThreshold: pick((c) => c.bigPurchaseThreshold),
    );
    updatePeriod(
      current.copyWith(
        categories: [
          for (final cat in current.categories)
            cat.id == before.id ? merged : cat,
        ],
      ),
    );
    return true;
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
}
