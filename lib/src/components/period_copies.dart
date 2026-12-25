import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../storage/period_repository.dart';

/// A one-line dashboard notice that the vault holds copies of period files,
/// pointing at Settings, where each is listed with what to do. A notice, not
/// an error: nothing is lost, and the period on screen is whole.
///
/// Renders nothing when [copies] is empty.
class PeriodCopiesBanner extends StatelessWidget {
  final List<PeriodCopy> copies;

  /// Opens the list of copies, normally the Settings page.
  final VoidCallback onViewDetails;

  const PeriodCopiesBanner({
    super.key,
    required this.copies,
    required this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    if (copies.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: colorScheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            Icons.file_copy_outlined,
            size: 20,
            color: colorScheme.onTertiaryContainer,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n.periodCopiesBanner(count: copies.length),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onTertiaryContainer,
              ),
            ),
          ),
          const SizedBox(width: 12),
          TextButton(
            onPressed: onViewDetails,
            style: TextButton.styleFrom(
              foregroundColor: colorScheme.onTertiaryContainer,
            ),
            child: Text(l10n.periodCopiesViewDetails),
          ),
        ],
      ),
    );
  }
}

/// The copies of period files in the vault, in Settings under the vault
/// card: what they are, what to do with them, and for each copy which period
/// it is of and how it compares with the file FlatPlan shows.
///
/// FlatPlan never deletes, renames or merges a copy; the person does.
/// Renders nothing when [copies] is empty.
class PeriodCopyList extends StatelessWidget {
  final List<PeriodCopy> copies;

  /// The vault is a remote repository: a copy is deleted there, not in a
  /// folder on this device.
  final bool remote;

  const PeriodCopyList({super.key, required this.copies, required this.remote});

  @override
  Widget build(BuildContext context) {
    if (copies.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;
    final changed = context.formats.dateTime();
    final textColor = colorScheme.onTertiaryContainer;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.file_copy_outlined, size: 18, color: textColor),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  remote
                      ? l10n.periodCopyListHintRemote
                      : l10n.periodCopyListHintLocal,
                  style: theme.textTheme.bodySmall?.copyWith(color: textColor),
                ),
                for (final copy in copies) ...[
                  const SizedBox(height: 10),
                  Text(
                    copy.fileName,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontFamily: 'monospace',
                      color: textColor,
                    ),
                  ),
                  Text(
                    l10n.periodCopyOf(
                      period: copy.periodName,
                      copyChanged: changed.format(copy.copyLastModified),
                      mainFile: copy.mainFileName,
                      mainChanged: changed.format(copy.mainLastModified),
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: textColor.withValues(alpha: 0.8),
                    ),
                  ),
                  if (copy.sameAsMain)
                    Text(
                      l10n.periodCopySameAsMain,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: textColor.withValues(alpha: 0.8),
                        fontStyle: FontStyle.italic,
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
