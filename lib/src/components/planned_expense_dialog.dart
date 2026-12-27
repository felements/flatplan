import 'package:material_ui/material_ui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../l10n/l10n.dart';
import '../models/models.dart';
import '../providers/period_notifier_provider.dart';
import 'amount_field.dart';

/// Helper to format a [DueDate] for display.
///
/// An exact date is the locale's own day, short month and year
/// ([AppFormats.dayMonthYear]), so a language orders and inflects it itself.
/// A day of the month reads as an ordinal where the language has them.
String formatDueDate(
  DueDate dueDate,
  AppLocalizations l10n,
  AppFormats formats,
) {
  return dueDate.when(
    exact: formats.dayMonthYear().format,
    dayOfMonth: (day) => l10n.plannedExpenseDueDayOfMonth(
      day: day,
      ordinal: _ordinalEnding(day).name,
    ),
  );
}

/// The ending an English ordinal takes: `one` for 1st, 21st and 31st, `two`
/// for 2nd and 22nd, `few` for 3rd and 23rd, `other` for the rest (4th and
/// the teens 11th to 13th). The message selects on it; gen-l10n takes no
/// `=21` plural case, so an ordinal cannot be a plural on the day.
enum _OrdinalEnding { one, two, few, other }

_OrdinalEnding _ordinalEnding(int day) {
  if (day % 100 >= 11 && day % 100 <= 13) return _OrdinalEnding.other;
  return switch (day % 10) {
    1 => _OrdinalEnding.one,
    2 => _OrdinalEnding.two,
    3 => _OrdinalEnding.few,
    _ => _OrdinalEnding.other,
  };
}

enum _DueDateType { exact, dayOfMonth }

/// Shows a dialog for adding or editing a planned expense, or a planned
/// income when [isIncome] says the category is one: the model is the same,
/// the texts name what it is.
///
/// The [periodId] determines which period's notifier receives the mutation.
void showPlannedExpenseDialog(
  BuildContext context,
  WidgetRef ref,
  String categoryId,
  PlannedExpense? existing, {
  required String periodId,
  required bool isIncome,
}) {
  final isEditing = existing != null;
  final descCtrl = TextEditingController(text: existing?.description ?? '');
  final amountCtrl = TextEditingController(
    text: existing != null
        ? context.formats.amountInput().format(existing.amount)
        : '',
  );
  // An amount left as the dialog wrote it keeps the stored value: read back
  // from its formatted text it could come out rounded, count as changed and
  // replace an amount another device set meanwhile.
  final shownAmount = amountCtrl.text;

  // Determine initial due date type and value from existing.
  _DueDateType dueDateType = _DueDateType.dayOfMonth;
  DateTime? exactDate;
  int dayOfMonth = 1;

  if (existing != null) {
    existing.dueDate.when(
      exact: (date) {
        dueDateType = _DueDateType.exact;
        exactDate = date;
      },
      dayOfMonth: (day) {
        dueDateType = _DueDateType.dayOfMonth;
        dayOfMonth = day;
      },
    );
  }

  final dayOfMonthCtrl = TextEditingController(text: dayOfMonth.toString());

  showDialog(
    context: context,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (context, setState) {
          final theme = Theme.of(context);
          final colorScheme = theme.colorScheme;
          final l10n = context.l10n;
          final formats = context.formats;

          return AlertDialog(
            title: Text(switch ((isIncome, isEditing)) {
              (true, true) => l10n.plannedIncomeTitleEdit,
              (true, false) => l10n.plannedIncomeTitleNew,
              (false, true) => l10n.plannedExpenseTitleEdit,
              (false, false) => l10n.plannedExpenseTitleNew,
            }),
            content: SizedBox(
              width: 420,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: descCtrl,
                      decoration: InputDecoration(
                        labelText: l10n.plannedExpenseDescriptionLabel,
                        hintText: isIncome
                            ? l10n.plannedIncomeDescriptionHint
                            : l10n.plannedExpenseDescriptionHint,
                      ),
                      autofocus: true,
                    ),
                    const SizedBox(height: 12),
                    AmountField(
                      controller: amountCtrl,
                      decoration: InputDecoration(
                        labelText: l10n.plannedExpenseAmountLabel,
                        hintText: l10n.plannedExpenseAmountHint,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      isIncome
                          ? l10n.plannedIncomeDueDateTitle
                          : l10n.plannedExpenseDueDateTitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SegmentedButton<_DueDateType>(
                      segments: [
                        ButtonSegment(
                          value: _DueDateType.dayOfMonth,
                          label: Text(l10n.plannedExpenseDueTypeDayOfMonth),
                        ),
                        ButtonSegment(
                          value: _DueDateType.exact,
                          label: Text(l10n.plannedExpenseDueTypeExact),
                        ),
                      ],
                      selected: {dueDateType},
                      onSelectionChanged: (sel) {
                        setState(() => dueDateType = sel.first);
                      },
                    ),
                    const SizedBox(height: 12),

                    // Due date value input
                    if (dueDateType == _DueDateType.dayOfMonth)
                      TextField(
                        controller: dayOfMonthCtrl,
                        decoration: InputDecoration(
                          labelText: l10n.plannedExpenseDayLabel,
                        ),
                        keyboardType: TextInputType.number,
                        onChanged: (val) {
                          final parsed = int.tryParse(val);
                          if (parsed != null && parsed >= 1 && parsed <= 31) {
                            dayOfMonth = parsed;
                          }
                        },
                      ),
                    if (dueDateType == _DueDateType.exact)
                      InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: exactDate ?? DateTime.now(),
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) {
                            setState(() => exactDate = picked);
                          }
                        },
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: l10n.plannedExpenseDateLabel,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                exactDate != null
                                    ? formats.fullDate().format(exactDate!)
                                    : l10n.plannedExpenseDatePlaceholder,
                                style: theme.textTheme.bodyLarge,
                              ),
                              Icon(
                                Icons.calendar_today_rounded,
                                size: 18,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(l10n.commonCancel),
              ),
              ElevatedButton(
                onPressed: () {
                  final description = descCtrl.text.trim();
                  if (description.isEmpty) return;

                  if (AmountField.refuses(context, amountCtrl)) return;
                  final amount =
                      existing != null && amountCtrl.text == shownAmount
                      ? existing.amount
                      : AmountField.amountIn(context, amountCtrl);
                  if (amount == null || amount <= 0) return;

                  // Build DueDate
                  final DueDate dueDate;
                  switch (dueDateType) {
                    case _DueDateType.exact:
                      if (exactDate == null) return;
                      dueDate = DueDate.exact(date: exactDate!);
                    case _DueDateType.dayOfMonth:
                      final d = int.tryParse(dayOfMonthCtrl.text) ?? dayOfMonth;
                      if (d < 1 || d > 31) return;
                      dueDate = DueDate.dayOfMonth(day: d);
                  }

                  final notifier = ref.read(periodProvider(periodId).notifier);

                  var applied = true;
                  if (isEditing) {
                    applied = notifier.updatePlannedExpense(
                      categoryId,
                      existing,
                      existing.copyWith(
                        description: description,
                        amount: amount,
                        dueDate: dueDate,
                      ),
                    );
                  } else {
                    notifier.addPlannedExpense(
                      categoryId,
                      PlannedExpense(
                        id: const Uuid().v4(),
                        description: description,
                        amount: amount,
                        dueDate: dueDate,
                      ),
                    );
                  }

                  Navigator.pop(ctx);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(switch ((isIncome, isEditing, applied)) {
                        (true, false, _) => l10n.plannedIncomeAdded(
                          description: description,
                        ),
                        (true, true, true) => l10n.plannedIncomeUpdated(
                          description: description,
                        ),
                        (true, true, false) =>
                          l10n.plannedIncomeRemovedElsewhere,
                        (false, false, _) => l10n.plannedExpenseAdded(
                          description: description,
                        ),
                        (false, true, true) => l10n.plannedExpenseUpdated(
                          description: description,
                        ),
                        (false, true, false) =>
                          l10n.plannedExpenseRemovedElsewhere,
                      }),
                    ),
                  );
                },
                child: Text(isEditing ? l10n.commonSave : l10n.commonAdd),
              ),
            ],
          );
        },
      );
    },
  );
}
