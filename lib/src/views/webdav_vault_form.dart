import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../l10n/l10n.dart';
import '../components/connect_texts.dart';
import '../components/error_texts.dart';
import '../components/remote_vault_form_parts.dart';
import '../components/wizard_steps.dart';
import '../models/models.dart';
import '../providers/app_paths_provider.dart';
import '../providers/connect_problem.dart';
import '../providers/open_vault_provider.dart';
import '../providers/remote_connect.dart';
import '../providers/vaults_provider.dart';
import '../providers/webdav_connect_controller.dart';
import '../sync/sync_reset.dart';
import '../sync/webdav/webdav_settings.dart';

/// Create or edit a WebDAV vault. Creating is a two-step wizard (sign in,
/// then the vault); the edit form shows everything at once.
class WebDavVaultForm extends HookConsumerWidget {
  final Vault? existing;

  const WebDavVaultForm({super.key, this.existing});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    // Read once here: the async callbacks below run after an await, where
    // the context may no longer be looked up.
    final l10n = context.l10n;
    final existingSettings = switch (existing?.location) {
      RemoteVaultLocation(:final settings) => WebDavSettings.fromSettings(settings),
      _ => null,
    };
    final controller = useMemoized(
      () => WebDavConnectController(
        apiFactory: ref.read(webDavApiFactoryProvider),
        existing: existingSettings,
      ),
      [existing?.id],
    );
    useEffect(() => controller.dispose, [controller]);
    useListenable(controller);

    final name = useTextEditingController(text: existing?.name ?? '');
    final url = useTextEditingController(text: existingSettings?.url ?? '');
    final user = useTextEditingController(text: existingSettings?.username ?? '');
    final password = useTextEditingController();
    final nameError = useState<String?>(null);
    final saving = useState(false);
    final nameTouched = useState(existing != null);
    final storedPassword = useState<String?>(null);
    final passwordLoaded = useState(false);
    final secretError = useState<String?>(null);
    final replacing = useState(false);
    useEffect(() {
      if (existing == null) return null;
      () async {
        try {
          final value = await ref.read(vaultSecretsProvider).read(existing!.id, WebDavSettings.secretName);
          if (!context.mounted) return;
          storedPassword.value = value;
          passwordLoaded.value = true;
        } catch (e) {
          if (!context.mounted) return;
          storedPassword.value = null;
          secretError.value = l10n.webDavFormPasswordUnreadable(detail: errorText(l10n, e));
          passwordLoaded.value = true;
        }
      }();
      return null;
    }, [existing?.id]);

    // Suggest the folder's name once, unless the user already typed one.
    useEffect(() {
      final suggested = controller.suggestedName;
      if (suggested != null && !nameTouched.value && name.text.isEmpty) {
        name.text = suggested;
      }
      return null;
    }, [controller.suggestedName]);

    // The trust dialog opens whenever the controller records an offer.
    useEffect(() {
      final offer = controller.pendingCertificate;
      if (offer == null) return null;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!context.mounted) return;
        final trusted = await showTrustCertificateDialog(context, offer);
        if (trusted) {
          await controller.trustCertificate();
        } else {
          controller.dismissCertificate();
        }
      });
      return null;
    }, [controller.pendingCertificate]);

    Future<void> save() async {
      final trimmed = name.text.trim();
      if (trimmed.isEmpty) {
        nameError.value = l10n.vaultFormNameRequired;
        return;
      }
      saving.value = true;
      try {
        final id = existing?.id ?? const Uuid().v4();
        final secrets = ref.read(vaultSecretsProvider);
        final newPassword = controller.password;
        // Secret first: a crash between the two leaves an orphan secret,
        // never a vault without a password.
        if (newPassword != null) {
          await secrets.write(id, WebDavSettings.secretName, newPassword);
        }
        // A new marker means a folder the journal's baseline does not
        // describe: the sync restarts from scratch before the vault points
        // at it, so an empty folder can never delete the mirror.
        if (existing != null && controller.newMarker != null) {
          final open = ref.read(openVaultProvider.exists) ? ref.read(openVaultProvider).value : null;
          // A scheduler the vault left behind when it stopped being the open
          // one would save its old journal over the reset.
          await ref.read(retiringSchedulersProvider).whenIdle(id);
          await restartSyncFromScratch(
            vaultId: id,
            paths: await ref.read(appPathsProvider.future),
            openScheduler: open?.vault.id == id ? open?.scheduler : null,
          );
        }
        final vault = Vault(
          id: id,
          name: trimmed,
          location: VaultLocation.remote(
            kind: WebDavSettings.kind,
            settings: controller.toSettings().toSettings(),
            secretNames: const [WebDavSettings.secretName],
          ),
          createdAt: existing?.createdAt ?? DateTime.now(),
        );
        final vaults = ref.read(vaultsProvider.notifier);
        if (existing == null) {
          await vaults.add(vault);
        } else {
          await vaults.updateVault(vault);
        }
        if (!context.mounted) return;
        final navigator = Navigator.of(context);
        if (navigator.canPop()) navigator.pop();
      } catch (e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.vaultFormSaveFailed(detail: errorText(l10n, e)))),
        );
      } finally {
        if (context.mounted) saving.value = false;
      }
    }

    final isEdit = existing != null;
    final hint = theme.textTheme.bodySmall?.copyWith(
      color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
    );
    final showPasswordField =
        !isEdit || replacing.value || (passwordLoaded.value && storedPassword.value == null);
    final passwordRequired =
        isEdit && (!passwordLoaded.value || replacing.value || storedPassword.value == null);
    // On the edit form a Save landing while a check is in flight would
    // store what the user is still waiting to see change.
    final canSubmit = !saving.value &&
        (isEdit
            ? !controller.busy && (!passwordRequired || controller.password != null)
            : controller.canSave);
    final atSignIn = controller.step != ConnectStep.target;
    final error = controller.connectError;
    final errorLine = error == null ? null : ErrorLine(connectProblemText(l10n, error));
    // An edited vault keeps its address: a redirect is only named there.
    final redirect = !isEdit && error is ConnectWebDavRedirects && error.sameHost
        ? Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              key: const Key('webdav-use-address'),
              onPressed: controller.busy
                  ? null
                  : () async {
                      await controller.useRedirectedAddress();
                      url.text = controller.url;
                    },
              child: Text(l10n.connectWebDavUseAddress),
            ),
          )
        : null;
    final leftovers = controller.probeLeftovers;
    final leftoverLine = leftovers.isEmpty
        ? null
        : Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              l10n.webDavFormProbeLeftover(
                count: leftovers.length,
                names: leftovers.join(', '),
              ),
              style: hint,
            ),
          );
    final storedOrVerified = controller.password ?? storedPassword.value;

    final addressSection = <Widget>[
      TextField(
        key: const Key('webdav-url'),
        controller: url,
        enabled: !isEdit,
        keyboardType: TextInputType.url,
        autocorrect: false,
        decoration: InputDecoration(
          labelText: l10n.webDavFormAddress,
          hintText: 'https://cloud.example.com/remote.php/dav/files/alice/Budget',
          helperText: l10n.remoteFormHttpAllowed,
        ),
        onChanged: controller.setUrl,
      ),
      // The open help's top border would touch the helper line otherwise.
      const SizedBox(height: 4),
      _Help(title: l10n.webDavFormAddressHelpTitle, text: l10n.webDavFormAddressHelp),
      const SizedBox(height: 8),
    ];

    final credentialsSection = <Widget>[
      TextField(
        key: const Key('webdav-user'),
        controller: user,
        autocorrect: false,
        enableSuggestions: false,
        decoration: InputDecoration(labelText: l10n.webDavFormUserName),
      ),
      const SizedBox(height: 20),
      TokenField(
        controller: password,
        busy: controller.busy,
        fieldKey: const Key('webdav-password'),
        label: l10n.webDavFormPassword,
        onConnect: () => isEdit
            ? controller.verifyReplacementCredentials(user.text, password.text)
            : controller.connect(url.text, user.text, password.text),
      ),
      _Help(title: l10n.webDavFormPasswordHelpTitle, text: l10n.webDavFormPasswordHelp),
      ?errorLine,
      ?redirect,
      // A probe that fails keeps a new vault at sign-in, and may leave both
      // of its test files.
      if (!isEdit && leftoverLine != null) leftoverLine,
      const SizedBox(height: 20),
    ];

    final folderState = controller.folder;
    final folderSection = <Widget>[
      if (folderState != null) _WebDavFolderStatus(folderState),
      if (folderState?.kind == WebDavFolderKind.missing && !isEdit)
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            key: const Key('webdav-create-folder'),
            onPressed: controller.busy ? null : controller.createFolder,
            icon: const Icon(Icons.create_new_folder_outlined, size: 18),
            label: Text(l10n.webDavFormCreateFolder),
          ),
        ),
      ?leftoverLine,
    ];

    final nameField = TextField(
      key: const Key('webdav-name'),
      controller: name,
      decoration: InputDecoration(labelText: l10n.vaultFormName, errorText: nameError.value),
      onChanged: (_) {
        nameTouched.value = true;
        nameError.value = null;
      },
    );

    final submit = FilledButton(
      onPressed: canSubmit ? save : null,
      child: Text(isEdit ? l10n.commonSave : l10n.vaultFormCreateVault),
    );

    if (isEdit) {
      final settings = existingSettings!;
      final fingerprint = controller.certFingerprint ?? settings.certFingerprint;
      return Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.remoteFormLocation, style: theme.textTheme.labelLarge),
            Text(settings.locationLine, style: theme.textTheme.bodyMedium?.copyWith(fontFamily: 'monospace')),
            Text(l10n.webDavFormChangeLocationHint, style: hint),
            const SizedBox(height: 20),
            if (secretError.value != null) ErrorLine(secretError.value!),
            if (showPasswordField)
              ...credentialsSection
            else if (passwordLoaded.value) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${settings.username} · ${l10n.webDavFormPasswordStored}',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  TextButton(
                    onPressed: () => replacing.value = true,
                    child: Text(l10n.webDavFormReplacePassword),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
            if (fingerprint != null) ...[
              Text(l10n.remoteFormTrustedCertificate, style: theme.textTheme.labelLarge),
              Text(fingerprint, style: const TextStyle(fontFamily: 'monospace')),
              TextButton(
                // The verified replacement when there is one: the stored
                // password would undo it.
                onPressed: storedOrVerified == null || controller.busy
                    ? null
                    : () => controller.fetchCurrentCertificate(storedOrVerified),
                child: Text(l10n.remoteFormTrustAgain),
              ),
              const SizedBox(height: 12),
            ],
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton(
                key: const Key('webdav-check-folder'),
                onPressed: storedOrVerified == null || controller.busy
                    ? null
                    : () => controller.checkFolder(storedOrVerified),
                child: Text(l10n.webDavFormCheckFolder),
              ),
            ),
            if (controller.markerFound != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  controller.markerFound! ? l10n.webDavFormMarkerFound : l10n.webDavFormMarkerMissing,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: controller.markerFound! ? colorScheme.primary : colorScheme.error,
                  ),
                ),
              ),
            ...folderSection,
            if (controller.markerFound == false) ...[
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(l10n.webDavFormUseFolderHint, style: hint),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  key: const Key('webdav-use-folder'),
                  onPressed: controller.busy ? null : controller.useFolder,
                  child: Text(l10n.webDavFormUseFolder),
                ),
              ),
            ],
            if (controller.newMarker != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(l10n.webDavFormFolderTaken, style: theme.textTheme.bodyMedium),
              ),
            if (!showPasswordField && errorLine != null) errorLine,
            const SizedBox(height: 20),
            nameField,
            const SizedBox(height: 24),
            Align(alignment: Alignment.centerRight, child: submit),
          ],
        ),
      );
    }

    return Material(
      type: MaterialType.transparency,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WizardSteps(
            labels: [l10n.webDavFormStepSignIn, l10n.webDavFormStepVault],
            current: atSignIn ? 0 : 1,
          ),
          const SizedBox(height: 24),
          if (atSignIn) ...[
            ...addressSection,
            ...credentialsSection,
          ] else ...[
            DoneLine('${WebDavSettings.locationLineOf(controller.url)} · ${l10n.webDavFormSignedIn}'),
            const SizedBox(height: 12),
            ...folderSection,
            ?errorLine,
            const SizedBox(height: 20),
            nameField,
            const SizedBox(height: 24),
            Row(
              children: [
                TextButton.icon(
                  onPressed: controller.back,
                  icon: const Icon(Icons.arrow_back_rounded, size: 18),
                  label: Text(l10n.remoteFormBack),
                ),
                const Spacer(),
                submit,
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// A folded help text under a field.
class _Help extends StatelessWidget {
  final String title;
  final String text;

  const _Help({required this.title, required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      title: Text(title, style: theme.textTheme.bodyMedium),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(text, style: theme.textTheme.bodySmall),
          ),
        ),
      ],
    );
  }
}

/// What the folder holds, with an icon per state.
class _WebDavFolderStatus extends StatelessWidget {
  final WebDavFolderState state;

  const _WebDavFolderStatus(this.state);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final found = Colors.green.shade600;
    final (IconData icon, Color color) = switch (state.kind) {
      WebDavFolderKind.missing => (Icons.create_new_folder_outlined, muted),
      WebDavFolderKind.empty => (Icons.folder_open_outlined, muted),
      WebDavFolderKind.files => (Icons.check_circle_rounded, found),
    };
    final style = theme.textTheme.bodySmall?.copyWith(color: color);
    final detail = state.detail;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(padding: const EdgeInsets.only(top: 1), child: Icon(icon, size: 16, color: color)),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (state.kind == WebDavFolderKind.missing) Text(l10n.webDavFolderMissing, style: style),
              if (state.kind == WebDavFolderKind.empty) Text(l10n.webDavFolderEmpty, style: style),
              if (state.periodCount > 0) Text(l10n.webDavFolderPeriodFiles(count: state.periodCount), style: style),
              if (detail != null)
                Text(
                  detail,
                  style: theme.textTheme.bodySmall?.copyWith(color: muted, fontFamily: 'monospace'),
                  overflow: TextOverflow.ellipsis,
                ),
              if (state.otherCount > 0)
                Text(l10n.webDavFolderOtherFiles(count: state.otherCount), style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}
