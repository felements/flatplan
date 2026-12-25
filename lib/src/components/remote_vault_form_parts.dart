import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../providers/remote_connect.dart';
import '../sync/remote_store.dart';
import 'connect_texts.dart';

/// The folder check as the Folder field's helper: an icon per state so
/// "checking", "found", "nothing there" and "failed" read at a glance.
class FolderStatus extends StatelessWidget {
  final FolderCheck check;

  const FolderStatus(this.check, {super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final muted = colorScheme.onSurfaceVariant;
    final Widget icon;
    Color color = muted;
    switch (check.kind) {
      case FolderCheckKind.checking:
        icon = SizedBox(
          width: 14,
          height: 14,
          child: CircularProgressIndicator(strokeWidth: 2, color: muted),
        );
      case FolderCheckKind.periodFiles:
        color = Colors.green.shade600;
        icon = Icon(Icons.check_circle_rounded, size: 16, color: color);
      case FolderCheckKind.empty:
        icon = Icon(Icons.folder_open_outlined, size: 16, color: muted);
      case FolderCheckKind.missing:
        icon = Icon(Icons.create_new_folder_outlined, size: 16, color: muted);
      case FolderCheckKind.newRepository:
        icon = Icon(Icons.fiber_new_outlined, size: 16, color: muted);
      case FolderCheckKind.error:
        color = colorScheme.error;
        icon = Icon(Icons.error_outline_rounded, size: 16, color: color);
    }
    final style = theme.textTheme.bodySmall?.copyWith(color: color);
    final detail = check.detail;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(padding: const EdgeInsets.only(top: 1), child: icon),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(folderCheckText(context.l10n, check), style: style),
              if (detail != null)
                Text(
                  detail,
                  style: theme.textTheme.bodySmall?.copyWith(color: muted, fontFamily: 'monospace'),
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A completed wizard step folded into one line.
class DoneLine extends StatelessWidget {
  final String text;

  const DoneLine(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(Icons.check_circle_rounded, size: 18, color: colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// The token input with its Connect button. The field key and label are
/// the caller's, so each provider's form keeps its own test hooks and wording.
class TokenField extends StatelessWidget {
  final TextEditingController controller;
  final bool busy;
  final VoidCallback onConnect;
  final Key fieldKey;
  final String label;

  const TokenField({
    super.key,
    required this.controller,
    required this.busy,
    required this.onConnect,
    required this.fieldKey,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: TextField(
            key: fieldKey,
            controller: controller,
            obscureText: true,
            autocorrect: false,
            enableSuggestions: false,
            decoration: InputDecoration(labelText: label),
            onSubmitted: (_) => onConnect(),
          ),
        ),
        const SizedBox(width: 12),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: ElevatedButton(
            onPressed: busy ? null : onConnect,
            child: Text(context.l10n.remoteFormConnect),
          ),
        ),
      ],
    );
  }
}

class ErrorLine extends StatelessWidget {
  final String message;

  const ErrorLine(this.message, {super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(message, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
    );
  }
}

/// Opens the trust dialog whenever a form's controller records an [offer],
/// and hands the answer to [trust] or [dismiss].
void useCertificateOffer(
  BuildContext context,
  CertificateRejected? offer, {
  required Future<void> Function() trust,
  required VoidCallback dismiss,
}) {
  useEffect(() {
    if (offer == null) return null;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!context.mounted) return;
      final trusted = await showTrustCertificateDialog(context, offer);
      if (trusted) {
        await trust();
      } else {
        dismiss();
      }
    });
    return null;
  }, [offer]);
}

/// Asks whether to trust [offer]. Returns true when the user chose Trust.
Future<bool> showTrustCertificateDialog(BuildContext context, CertificateRejected offer) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = context.l10n;
      return AlertDialog(
        title: Text(l10n.remoteFormTrustTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.remoteFormTrustIntro(host: offer.host)),
            const SizedBox(height: 12),
            Text(l10n.remoteFormTrustSubject(subject: offer.subject)),
            const SizedBox(height: 4),
            SelectableText(
              l10n.remoteFormTrustFingerprint(fingerprint: offer.fingerprint),
              style: const TextStyle(fontFamily: 'monospace'),
            ),
            const SizedBox(height: 12),
            Text(l10n.remoteFormTrustWarning),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.commonCancel)),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: Text(l10n.remoteFormTrustConfirm)),
        ],
      );
    },
  );
  return result ?? false;
}
