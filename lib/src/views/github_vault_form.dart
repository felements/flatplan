import 'dart:async';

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
import '../providers/github_connect_controller.dart';
import '../providers/link_opener.dart';
import '../providers/remote_connect.dart';
import '../providers/vaults_provider.dart';
import '../sync/github/github_settings.dart';
import 'project_initial.dart';

/// Create or edit a GitHub vault. One scrolling column that reveals each step
/// as the previous one succeeds; nothing needs a wide screen. github.com is
/// the only host, so there is no server step and no certificate to trust.
class GitHubVaultForm extends HookConsumerWidget {
  final Vault? existing;

  const GitHubVaultForm({super.key, this.existing});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    // Read once here: the async callbacks below run after an await, where
    // the context may no longer be looked up.
    final l10n = context.l10n;
    final storedSettings = switch (existing?.location) {
      RemoteVaultLocation(:final settings) => settings,
      _ => null,
    };
    final existingSettings = storedSettings == null ? null : GitHubSettings.fromSettings(storedSettings);
    final controller = useMemoized(
      () => GitHubConnectController(apiFactory: ref.read(gitHubApiFactoryProvider), existing: existingSettings),
      [existing?.id],
    );
    useEffect(() => controller.dispose, [controller]);
    useListenable(controller);

    final name = useTextEditingController(text: existing?.name ?? '');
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
          final value = await ref.read(vaultSecretsProvider).read(existing!.id, GitHubSettings.secretName);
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
          await secrets.write(id, GitHubSettings.secretName, newToken);
        }
        // The controller does not carry the stored expiry, so an edit never
        // saves its settings. Without a new token the stored map stays
        // exactly as it was; with one, only the expiry changes, and a token
        // that never expires removes the stored date.
        final Map<String, dynamic> settings;
        if (existing == null) {
          settings = controller.toSettings().toSettings();
        } else if (newToken == null) {
          settings = storedSettings!;
        } else {
          settings = existingSettings!.withTokenExpiry(controller.tokenExpiresAt).toSettings();
        }
        final vault = Vault(
          id: id,
          name: trimmed,
          location: VaultLocation.remote(
            kind: GitHubSettings.kind,
            settings: settings,
            secretNames: const [GitHubSettings.secretName],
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
        final message = l10n.vaultFormSaveFailed(detail: errorText(l10n, e));
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      } finally {
        if (context.mounted) saving.value = false;
      }
    }

    final isEdit = existing != null;
    final hint = theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7));
    final showTokenField = !isEdit || replacing.value || (tokenLoaded.value && storedToken.value == null);
    final tokenRequired = isEdit && (!tokenLoaded.value || replacing.value || storedToken.value == null);
    // `!controller.busy` matters on the edit form: a Save landing while a
    // replacement token is still being verified would store the old
    // settings and lose the answer the user is waiting for. In create mode
    // gating on busy would swallow the first click on "Create vault": the
    // folder field's onTapOutside starts a folder check on pointer-down,
    // flipping busy true before pointer-up disables the button.
    final canSubmit =
        !saving.value &&
        (isEdit ? (!controller.busy && (!tokenRequired || controller.token != null)) : controller.canSave);

    final atToken = controller.step.index <= ConnectStep.token.index;
    final atProject = controller.step == ConnectStep.project;
    final atTarget = controller.step == ConnectStep.target;

    // The create flow is a wizard: one step's fields at a time, every
    // earlier step folded into one summary line. The edit form keeps
    // everything visible, because nothing there is sequential.
    final tokenSection = <Widget>[
      if (showTokenField) ...[
        if (secretError.value != null) ErrorLine(secretError.value!),
        TokenField(
          controller: token,
          busy: controller.busy,
          fieldKey: const Key('github-token'),
          label: 'Fine-grained personal access token',
          onConnect: () =>
              isEdit ? controller.verifyReplacementToken(token.text.trim()) : controller.connect(token.text.trim()),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            key: const Key('github-create-token'),
            onPressed: () => unawaited(ref.read(linkOpenerProvider)(GitHubSettings.tokenFormUrl(DateTime.now()))),
            icon: const Icon(Icons.open_in_new_rounded, size: 18),
            label: Text(l10n.githubFormCreateToken),
          ),
        ),
        const _TokenHelp(),
        if (controller.connectError != null) ErrorLine(connectProblemText(l10n, controller.connectError!)),
        if (controller.token != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              l10n.githubFormConnected,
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
        key: const Key('github-search'),
        controller: search,
        decoration: InputDecoration(labelText: l10n.remoteFormRepository, hintText: l10n.githubFormRepositoryHint),
        onChanged: controller.filter,
      ),
      for (final r in controller.visibleRepos)
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          leading: ProjectInitial(name: r.name),
          title: Text(r.name),
          subtitle: Text(r.fullName),
          selected: controller.repo?.id == r.id,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          onTap: () => controller.selectRepo(r),
        ),
      if (controller.listHint != null)
        Padding(
          padding: const EdgeInsets.only(left: 16, top: 4),
          child: Text(gitHubListHintText(l10n, controller.listHint!), style: hint),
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
      ] else ...[
        DropdownButtonFormField<String>(
          key: const Key('github-branch'),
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
          key: const Key('github-folder'),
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
        key: const Key('github-name'),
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
                ...tokenSection,
                ...locationSection,
                const SizedBox(height: 24),
                Align(alignment: Alignment.centerRight, child: submit),
              ]
            : [
                WizardSteps(
                  labels: [l10n.remoteFormStepToken, l10n.remoteFormStepRepository, l10n.remoteFormStepLocation],
                  current: atToken ? 0 : (atProject ? 1 : 2),
                ),
                const SizedBox(height: 24),
                if (atToken) ...tokenSection else DoneLine(l10n.githubFormConnected),
                if (atProject) ...repoSection else if (atTarget) DoneLine(controller.repo!.fullName),
                if (atTarget) ...[const SizedBox(height: 12), ...locationSection],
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
      title: Text(l10n.githubFormTokenHelpTitle, style: theme.textTheme.bodyMedium),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(l10n.githubFormTokenHelp, style: theme.textTheme.bodySmall),
        ),
      ],
    );
  }
}
