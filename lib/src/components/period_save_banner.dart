import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../storage/period_repository.dart';
import 'period_texts.dart';

/// A dashboard warning, one line per period, that edits are not on disk yet
/// and why. Shown above every dashboard state, the unavailable vault
/// included: the edits are kept and saved when the vault can take them.
///
/// Renders nothing when [unsaved] is empty.
class PeriodSaveFailureBanner extends StatelessWidget {
  final List<PeriodSaveFailed> unsaved;

  const PeriodSaveFailureBanner({super.key, required this.unsaved});

  @override
  Widget build(BuildContext context) {
    if (unsaved.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.sync_problem_rounded,
            size: 20,
            color: colorScheme.onErrorContainer,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final entry in unsaved)
                  Text(
                    l10n.periodSaveUnsaved(
                      period: entry.periodName,
                      reason: periodSaveProblemText(l10n, entry.problem),
                    ),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onErrorContainer,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
