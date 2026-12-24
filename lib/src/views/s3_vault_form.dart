import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../l10n/l10n.dart';
import '../components/connect_texts.dart';
import '../components/error_texts.dart';
import '../components/remote_vault_form_parts.dart';
import '../models/models.dart';
import '../providers/s3_connect_controller.dart';
import '../providers/vaults_provider.dart';
import '../sync/s3/s3_settings.dart';

/// Create or edit an S3 vault. One column: the connection fields and
/// Connect, then what the folder holds, the name and Create.
class S3VaultForm extends HookConsumerWidget {
  final Vault? existing;

  const S3VaultForm({super.key, this.existing});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    // Read once here: the async callbacks below run after an await, where
    // the context may no longer be looked up.
    final l10n = context.l10n;
    final existingSettings = switch (existing?.location) {
      RemoteVaultLocation(:final settings) => S3Settings.fromSettings(settings),
      _ => null,
    };
    final controller = useMemoized(
      () => S3ConnectController(
        apiFactory: ref.read(s3ApiFactoryProvider),
        existing: existingSettings,
      ),
      [existing?.id],
    );
    useEffect(() => controller.dispose, [controller]);
    useListenable(controller);

    final name = useTextEditingController(text: existing?.name ?? '');
    final endpoint = useTextEditingController(text: controller.endpoint);
    final region = useTextEditingController(text: controller.region);
    final bucket = useTextEditingController(text: controller.bucket);
    final folder = useTextEditingController(text: controller.folder);
    final keyId = useTextEditingController(
      text: existing == null ? '' : controller.accessKeyId,
    );
    final secret = useTextEditingController();
    final endpointFocus = useFocusNode();
    // Leaving the endpoint fills an empty region the endpoint names. Tab
    // and programmatic focus moves fire no onTapOutside, so this listens
    // to the focus itself.
    useEffect(() {
      void onFocus() {
        if (!endpointFocus.hasFocus && controller.prefillRegion()) {
          region.text = controller.region;
        }
      }

      endpointFocus.addListener(onFocus);
      return () => endpointFocus.removeListener(onFocus);
    }, [endpointFocus, controller]);
    // Connect may prefill the region too.
    useEffect(() {
      if (region.text.trim() != controller.region.trim()) {
        region.text = controller.region;
      }
      return null;
    }, [controller.region]);

    final nameError = useState<String?>(null);
    final saving = useState(false);
    final nameTouched = useState(existing != null);
    final storedSecret = useState<String?>(null);
    final secretLoaded = useState(false);
    final secretError = useState<String?>(null);
    final replacing = useState(false);
    useEffect(() {
      if (existing == null) return null;
      () async {
        try {
          final value = await ref
              .read(vaultSecretsProvider)
              .read(existing!.id, S3Settings.secretName);
          if (!context.mounted) return;
          storedSecret.value = value;
          secretLoaded.value = true;
        } catch (e) {
          if (!context.mounted) return;
          storedSecret.value = null;
          secretError.value = l10n.s3FormStoredKeyUnreadable(
            detail: errorText(l10n, e),
          );
          secretLoaded.value = true;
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
        final S3Settings settings;
        if (existing == null) {
          // The marker is written or adopted before anything is saved, so
          // a vault is never registered without one.
          final prepared = await controller.prepareCreate();
          if (prepared == null) return;
          settings = prepared;
        } else {
          settings = controller.editedSettings();
        }
        final id = existing?.id ?? const Uuid().v4();
        final secrets = ref.read(vaultSecretsProvider);
        final newSecret = existing == null || controller.keyReplaced
            ? controller.secret
            : null;
        // Secret first: a crash between the two leaves an orphan secret,
        // never a vault without its key.
        if (newSecret != null) {
          await secrets.write(id, S3Settings.secretName, newSecret);
        }
        final vault = Vault(
          id: id,
          name: trimmed,
          location: VaultLocation.remote(
            kind: S3Settings.kind,
            settings: settings.toSettings(),
            secretNames: const [S3Settings.secretName],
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
          SnackBar(
            content: Text(l10n.vaultFormSaveFailed(detail: errorText(l10n, e))),
          ),
        );
      } finally {
        if (context.mounted) saving.value = false;
      }
    }

    final isEdit = existing != null;
    final hint = theme.textTheme.bodySmall?.copyWith(
      color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
    );
    final showKeyFields =
        !isEdit ||
        replacing.value ||
        (secretLoaded.value && storedSecret.value == null);
    final keyRequired =
        isEdit &&
        (!secretLoaded.value || replacing.value || storedSecret.value == null);
    // On the edit form a Save landing while a Verify or "Trust again" is in
    // flight would store what the user is still waiting to see; on the
    // create form Create runs its own request and the button waits for it.
    final canSubmit =
        !saving.value &&
        !controller.busy &&
        (isEdit
            ? (!keyRequired || controller.keyReplaced)
            : controller.canSave);
    final error = controller.connectError;

    Widget field(
      String key,
      TextEditingController text,
      String label,
      ValueChanged<String> onChanged, {
      String? hintText,
      String? helperText,
      FocusNode? focusNode,
      TextInputType? keyboardType,
    }) => TextField(
      key: Key(key),
      controller: text,
      focusNode: focusNode,
      keyboardType: keyboardType,
      autocorrect: false,
      enableSuggestions: false,
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        helperText: helperText,
      ),
      onChanged: onChanged,
    );

    final locationSection = isEdit
        ? <Widget>[
            Text(l10n.remoteFormLocation, style: theme.textTheme.labelLarge),
            Text(
              existingSettings!.locationLine,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontFamily: 'monospace',
              ),
            ),
            Text(
              l10n.s3FormLocationDetail(
                region: existingSettings.region,
                addressing: existingSettings.addressing.name,
              ),
              style: theme.textTheme.bodyMedium,
            ),
            Text(l10n.s3FormChangeLocationHint, style: hint),
            if (existingSettings.certFingerprint != null ||
                controller.certFingerprint != null) ...[
              const SizedBox(height: 12),
              Text(
                l10n.remoteFormTrustedCertificate,
                style: theme.textTheme.labelLarge,
              ),
              Text(
                controller.certFingerprint ?? existingSettings.certFingerprint!,
                style: const TextStyle(fontFamily: 'monospace'),
              ),
              TextButton(
                onPressed: storedSecret.value == null || controller.busy
                    ? null
                    : () => controller.fetchCurrentCertificate(
                        storedSecret.value!,
                      ),
                child: Text(l10n.remoteFormTrustAgain),
              ),
              if (!showKeyFields && error != null)
                ErrorLine(connectProblemText(l10n, error)),
            ],
            const SizedBox(height: 20),
          ]
        : <Widget>[
            field(
              's3-endpoint',
              endpoint,
              l10n.s3FormEndpoint,
              controller.setEndpoint,
              hintText: 'https://s3.eu-central-1.amazonaws.com',
              helperText: l10n.remoteFormHttpAllowed,
              focusNode: endpointFocus,
              keyboardType: TextInputType.url,
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: field(
                    's3-region',
                    region,
                    l10n.s3FormRegion,
                    controller.setRegion,
                    hintText: 'eu-central-1',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<S3Addressing>(
                    // Keyed by the value: the endpoint moves the addressing
                    // until the user picks one, and the field must show it.
                    key: ValueKey(('s3-addressing', controller.addressing)),
                    initialValue: controller.addressing,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: l10n.s3FormAddressing,
                    ),
                    items: [
                      DropdownMenuItem(
                        value: S3Addressing.path,
                        child: Text(
                          l10n.s3FormAddressingPath,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      DropdownMenuItem(
                        value: S3Addressing.virtualHost,
                        child: Text(
                          l10n.s3FormAddressingVirtualHost,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                    onChanged: (value) =>
                        value == null ? null : controller.setAddressing(value),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: field(
                    's3-bucket',
                    bucket,
                    l10n.s3FormBucket,
                    controller.setBucket,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: field(
                    's3-folder',
                    folder,
                    l10n.remoteFormFolder,
                    controller.setFolder,
                    helperText: l10n.s3FormFolderHelper,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ];

    final keySection = <Widget>[
      if (showKeyFields) ...[
        if (secretError.value != null) ErrorLine(secretError.value!),
        field(
          's3-access-key-id',
          keyId,
          l10n.s3FormAccessKeyId,
          controller.setAccessKeyId,
        ),
        const SizedBox(height: 16),
        TokenField(
          controller: secret,
          busy: controller.busy,
          fieldKey: const Key('s3-secret'),
          label: l10n.s3FormSecretAccessKey,
          onConnect: () => isEdit
              ? controller.verifyReplacementKey(secret.text.trim())
              : controller.connect(secret.text.trim()),
        ),
        if (!isEdit) const _S3Help(),
        if (error != null) ErrorLine(connectProblemText(l10n, error)),
        if (controller.connected)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              l10n.remoteFormConnected,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.primary,
              ),
            ),
          ),
        const SizedBox(height: 20),
      ] else if (isEdit && secretLoaded.value) ...[
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.s3FormKeyStored,
                style: theme.textTheme.bodyMedium,
              ),
            ),
            TextButton(
              onPressed: () => replacing.value = true,
              child: Text(l10n.s3FormReplaceKey),
            ),
          ],
        ),
        const SizedBox(height: 20),
      ],
    ];

    final check = controller.folderCheck;
    final connectedSection = <Widget>[
      if (!isEdit && controller.connected) ...[
        if (check != null) FolderStatus(check),
        if (controller.otherFileCount > 0)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              l10n.s3FormOtherFiles(count: controller.otherFileCount),
              style: hint,
            ),
          ),
        if (!controller.conditionsHonoured)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(l10n.s3ConditionsUnchecked, style: hint),
          ),
        const SizedBox(height: 20),
      ],
      if (isEdit || controller.connected)
        TextField(
          key: const Key('s3-name'),
          controller: name,
          decoration: InputDecoration(
            labelText: l10n.vaultFormName,
            errorText: nameError.value,
          ),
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
        children: [
          ...locationSection,
          ...keySection,
          ...connectedSection,
          if (isEdit || controller.connected) ...[
            const SizedBox(height: 24),
            Align(alignment: Alignment.centerRight, child: submit),
          ],
        ],
      ),
    );
  }
}

class _S3Help extends StatelessWidget {
  const _S3Help();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall;
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(bottom: 12),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      title: Text(l10n.s3FormHelpTitle, style: theme.textTheme.bodyMedium),
      children: [
        for (final paragraph in [
          l10n.s3FormHelpAws,
          l10n.s3FormHelpR2,
          l10n.s3FormHelpB2,
          l10n.s3FormHelpSelfHosted,
          l10n.s3FormHelpLifecycle,
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(paragraph, style: style),
          ),
      ],
    );
  }
}
