import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../l10n/l10n.dart';
import '../components/sync_texts.dart';
import '../models/models.dart';
import '../providers/open_vault_provider.dart';
import '../providers/vaults_provider.dart';
import '../storage/vault_access_problem.dart';
import 'vault_kinds.dart';
import 'vault_remove.dart';

/// `/settings/vaults`: every vault, with edit, remove and sync actions.
class VaultListView extends ConsumerWidget {
  const VaultListView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final registry = ref.watch(vaultsProvider).value;
    final open = ref.watch(openVaultProvider).value;
    final status = ref.watch(currentSyncStatusProvider);
    final vaults = registry?.vaults ?? const <Vault>[];
    final canRemove = vaults.length > 1;

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(32),
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 28),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.vaultListTitle,
                    style: theme.textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
                FilledButton.icon(
                  onPressed: () => context.go('/settings/vaults/new'),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(l10n.vaultListNewVault),
                ),
              ],
            ),
          ),
          for (final vault in vaults) ...[
            _VaultCard(
              vault: vault,
              isCurrent: vault.id == open?.vault.id,
              accessError: vault.id == open?.vault.id ? open?.accessError : null,
              statusLine: vault.id == open?.vault.id &&
                      vault.location is RemoteVaultLocation
                  ? (status == null ? null : syncStatusText(l10n, status, DateTime.now()))
                  : null,
              canSyncNow: vault.id == open?.vault.id && open?.scheduler != null,
              canRemove: canRemove,
              onSyncNow: () => open?.scheduler?.syncNow(),
              onEdit: () => context.go('/settings/vaults/${vault.id}/edit'),
              onRemove: () => confirmRemoveVault(context, ref, vault),
            ),
            const SizedBox(height: 12),
          ],
          if (!canRemove)
            Text(
              l10n.vaultsLastNotRemovable,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
              ),
            ),
        ],
      ),
    );
  }
}

class _VaultCard extends StatelessWidget {
  final Vault vault;
  final bool isCurrent;
  final VaultAccessProblem? accessError;
  final String? statusLine;
  final bool canSyncNow;
  final bool canRemove;
  final VoidCallback onSyncNow;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  const _VaultCard({
    required this.vault,
    required this.isCurrent,
    required this.accessError,
    required this.statusLine,
    required this.canSyncNow,
    required this.canRemove,
    required this.onSyncNow,
    required this.onEdit,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final kind = vaultKindFor(vault);
    final notice = kind.notice(vault, DateTime.now(), l10n, context.formats);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.3),
          width: 0.5,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(kind.icon, color: colorScheme.primary),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        vault.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isCurrent) ...[
                      const SizedBox(width: 8),
                      _Chip(
                        label: l10n.vaultListCurrent,
                        color: colorScheme.primary,
                      ),
                    ],
                    if (accessError != null) ...[
                      const SizedBox(width: 8),
                      _Chip(
                        label: l10n.vaultListNeedsAttention,
                        color: colorScheme.error,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                // One line, cut short in a narrow window: an S3 endpoint
                // with its bucket and folder is long, so the tooltip shows
                // it whole.
                Tooltip(
                  message: kind.locationLine(vault, l10n),
                  child: Text(
                    kind.locationLine(vault, l10n),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontFamily: 'monospace',
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (statusLine != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    statusLine!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                if (notice != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    notice.text,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: notice.urgent
                          ? colorScheme.error
                          : colorScheme.onSurfaceVariant,
                      fontWeight: notice.urgent ? FontWeight.w600 : null,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (canSyncNow)
            TextButton.icon(
              onPressed: onSyncNow,
              icon: const Icon(Icons.sync_rounded, size: 18),
              label: Text(l10n.vaultListSyncNow),
            ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            onSelected: (value) => value == 'edit' ? onEdit() : onRemove(),
            itemBuilder: (context) => [
              PopupMenuItem(value: 'edit', child: Text(l10n.vaultListEdit)),
              PopupMenuItem(
                value: 'remove',
                enabled: canRemove,
                child: Text(l10n.vaultRemoveAction),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color color;

  const _Chip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color),
      ),
    );
  }
}
