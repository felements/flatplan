import 'package:material_ui/material_ui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../l10n/l10n.dart';
import '../logic/basket_insight.dart';
import '../models/models.dart';
import '../providers/all_periods_provider.dart';
import '../providers/period_notifier_provider.dart';
import 'amount_field.dart';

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
    text: switch (existing?.limit) {
      final limit? => context.formats.amountInput().format(limit),
      null => '',
    },
  );
  final thresholdCtrl = TextEditingController(
    text: switch (existing?.bigPurchaseThreshold) {
      final threshold? =>
        context.formats.amountInput(minDecimals: 0).format(threshold),
      null => '',
    },
  );
  // An amount left as the dialog wrote it keeps the stored value: read back
  // from its formatted text it could come out rounded, count as changed and
  // replace a limit another device set meanwhile.
  final shownLimit = limitCtrl.text;
  final shownThreshold = thresholdCtrl.text;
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

  showDialog(
    context: context,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (context, setState) {
          final theme = Theme.of(context);
          final colorScheme = theme.colorScheme;
          final l10n = context.l10n;
          // An income has nothing to ration per day. The switch and the
          // threshold keep their state while hidden, so a type picked by
          // mistake and switched back loses nothing.
          final offersDailyAllowance = type != CategoryType.income;
          final hasDailyAllowance = offersDailyAllowance && isDailyAllowance;
          final thresholdHelper = suggestedThreshold == null
              ? l10n.categoryDialogThresholdHelper
              : l10n.categoryDialogThresholdHelperSuggested(
                  amount: context.formats.wholeNumber().format(
                    suggestedThreshold,
                  ),
                );

          return AlertDialog(
            title: Text(
              isEditing
                  ? l10n.categoryDialogTitleEdit
                  : l10n.categoryDialogTitleNew,
            ),
            content: SizedBox(
              width: 400,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: nameCtrl,
                      decoration: InputDecoration(
                        labelText: l10n.categoryDialogNameLabel,
                        hintText: l10n.categoryDialogNameHint,
                      ),
                      autofocus: true,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descCtrl,
                      decoration: InputDecoration(
                        labelText: l10n.categoryDialogDescriptionLabel,
                      ),
                    ),
                    const SizedBox(height: 12),
                    AmountField(
                      controller: limitCtrl,
                      decoration: InputDecoration(
                        labelText: type == CategoryType.income
                            ? l10n.categoryDialogExpectedLabel
                            : l10n.categoryDialogLimitLabel,
                        hintText: l10n.categoryDialogLimitHint,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const SizedBox(height: 16),
                    Text(
                      l10n.categoryDialogTypeLabel,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Full width, like the fields above: sized to its
                    // entries, the menu measures them in the menu's smaller
                    // text, and a long chosen type ("Необязательный расход")
                    // then no longer fits the field.
                    DropdownMenu<CategoryType>(
                      expandedInsets: EdgeInsets.zero,
                      initialSelection: type,
                      onSelected: (CategoryType? newValue) {
                        if (newValue != null) {
                          setState(() => type = newValue);
                        }
                      },
                      dropdownMenuEntries: [
                        DropdownMenuEntry(
                          value: CategoryType.mandatoryExpense,
                          label: l10n.categoryDialogTypeMandatory,
                        ),
                        DropdownMenuEntry(
                          value: CategoryType.optionalExpense,
                          label: l10n.categoryDialogTypeOptional,
                        ),
                        DropdownMenuEntry(
                          value: CategoryType.income,
                          label: l10n.categoryDialogTypeIncome,
                        ),
                      ],
                    ),
                    if (offersDailyAllowance) ...[
                      const SizedBox(height: 16),
                      SwitchListTile(
                        title: Text(
                          l10n.categoryDialogDailyAllowance,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurface,
                          ),
                        ),
                        subtitle: Text(
                          l10n.categoryDialogDailyAllowanceHint,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        value: isDailyAllowance,
                        onChanged: (v) => setState(() => isDailyAllowance = v),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ],
                    if (hasDailyAllowance)
                      AmountField(
                        controller: thresholdCtrl,
                        decoration: InputDecoration(
                          labelText: l10n.categoryDialogThresholdLabel,
                          helperText: thresholdHelper,
                          helperMaxLines: 3,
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
                  final name = nameCtrl.text.trim();
                  if (name.isEmpty) return;

                  // A text that is no number says so under its field; saving
                  // it would drop the amount the category has.
                  if (AmountField.refuses(context, limitCtrl)) return;
                  if (hasDailyAllowance &&
                      AmountField.refuses(context, thresholdCtrl)) {
                    return;
                  }

                  final limit = limitCtrl.text == shownLimit
                      ? existing?.limit
                      : AmountField.amountIn(context, limitCtrl);
                  final threshold = !hasDailyAllowance
                      ? null
                      : thresholdCtrl.text == shownThreshold
                      ? existing?.bigPurchaseThreshold
                      : AmountField.amountIn(context, thresholdCtrl);
                  final desc = descCtrl.text.trim();

                  final notifier = ref.read(periodProvider(periodId).notifier);

                  var applied = true;
                  if (isEditing) {
                    applied = notifier.updateCategory(
                      existing,
                      existing.copyWith(
                        name: name,
                        description: desc.isEmpty ? null : desc,
                        type: type,
                        limit: limit,
                        isDailyAllowance: hasDailyAllowance,
                        bigPurchaseThreshold: threshold,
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
                        isDailyAllowance: hasDailyAllowance,
                        bigPurchaseThreshold: threshold,
                      ),
                    );
                  }

                  Navigator.pop(ctx);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        !isEditing
                            ? l10n.categoryDialogAdded(name: name)
                            : applied
                            ? l10n.categoryDialogUpdated(name: name)
                            : l10n.categoryDialogRemovedElsewhere,
                      ),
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
