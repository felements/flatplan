import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../l10n/l10n.dart';
import '../components/error_texts.dart';
import '../components/language_picker.dart';
import '../components/period_copies.dart';
import '../components/period_load_warning.dart';
import '../components/styled_message.dart';
import '../components/vault_banners.dart';
import '../components/vault_texts.dart';
import '../models/models.dart';
import '../providers/ai_stats_settings_provider.dart';
import '../providers/all_periods_provider.dart';
import '../providers/current_period_provider.dart';
import '../providers/open_vault_provider.dart';
import '../storage/period_repository.dart';
import 'vault_kinds.dart';

/// Settings page for period management and app configuration.
class SettingsView extends HookConsumerWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;
    final currentPeriodAsync = ref.watch(currentPeriodProvider);
    final openVaultAsync = ref.watch(openVaultProvider);
    final aiStatsEnabled = ref.watch(aiStatsSettingsProvider).value ?? true;
    final loadFailures =
        ref.watch(periodLoadFailuresProvider).value ??
        const <PeriodLoadFailure>[];
    // None while the vault cannot be read: the last good load's copies may
    // be gone with the folder.
    final copiesAsync = ref.watch(periodCopiesProvider);
    final copies = copiesAsync.hasError
        ? const <PeriodCopy>[]
        : copiesAsync.value ?? const <PeriodCopy>[];

    // The vault card must stay reachable even when period loading fails, so
    // the page is never gated on currentPeriodProvider. Period-dependent
    // sections handle their own empty/loading state inline below.
    final period = currentPeriodAsync.value;

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(32),
        children: [
          // ─── Page header ──────────────────────────────────
          Padding(
            padding: const EdgeInsets.only(bottom: 28),
            child: Text(
              l10n.settingsTitle,
              style: theme.textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
          ),

          // ─── Vault ─────────────────────────────────────────
          _SectionHeader(
            icon: Icons.folder_rounded,
            title: l10n.settingsVaultTitle,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: colorScheme.outlineVariant.withValues(alpha: 0.3),
                width: 0.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                openVaultAsync.when(
                  loading: () => const LinearProgressIndicator(),
                  error: (e, _) => Text(
                    l10n.settingsVaultOpenError(detail: errorText(l10n, e)),
                    style: TextStyle(color: colorScheme.error),
                  ),
                  data: (open) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        open.vault.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          switch (open.vault.location) {
                            LocalVaultLocation(:final path) => path,
                            RemoteVaultLocation() =>
                              l10n.settingsRemoteVaultLocation(
                                kind: vaultKindFor(open.vault).label(l10n),
                              ),
                          },
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            fontFamily: 'monospace',
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (open.accessError != null) ...[
                        const SizedBox(height: 12),
                        VaultAccessBanner(
                          message: vaultAccessProblemText(
                            l10n,
                            open.accessError!,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (loadFailures.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  PeriodLoadFailureList(failures: loadFailures),
                ],
                if (copies.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  PeriodCopyList(
                    copies: copies,
                    remote:
                        openVaultAsync.value?.vault.location
                            is RemoteVaultLocation,
                  ),
                ],
                const SizedBox(height: 10),
                Text(
                  l10n.settingsVaultHint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: () => context.go('/settings/vaults'),
                    icon: const Icon(Icons.inventory_2_outlined, size: 18),
                    label: Text(l10n.settingsManageVaults),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // ─── Language ─────────────────────────────────────
          _SectionHeader(
            icon: Icons.translate_rounded,
            title: l10n.settingsLanguageTitle,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: colorScheme.outlineVariant.withValues(alpha: 0.3),
                width: 0.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const LanguagePicker(),
                const SizedBox(height: 10),
                Text(
                  l10n.settingsLanguageHint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // ─── AI Insights Data ─────────────────────────────
          _SectionHeader(
            icon: Icons.insights_rounded,
            title: l10n.settingsAiTitle,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: colorScheme.outlineVariant.withValues(alpha: 0.3),
                width: 0.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.settingsAiStatsToggle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                    Switch(
                      value: aiStatsEnabled,
                      onChanged: (value) => ref
                          .read(aiStatsSettingsProvider.notifier)
                          .setEnabled(value),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.settingsAiStatsHint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // ─── Active Tracking Instance ─────────────────────
          _SectionHeader(
            icon: Icons.timer_rounded,
            title: l10n.settingsTrackingTitle,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: colorScheme.outlineVariant.withValues(alpha: 0.3),
                width: 0.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (period != null) ...[
                  Text(
                    l10n.settingsCurrentPeriod(name: period.name),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _InfoRow(
                    message: (value) => l10n.settingsBaseCurrency(value: value),
                    value: period.baseCurrency,
                  ),
                  const SizedBox(height: 4),
                  _InfoRow(
                    message: (value) =>
                        l10n.settingsTotalCategories(value: value),
                    value: '${period.categories.length}',
                  ),
                ] else ...[
                  Text(
                    l10n.settingsNoPeriodTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.settingsNoPeriodHint,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 32),

          // ─── About ────────────────────────────────────────
          _SectionHeader(
            icon: Icons.info_outline_rounded,
            title: l10n.settingsAboutTitle,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: colorScheme.outlineVariant.withValues(alpha: 0.3),
                width: 0.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.settingsAboutDescription,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                FutureBuilder<PackageInfo>(
                  future: PackageInfo.fromPlatform(),
                  builder: (context, snapshot) {
                    final version = snapshot.hasData
                        ? '${snapshot.data!.version}+${snapshot.data!.buildNumber}'
                        : '...';
                    return Text(
                      l10n.settingsVersion(version: version),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant.withValues(
                          alpha: 0.7,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: () => launchUrl(
                    Uri.parse('https://www.flaticon.com/free-icons/budget'),
                  ),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.open_in_new_rounded,
                          size: 14,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Budget icons created by Freepik - Flaticon',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.primary,
                            decoration: TextDecoration.underline,
                            decorationColor: colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => showLicensePage(
                    context: context,
                    applicationName: 'FlatPlan',
                  ),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.article_outlined,
                          size: 14,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          l10n.settingsLicenses,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.primary,
                            decoration: TextDecoration.underline,
                            decorationColor: colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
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

/// A section header with icon and title.
class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionHeader({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        Icon(icon, size: 18, color: colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}

/// A simple "label: value" information row; the value stands out from the
/// label.
///
/// [message] is the whole translated line, built around the marker the row
/// passes for [value], so a translation may put the label's colon, or the
/// value, where its language does.
class _InfoRow extends StatelessWidget {
  final String Function(String value) message;
  final String value;

  const _InfoRow({required this.message, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    const marker = '\u{E000}';
    return Text.rich(
      TextSpan(
        style: theme.textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
        children: styledMessage(message(marker), {
          marker: TextSpan(
            text: value,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontWeight: FontWeight.w500,
            ),
          ),
        }),
      ),
    );
  }
}
