import 'package:material_ui/material_ui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../l10n/l10n.dart';
import '../logic/period_extensions.dart';
import '../logic/period_logic.dart';
import '../models/models.dart';
import '../providers/current_period_provider.dart';
import '../providers/period_notifier_provider.dart';
import '../providers/repository_provider.dart';
import 'error_texts.dart';

/// Opens the period-creation flow for the open vault.
///
/// With no current period the vault is empty, so the first-period dialog
/// (name, currency, start date) is shown; otherwise the next period is
/// generated from the current one by rollover.
Future<void> showNewPeriodDialog(BuildContext context, WidgetRef ref) {
  final current = ref.read(currentPeriodProvider).value;
  return current == null
      ? _showCreateFirstPeriodDialog(context, ref)
      : _showGenerateDialog(context, ref, current);
}

Future<void> _showCreateFirstPeriodDialog(
  BuildContext context,
  WidgetRef ref,
) async {
  // The texts and the messenger are read before the dialog opens: nothing is
  // read off the context after an await.
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final result =
      await showDialog<({String name, String currency, DateTime startDate})>(
        context: context,
        builder: (ctx) => const _CreateFirstPeriodDialog(),
      );
  if (result == null || !context.mounted) return;

  final newPeriod = createEmptyPeriod(
    startDate: result.startDate,
    name: result.name,
    baseCurrency: result.currency,
  );

  final text = switch (await _save(ref, newPeriod)) {
    _Saved() => l10n.periodDialogCreated(name: result.name),
    // The repository holds it and says so itself (its notice, the
    // dashboard's unsaved banner).
    _Kept() => null,
    _NotCreated(:final reason) => l10n.periodDialogNotCreated(
      name: result.name,
      reason: errorText(l10n, reason),
    ),
  };
  if (text != null) messenger.showSnackBar(SnackBar(content: Text(text)));
}

Future<void> _showGenerateDialog(
  BuildContext context,
  WidgetRef ref,
  Period currentPeriod,
) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final result = await showDialog<({String name, DateTime startDate})>(
    context: context,
    builder: (ctx) => _GeneratePeriodDialog(templateName: currentPeriod.name),
  );
  if (result == null || !context.mounted) return;

  final newPeriod = createNextPeriod(
    currentPeriod: currentPeriod,
    newStartDate: result.startDate,
    newName: result.name,
  );

  final text = switch (await _save(ref, newPeriod)) {
    _Saved() => l10n.periodDialogRolledOver(name: result.name),
    // The repository holds it and says so itself (its notice, the
    // dashboard's unsaved banner).
    _Kept() => null,
    _NotCreated(:final reason) => l10n.periodDialogNotCreated(
      name: result.name,
      reason: errorText(l10n, reason),
    ),
  };
  if (text != null) messenger.showSnackBar(SnackBar(content: Text(text)));
}

/// What became of a new period handed to the vault.
sealed class _SaveOutcome {
  const _SaveOutcome();
}

/// On disk.
final class _Saved extends _SaveOutcome {
  const _Saved();
}

/// Not on disk yet: the repository keeps it and saves it when it can.
final class _Kept extends _SaveOutcome {
  const _Kept();
}

/// Not created at all: the vault cannot be opened, so nothing holds it.
final class _NotCreated extends _SaveOutcome {
  final Object reason;
  const _NotCreated(this.reason);
}

/// Shows [period] as the current one and saves it.
Future<_SaveOutcome> _save(WidgetRef ref, Period period) async {
  try {
    await ref.read(currentPeriodProvider.notifier).setPeriod(period);
    return const _Saved();
  } on VaultUnavailable catch (e) {
    return _NotCreated(e);
  } catch (_) {
    return const _Kept();
  }
}

/// Opens the dialog renaming [period] and moving its start date.
///
/// [allPeriods] are the vault's periods: the picker keeps the start date off
/// any of their start days, and the dialog warns when the move would carry
/// [period] past one of them.
Future<void> showEditPeriodDialog(
  BuildContext context,
  WidgetRef ref, {
  required Period period,
  required List<Period> allPeriods,
}) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  // Nothing on the dashboard watches this period's notifier. Holding it
  // while the dialog is open lets it load, and keeps it from being
  // disposed under the save below.
  final subscription = ref.listenManual(periodProvider(period.id), (_, _) {});
  try {
    final result = await showDialog<({String name, DateTime startDate})>(
      context: context,
      builder: (ctx) =>
          _EditPeriodDialog(period: period, allPeriods: allPeriods),
    );
    if (result == null || !context.mounted) return;
    if (result.name == period.name &&
        result.startDate.isAtSameMomentAs(period.startDate)) {
      return;
    }

    try {
      await ref
          .read(periodProvider(period.id).notifier)
          .updateDetails(name: result.name, startDate: result.startDate);
    } catch (_) {
      // The vault did not take it: the repository keeps the edit, saves it
      // when it can and says so itself.
      return;
    }
    if (!context.mounted) return;
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.periodDialogUpdated(name: result.name))),
    );
  } finally {
    subscription.close();
  }
}

/// Dialog collecting a new name and start date for an existing period.
///
/// Owns its [TextEditingController] so it is disposed only after the
/// dialog's exit animation completes.
class _EditPeriodDialog extends StatefulWidget {
  final Period period;
  final List<Period> allPeriods;

  const _EditPeriodDialog({required this.period, required this.allPeriods});

  @override
  State<_EditPeriodDialog> createState() => _EditPeriodDialogState();
}

class _EditPeriodDialogState extends State<_EditPeriodDialog> {
  late final _nameController = TextEditingController(text: widget.period.name);
  late DateTime _startDate = widget.period.startDate;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      // The day already shown stays selectable even if another period
      // shares it, or the picker would refuse to open on it.
      selectableDayPredicate: (day) =>
          wholeDaysBetween(day, _startDate) == 0 ||
          !isStartDateTaken(widget.period, day, widget.allPeriods),
    );
    if (picked == null) return;
    // Re-picking the original day keeps its stored time of day, so the
    // period does not count as changed.
    setState(
      () => _startDate = wholeDaysBetween(widget.period.startDate, picked) == 0
          ? widget.period.startDate
          : picked,
    );
  }

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    Navigator.pop(context, (name: name, startDate: _startDate));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;
    final passed = periodsPassedBy(
      widget.period,
      _startDate,
      widget.allPeriods,
    );

    return AlertDialog(
      title: Text(l10n.periodDialogEditTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            decoration: InputDecoration(labelText: l10n.periodDialogNameLabel),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(l10n.periodDialogStartDate),
              const SizedBox(width: 4),
              TextButton(
                onPressed: _pickStartDate,
                child: Text(context.formats.fullDate().format(_startDate)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 16,
                color: colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.periodDialogEditPreviousEnds,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          if (passed.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  size: 16,
                  color: colorScheme.error,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.periodDialogEditMovesPast(
                      names: _quotedNames(passed, l10n),
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.error,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.commonCancel),
        ),
        ValueListenableBuilder(
          valueListenable: _nameController,
          builder: (context, value, _) => ElevatedButton(
            onPressed: value.text.trim().isEmpty ? null : _submit,
            child: Text(l10n.commonSave),
          ),
        ),
      ],
    );
  }

  /// `"A"`, `"A" and "B"`, `"A", "B" and "C"`; the quotation marks come from
  /// the translation, the commas between the items stay in code.
  static String _quotedNames(List<Period> periods, AppLocalizations l10n) {
    final names = [
      for (final p in periods) l10n.periodDialogQuotedName(name: p.name),
    ];
    if (names.length == 1) return names.single;
    return l10n.periodDialogNamesAnd(
      rest: names.sublist(0, names.length - 1).join(', '),
      last: names.last,
    );
  }
}

/// Dialog collecting the name, currency, and start date for the first period.
///
/// Owns its [TextEditingController]s so they are disposed only after the
/// dialog's exit animation completes (disposing them right after
/// `showDialog` returns crashes any rebuild during the closing transition).
class _CreateFirstPeriodDialog extends StatefulWidget {
  const _CreateFirstPeriodDialog();

  @override
  State<_CreateFirstPeriodDialog> createState() =>
      _CreateFirstPeriodDialogState();
}

class _CreateFirstPeriodDialogState extends State<_CreateFirstPeriodDialog> {
  final _nameController = TextEditingController();
  final _currencyController = TextEditingController(text: 'EUR');
  DateTime _startDate = DateTime.now();

  @override
  void dispose() {
    _nameController.dispose();
    _currencyController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    final currency = _currencyController.text.trim().toUpperCase();
    if (name.isEmpty) return;

    Navigator.pop(context, (
      name: name,
      currency: currency.isEmpty ? 'EUR' : currency,
      startDate: _startDate,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;
    final formats = context.formats;

    return AlertDialog(
      title: Text(l10n.periodDialogCreateFirstTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: l10n.periodDialogCreateFirstNameLabel,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _currencyController,
            decoration: InputDecoration(
              labelText: l10n.periodDialogCurrencyLabel,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(l10n.periodDialogStartDate),
              const SizedBox(width: 4),
              TextButton(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _startDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    setState(() => _startDate = picked);
                  }
                },
                child: Text(formats.fullDate().format(_startDate)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 16,
                color: colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.periodDialogCreateFirstEndDate,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.commonCancel),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: Text(l10n.periodDialogCreateConfirm),
        ),
      ],
    );
  }
}

/// Dialog collecting the name and start date for the next period.
///
/// Owns its [TextEditingController] so it is disposed only after the
/// dialog's exit animation completes.
class _GeneratePeriodDialog extends StatefulWidget {
  /// Name of the current period, whose categories and recurring planned
  /// payments seed the new one.
  final String templateName;

  const _GeneratePeriodDialog({required this.templateName});

  @override
  State<_GeneratePeriodDialog> createState() => _GeneratePeriodDialogState();
}

class _GeneratePeriodDialogState extends State<_GeneratePeriodDialog> {
  final _nameController = TextEditingController();
  DateTime _startDate = DateTime.now();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    Navigator.pop(context, (name: name, startDate: _startDate));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;
    final formats = context.formats;

    return AlertDialog(
      title: Text(l10n.periodDialogGenerateTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: l10n.periodDialogGenerateNameLabel,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(l10n.periodDialogStartDate),
              const SizedBox(width: 4),
              TextButton(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _startDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    setState(() => _startDate = picked);
                  }
                },
                child: Text(formats.fullDate().format(_startDate)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.copy_all_rounded,
                size: 16,
                color: colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.periodDialogGenerateCarriedOver(
                    template: widget.templateName,
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 16,
                color: colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.periodDialogGeneratePreviousEnds,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.commonCancel),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: Text(l10n.periodDialogGenerateConfirm),
        ),
      ],
    );
  }
}
