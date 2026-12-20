import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../storage/period_repository.dart';
import 'period_texts.dart';

/// A one-line dashboard warning that some period files could not be read,
/// pointing the user at Settings for the per-file details.
///
/// Renders nothing when [failures] is empty.
class PeriodLoadBanner extends StatelessWidget {
  final List<PeriodLoadFailure> failures;

  /// Invoked when the user asks to see the full list, normally by navigating
  /// to the Settings page.
  final VoidCallback onViewDetails;

  const PeriodLoadBanner({
    super.key,
    required this.failures,
    required this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    if (failures.isEmpty) return const SizedBox.shrink();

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
        children: [
          Icon(
            Icons.warning_amber_rounded,
            size: 20,
            color: colorScheme.onErrorContainer,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n.periodLoadBanner(count: failures.length),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onErrorContainer,
              ),
            ),
          ),
          const SizedBox(width: 12),
          TextButton(
            onPressed: onViewDetails,
            style: TextButton.styleFrom(
              foregroundColor: colorScheme.onErrorContainer,
            ),
            child: Text(l10n.periodLoadViewDetails),
          ),
        ],
      ),
    );
  }
}

/// The per-file breakdown of unreadable period files, shown in Settings
/// alongside the other storage problems.
///
/// Renders nothing when [failures] is empty.
class PeriodLoadFailureList extends StatelessWidget {
  final List<PeriodLoadFailure> failures;

  const PeriodLoadFailureList({super.key, required this.failures});

  @override
  Widget build(BuildContext context) {
    if (failures.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.warning_amber_rounded,
            size: 18,
            color: colorScheme.onErrorContainer,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.periodLoadListHint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onErrorContainer,
                  ),
                ),
                for (final failure in failures) ...[
                  const SizedBox(height: 10),
                  Text(
                    failure.fileName,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontFamily: 'monospace',
                      color: colorScheme.onErrorContainer,
                    ),
                  ),
                  Text(
                    periodLoadProblemText(context.l10n, failure.problem),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onErrorContainer.withValues(
                        alpha: 0.8,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
