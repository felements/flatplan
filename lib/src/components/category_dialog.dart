import 'package:material_ui/material_ui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../logic/basket_insight.dart';
import '../models/models.dart';
import '../providers/all_periods_provider.dart';
import '../providers/period_notifier_provider.dart';

/// Shows a dialog for adding or editing a category.
///
/// The [periodId] determines which period's notifier receives the mutation.
void showCategoryDialog(
  BuildContext context,
  WidgetRef ref,
  Category? existing, {
  required String periodId,
}) {
  final isEditing = existing != null;
  final nameCtrl = TextEditingController(text: existing?.name ?? '');
  final descCtrl = TextEditingController(text: existing?.description ?? '');
  final limitCtrl = TextEditingController(
    text: existing?.limit?.toStringAsFixed(2) ?? '',
  );
  final thresholdCtrl = TextEditingController(
    text: existing?.bigPurchaseThreshold?.toStringAsFixed(0) ?? '',
  );
  var type = existing?.type ?? CategoryType.optionalExpense;
  var isDailyAllowance = existing?.isDailyAllowance ?? false;

  // The suggestion is shown, never written. Pre-filling the field would
  // make an untouched Save persist an inferred threshold and silently
  // switch on an opt-in insight; `Category.bigPurchaseThreshold` is
  // seeded from history but never inferred, so this stays helper text
  // until the user types it in themselves.
  double? suggestedThreshold;
  if (existing != null && existing.bigPurchaseThreshold == null) {
    final periods = ref.read(allPeriodsProvider).value ?? const <Period>[];
    final period = periods.where((p) => p.id == periodId).firstOrNull;
    if (period != null) {
      suggestedThreshold = suggestedBigPurchaseThreshold(
        category: existing,
        period: period,
        allPeriods: periods,
      );
    }
  }

  const thresholdExplanation =
      'Amounts at or above this count as a shop; below it as small '
      'incidental spending. Leave empty to skip the per-shop advice.';
  final thresholdHelper = suggestedThreshold == null
      ? thresholdExplanation
      : 'Suggested from your history: '
            '${suggestedThreshold.toStringAsFixed(0)} — '
            'amounts at or above this count as a shop; below it as small '
            'incidental spending. Leave empty to skip the per-shop advice.';

  showDialog(
    context: context,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (context, setState) {
          final theme = Theme.of(context);
          final colorScheme = theme.colorScheme;

          return AlertDialog(
            title: Text(isEditing ? 'Edit Category' : 'New Category'),
            content: SizedBox(
              width: 400,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Category Name',
                        hintText: 'e.g. Groceries, Rent',
                      ),
                      autofocus: true,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Description (optional)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: limitCtrl,
                      decoration: InputDecoration(
                        labelText: type == CategoryType.income
                            ? 'Expected Amount (optional)'
                            : 'Spending Limit (optional)',
                        hintText: 'e.g. 500.00',
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const SizedBox(height: 16),
                    Text(
                      'Category Type',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownMenu<CategoryType>(
                      initialSelection: type,
                      onSelected: (CategoryType? newValue) {
                        if (newValue != null) {
                          setState(() => type = newValue);
                        }
                      },
                      dropdownMenuEntries: const [
                        DropdownMenuEntry(
                          value: CategoryType.mandatoryExpense,
                          label: 'Mandatory Expense',
                        ),
                        DropdownMenuEntry(
                          value: CategoryType.optionalExpense,
                          label: 'Optional Expense',
                        ),
                        DropdownMenuEntry(
                          value: CategoryType.income,
                          label: 'Income',
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SwitchListTile(
                      title: Text(
                        'Daily Allowance',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurface,
                        ),
                      ),
                      subtitle: Text(
                        'Show per-day remaining budget for this category.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      value: isDailyAllowance,
                      onChanged: (v) => setState(() => isDailyAllowance = v),
                      contentPadding: EdgeInsets.zero,
                    ),
                    if (isDailyAllowance)
                      TextField(
                        controller: thresholdCtrl,
                        decoration: InputDecoration(
                          labelText: 'Big-purchase threshold',
                          helperText: thresholdHelper,
                          helperMaxLines: 3,
                        ),
                        keyboardType: TextInputType.number,
                      ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  final name = nameCtrl.text.trim();
                  if (name.isEmpty) return;

                  final limit = double.tryParse(limitCtrl.text.trim());
                  final desc = descCtrl.text.trim();

                  final notifier = ref.read(periodProvider(periodId).notifier);

                  if (isEditing) {
                    notifier.updateCategory(
                      existing.copyWith(
                        name: name,
                        description: desc.isEmpty ? null : desc,
                        type: type,
                        limit: limit,
                        isDailyAllowance: isDailyAllowance,
                        bigPurchaseThreshold: isDailyAllowance
                            ? double.tryParse(thresholdCtrl.text.trim())
                            : null,
                      ),
                    );
                  } else {
                    notifier.addCategory(
                      Category(
                        id: const Uuid().v4(),
                        name: name,
                        description: desc.isEmpty ? null : desc,
                        type: type,
                        limit: limit,
                        isDailyAllowance: isDailyAllowance,
                        bigPurchaseThreshold: isDailyAllowance
                            ? double.tryParse(thresholdCtrl.text.trim())
                            : null,
                      ),
                    );
                  }

                  Navigator.pop(ctx);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isEditing
                            ? 'Category "$name" updated'
                            : 'Category "$name" added',
                      ),
                    ),
                  );
                },
                child: Text(isEditing ? 'Save' : 'Add'),
              ),
            ],
          );
        },
      );
    },
  );
}
