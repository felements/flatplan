import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../l10n/l10n.dart';
import '../logic/amount_input.dart';
import '../models/models.dart';

/// Asks how much was actually paid — or received, for an income — when a
/// planned payment is checked off.
///
/// The field starts with the planned amount, selected, so Enter keeps the
/// plan and typing replaces it. Returns the amount, or null when cancelled.
Future<double?> showPlannedPaymentDialog(
  BuildContext context, {
  required PlannedExpense planned,
  required bool isIncome,
  required NumberFormat format,
}) {
  return showDialog<double>(
    context: context,
    builder: (_) => _PlannedPaymentDialog(
      planned: planned,
      isIncome: isIncome,
      format: format,
    ),
  );
}

class _PlannedPaymentDialog extends StatefulWidget {
  final PlannedExpense planned;
  final bool isIncome;
  final NumberFormat format;

  const _PlannedPaymentDialog({
    required this.planned,
    required this.isIncome,
    required this.format,
  });

  @override
  State<_PlannedPaymentDialog> createState() => _PlannedPaymentDialogState();
}

class _PlannedPaymentDialogState extends State<_PlannedPaymentDialog> {
  late final TextEditingController _amount;

  @override
  void initState() {
    super.initState();
    final text = widget.planned.amount.toStringAsFixed(2);
    _amount = TextEditingController(text: text)
      ..selection = TextSelection(baseOffset: 0, extentOffset: text.length);
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  /// The typed amount, accepting a decimal comma; null unless it is a
  /// positive number, the same rule as the quick-add row.
  double? get _parsed {
    final value = parseAmount(_amount.text);
    return value != null && value.isFinite && value > 0 ? value : null;
  }

  void _submit() {
    final amount = _parsed;
    if (amount == null) return;
    Navigator.pop(context, amount);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;
    final isIncome = widget.isIncome;

    return AlertDialog(
      title: Text(
        isIncome
            ? l10n.plannedPaymentTitleReceived
            : l10n.plannedPaymentTitlePaid,
      ),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.planned.description,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              l10n.plannedPaymentPlanned(
                amount: widget.format.format(widget.planned.amount),
              ),
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _amount,
              autofocus: true,
              decoration: InputDecoration(
                labelText: isIncome
                    ? l10n.plannedPaymentAmountReceived
                    : l10n.plannedPaymentAmountPaid,
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textInputAction: TextInputAction.done,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _submit(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.commonCancel),
        ),
        ElevatedButton(
          onPressed: _parsed == null ? null : _submit,
          child: Text(
            isIncome
                ? l10n.plannedPaymentConfirmReceived
                : l10n.plannedPaymentConfirmPaid,
          ),
        ),
      ],
    );
  }
}
