import 'package:material_ui/material_ui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../l10n/l10n.dart';
import '../components/vault_texts.dart';
import '../models/models.dart';
import '../providers/vaults_provider.dart';

/// Asks before forgetting [vault], then removes it. Returns true when the
/// vault was removed; a refusal or a failure (shown as a snack bar)
/// returns false. Shared by the vault list and the edit page.
Future<bool> confirmRemoveVault(
  BuildContext context,
  WidgetRef ref,
  Vault vault,
) async {
  // Read before the first await: the language is not looked up after a gap.
  final l10n = context.l10n;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.vaultRemoveTitle(name: vault.name)),
      content: Text(l10n.vaultRemoveBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.vaultRemoveConfirm),
        ),
      ],
    ),
  );
  if (confirmed != true) return false;
  try {
    await ref.read(vaultsProvider.notifier).remove(vault.id);
    return true;
  } catch (e) {
    if (!context.mounted) return false;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          l10n.vaultRemoveFailed(name: vault.name, detail: errorText(l10n, e)),
        ),
      ),
    );
    return false;
  }
}
