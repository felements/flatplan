import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../l10n/l10n.dart';
import '../components/connect_texts.dart';
import '../components/remote_vault_form_parts.dart';
import '../components/vault_texts.dart';
import '../components/wizard_steps.dart';
import '../models/models.dart';
import '../providers/gitea_connect_controller.dart';
import '../providers/remote_connect.dart';
import '../providers/vaults_provider.dart';
import '../sync/gitea/gitea_settings.dart';
import 'project_initial.dart';

/// Create or edit a Gitea / Forgejo vault. One scrolling column that reveals
/// each step as the previous one succeeds; nothing needs a wide screen.
class GiteaVaultForm extends HookConsumerWidget {
  final Vault? existing;

  const GiteaVaultForm({super.key, this.existing});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    // Read once here: the async callbacks below run after an await, where
    // the context may no longer be looked up.
    final l10n = context.l10n;
    final existingSettings = switch (existing?.location) {
      RemoteVaultLocation(:final settings) => GiteaSettings.fromSettings(settings),
      _ => null,
    };
    final controller = useMemoized(
      () => GiteaConnectController(
        apiFactory: ref.read(giteaApiFactoryProvider),
        existing: existingSettings,
      ),
      [existing?.id],
    );
    useEffect(() => controller.dispose, [controller]);
    useListenable(controller);

    final name = useTextEditingController(text: existing?.name ?? '');
    final url = useTextEditingController(text: existingSettings?.baseUrl ?? '');
    final token = useTextEditingController();
    final search = useTextEditingController();
    final folder = useTextEditingController(text: controller.folder);
    final folderFocus = useFocusNode();
    // Tab and programmatic focus moves never fire onTapOutside or
    // onSubmitted, so the check also runs when the field loses focus.
    useEffect(() {
      void onFocus() {
        if (!folderFocus.hasFocus) controller.setFolder(folder.text);
      }
      folderFocus.addListener(onFocus);
      return () => folderFocus.removeListener(onFocus);
    }, [folderFocus, controller]);
    final nameError = useState<String?>(null);
    final saving = useState(false);
    final nameTouched = useState(existing != null);
    final storedToken = useState<String?>(null);
    final tokenLoaded = useState(false);
    final secretError = useState<String?>(null);
    final replacing = useState(false);
    useEffect(() {
      if (existing == null) return null;
      () async {
        try {
          final value = await ref.read(vaultSecretsProvider).read(existing!.id, GiteaSettings.secretName);
          if (!context.mounted) return;
          storedToken.value = value;
          tokenLoaded.value = true;
        } catch (e) {
          if (!context.mounted) return;
          storedToken.value = null;
          secretError.value = l10n.remoteFormStoredTokenUnreadable(detail: errorText(l10n, e));
          tokenLoaded.value = true;
        }
      }();
      return null;
    }, [existing?.id]);

    // Suggest the repository name once, unless the user already typed one.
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
        final newToken = controller.token;
        // Secret first: a crash between the two leaves an orphan secret,
        // never a vault without a token.
        if (newToken != null) {
          await secrets.write(id, GiteaSettings.secretName, newToken);
        }
        final settings = existing == null
            ? controller.toSettings()
            : existingSettings!.copyWith(certFingerprint: controller.certFingerprint);
        final vault = Vault(
          id: id,
          name: trimmed,
          location: VaultLocation.remote(
            kind: GiteaSettings.kind,
            settings: settings.toSettings(),
            secretNames: const [GiteaSettings.secretName],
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
    final showTokenField = !isEdit || replacing.value || (tokenLoaded.value && storedToken.value == null);
    final tokenRequired = isEdit && (!tokenLoaded.value || replacing.value || storedToken.value == null);
    // `!controller.busy` matters on the edit form: a Save landing while a
    // "Trust again" is still in flight would store the pre-trust
    // fingerprint and lose the answer the user is waiting for. In create
    // mode gating on busy would swallow the first click on "Create vault":
    // the folder field's onTapOutside starts a folder check on
    // pointer-down, flipping busy true before pointer-up disables the
    // button.
    final canSubmit = !saving.value &&
        (isEdit
            ? (!controller.busy && (!tokenRequired || controller.token != null))
            : controller.canSave);

    final atToken = controller.step.index <= ConnectStep.token.index;
    final atProject = controller.step == ConnectStep.project;
    final atTarget = controller.step == ConnectStep.target;
    final host = Uri.tryParse(controller.baseUrl)?.host ?? controller.baseUrl;
    final serverLabel = controller.serverLabel;

    // The create flow is a wizard: one step's fields at a time, every
    // earlier step folded into one summary line. The edit form keeps
    // everything visible, because nothing there is sequential.
    final serverSection = <Widget>[
      TextField(
        key: const Key('gitea-url'),
        controller: url,
        enabled: !isEdit,
        keyboardType: TextInputType.url,
        autocorrect: false,
        decoration: InputDecoration(
          labelText: l10n.giteaFormServerUrl,
          hintText: 'https://git.example.com',
          helperText: l10n.remoteFormHttpAllowed,
        ),
        onChanged: controller.setBaseUrl,
      ),
      const SizedBox(height: 20),
    ];

    final tokenSection = <Widget>[
      if (showTokenField) ...[
        if (secretError.value != null) ErrorLine(secretError.value!),
        TokenField(
          controller: token,
          busy: controller.busy,
          fieldKey: const Key('gitea-token'),
          label: l10n.giteaFormToken,
          onConnect: () => isEdit
              ? controller.verifyReplacementToken(token.text.trim())
              : controller.connect(token.text.trim()),
        ),
        const _TokenHelp(),
        if (controller.connectError != null) ErrorLine(connectProblemText(l10n, controller.connectError!)),
        if (controller.token != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              serverLabel == null ? l10n.remoteFormConnected : l10n.giteaFormConnectedTo(server: serverLabel),
              style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.primary),
            ),
          ),
        const SizedBox(height: 20),
      ] else if (isEdit && tokenLoaded.value) ...[
        Row(
          children: [
            Expanded(child: Text(l10n.remoteFormTokenStored, style: theme.textTheme.bodyMedium)),
            TextButton(onPressed: () => replacing.value = true, child: Text(l10n.remoteFormReplaceToken)),
          ],
        ),
        const SizedBox(height: 20),
      ],
    ];

    final repoSection = <Widget>[
      TextField(
        key: const Key('gitea-search'),
        controller: search,
        decoration: InputDecoration(
          labelText: l10n.remoteFormRepository,
          hintText: l10n.giteaFormRepositoryHint,
        ),
        onChanged: controller.search,
      ),
      for (final r in controller.repos)
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          leading: ProjectInitial(name: r.name),
          title: Text(r.name),
          subtitle: Text(r.fullName),
          selected: controller.repo?.id == r.id,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          onTap: () => controller.selectRepo(r),
        ),
      Padding(
        padding: const EdgeInsets.only(left: 16, top: 4),
        child: Text(l10n.giteaFormPublicRepositoryHint, style: hint),
      ),
      // A repository the token cannot write to is refused on this step, so
      // the reason has to show here rather than on the folded token step.
      if (controller.connectError != null) ErrorLine(connectProblemText(l10n, controller.connectError!)),
      const SizedBox(height: 20),
    ];

    final locationSection = <Widget>[
      if (isEdit) ...[
        Text(l10n.remoteFormLocation, style: theme.textTheme.labelLarge),
        Text(existingSettings!.locationLine, style: theme.textTheme.bodyMedium?.copyWith(fontFamily: 'monospace')),
        Text(l10n.remoteFormChangeLocationHint, style: hint),
        if (existingSettings.certFingerprint != null || controller.certFingerprint != null) ...[
          const SizedBox(height: 12),
          Text(l10n.remoteFormTrustedCertificate, style: theme.textTheme.labelLarge),
          Text(controller.certFingerprint ?? existingSettings.certFingerprint!, style: const TextStyle(fontFamily: 'monospace')),
          TextButton(
            onPressed: storedToken.value == null || controller.busy
                ? null
                : () => controller.fetchCurrentCertificate(storedToken.value!),
            child: Text(l10n.remoteFormTrustAgain),
          ),
          if (!showTokenField && controller.connectError != null)
            ErrorLine(connectProblemText(l10n, controller.connectError!)),
        ],
      ] else ...[
        DropdownButtonFormField<String>(
          key: const Key('gitea-branch'),
          initialValue: controller.branch,
          decoration: InputDecoration(
            labelText: l10n.remoteFormBranch,
            helperText: controller.branchIsNew ? l10n.remoteFormBranchWillBeCreated : null,
          ),
          items: [for (final b in controller.branches) DropdownMenuItem(value: b, child: Text(b))],
          onChanged: (b) => b == null ? null : controller.selectBranch(b),
        ),
        const SizedBox(height: 20),
        TextField(
          key: const Key('gitea-folder'),
          controller: folder,
          focusNode: folderFocus,
          // The check result replaces the helper text, so it sits exactly
          // where the helper does and inherits its inset.
          decoration: InputDecoration(
            labelText: l10n.remoteFormFolder,
            helperText: controller.folderCheck == null ? l10n.remoteFormFolderHelper : null,
            helper: controller.folderCheck == null ? null : FolderStatus(controller.folderCheck!),
          ),
          onChanged: controller.updateFolder,
          onSubmitted: controller.setFolder,
          onTapOutside: (_) => controller.setFolder(folder.text),
        ),
        if (controller.connectError != null) ErrorLine(connectProblemText(l10n, controller.connectError!)),
      ],
      const SizedBox(height: 20),
      TextField(
        key: const Key('gitea-name'),
        controller: name,
        decoration: InputDecoration(labelText: l10n.vaultFormName, errorText: nameError.value),
        onChanged: (_) {
          nameTouched.value = true;
          nameError.value = null;
        },
      ),
    ];

    final submit = FilledButton(
      onPressed: canSubmit ? save : null,
      child: Text(isEdit ? l10n.commonSave : l10n.vaultFormCreateVault),
    );

    return Material(
      type: MaterialType.transparency,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: isEdit
            ? [
                ...serverSection,
                ...tokenSection,
                ...locationSection,
                const SizedBox(height: 24),
                Align(alignment: Alignment.centerRight, child: submit),
              ]
            : [
                WizardSteps(
                  labels: [
                    l10n.remoteFormStepToken,
                    l10n.remoteFormStepRepository,
                    l10n.remoteFormStepLocation,
                  ],
                  current: atToken ? 0 : (atProject ? 1 : 2),
                ),
                const SizedBox(height: 24),
                if (atToken) ...[
                  ...serverSection,
                  ...tokenSection,
                ] else
                  DoneLine('${serverLabel == null ? '' : '$serverLabel · '}$host · ${l10n.remoteFormTokenVerified}'),
                if (atProject)
                  ...repoSection
                else if (atTarget)
                  DoneLine(controller.repo!.fullName),
                if (atTarget) ...[
                  const SizedBox(height: 12),
                  ...locationSection,
                ],
                if (!atToken) ...[
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      // Not gated on busy: a click on Back first blurs the
                      // folder field, which starts a check and would
                      // disable the button before the click completes.
                      TextButton.icon(
                        onPressed: controller.back,
                        icon: const Icon(Icons.arrow_back_rounded, size: 18),
                        label: Text(l10n.remoteFormBack),
                      ),
                      const Spacer(),
                      if (atTarget) submit,
                    ],
                  ),
                ],
              ],
      ),
    );
  }
}

class _TokenHelp extends StatelessWidget {
  const _TokenHelp();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      title: Text(l10n.remoteFormTokenHelpTitle, style: theme.textTheme.bodyMedium),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            // Gitea 28 and both 1.20 releases say "Generate New Token" and
            // "Read and Write", Forgejo 16 "Generate new token" and "Read
            // and write", so neither label is quoted.
            l10n.giteaFormTokenHelp,
            style: theme.textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}
