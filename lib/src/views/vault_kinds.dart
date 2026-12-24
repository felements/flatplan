import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../models/models.dart';
import '../sync/git_host/token_expiry.dart';
import '../sync/gitea/gitea_settings.dart';
import '../sync/github/github_settings.dart';
import '../sync/gitlab/gitlab_settings.dart';
import '../sync/s3/s3_settings.dart';
import '../sync/webdav/webdav_settings.dart';
import 'gitea_vault_form.dart';
import 'github_vault_form.dart';
import 'gitlab_vault_form.dart';
import 's3_vault_form.dart';
import 'vault_form_view.dart';
import 'webdav_vault_form.dart';

/// A short line the vault list shows under a vault, such as a token that
/// is about to expire. [urgent] draws it in the error colour.
class VaultNotice {
  final String text;
  final bool urgent;

  const VaultNotice(this.text, {required this.urgent});

  @override
  bool operator ==(Object other) =>
      other is VaultNotice && other.text == text && other.urgent == urgent;

  @override
  int get hashCode => Object.hash(text, urgent);

  @override
  String toString() => 'VaultNotice($text, urgent: $urgent)';
}

/// How the UI presents one kind of vault. A provider spec adds one of
/// these (and a form) and nothing else in the UI changes.
class VaultKindDescriptor {
  /// `local`, or a remote kind such as `gitlab`.
  final String kind;

  /// The kind's name in the language of `l10n`. A provider's brand name
  /// ("GitLab", "GitHub", "Gitea / Forgejo") is the same in every language.
  final String Function(AppLocalizations l10n) label;
  final IconData icon;

  /// One line describing where a vault of this kind lives.
  final String Function(Vault vault, AppLocalizations l10n) locationLine;

  /// Builds the form for creating or editing a vault of this kind. `null`
  /// existing means a new vault.
  final Widget Function(BuildContext context, Vault? existing) buildForm;

  /// Something the user should know about this vault right now, or null.
  /// Read `l10n` and `formats` from the context in `build`, then pass them in.
  final VaultNotice? Function(
    Vault vault,
    DateTime now,
    AppLocalizations l10n,
    AppFormats formats,
  )
  notice;

  const VaultKindDescriptor({
    required this.kind,
    required this.label,
    required this.icon,
    required this.locationLine,
    required this.buildForm,
    this.notice = _noNotice,
  });
}

VaultNotice? _noNotice(
  Vault vault,
  DateTime now,
  AppLocalizations l10n,
  AppFormats formats,
) => null;

String _localLabel(AppLocalizations l10n) => l10n.vaultKindLocal;

String _localPath(Vault vault, AppLocalizations l10n) =>
    switch (vault.location) {
      LocalVaultLocation(:final path) => path,
      RemoteVaultLocation() => '',
    };

const localVaultKind = VaultKindDescriptor(
  kind: 'local',
  label: _localLabel,
  icon: Icons.folder_rounded,
  locationLine: _localPath,
  buildForm: _localForm,
);

// Keyed by vault id so the form remounts (rather than keeping stale hook
// state) when `existing` changes identity, such as once the vault registry
// finishes its initial async load.
Widget _localForm(BuildContext context, Vault? existing) =>
    LocalVaultForm(key: ValueKey(existing?.id), existing: existing);

String _gitLabLabel(AppLocalizations l10n) => 'GitLab';

String _gitLabLocation(Vault vault, AppLocalizations l10n) =>
    switch (vault.location) {
      RemoteVaultLocation(:final settings) => GitLabSettings.fromSettings(
        settings,
      ).locationLine,
      LocalVaultLocation() => '',
    };

Widget _gitLabForm(BuildContext context, Vault? existing) =>
    GitLabVaultForm(key: ValueKey(existing?.id), existing: existing);

/// Warns about the token's expiry: urgent within two weeks or once past,
/// informational otherwise, nothing when the expiry is unknown. Any provider
/// that keeps `token_expires_at` in its settings points its kind at this.
/// The day is written by [formats], as the app writes every date.
VaultNotice? tokenExpiryNotice(
  Vault vault,
  DateTime now,
  AppLocalizations l10n,
  AppFormats formats,
) {
  if (vault.location case RemoteVaultLocation(:final settings)) {
    final expiresAt = parseTokenExpiry(settings['token_expires_at']);
    if (expiresAt == null) return null;
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(expiresAt.year, expiresAt.month, expiresAt.day);
    final days = day.difference(today).inDays;
    final date = formats.fullDate().format(day);
    if (days < 0) {
      return VaultNotice(l10n.vaultKindTokenExpired(date: date), urgent: true);
    }
    if (days == 0) {
      return VaultNotice(l10n.vaultKindTokenExpiresToday, urgent: true);
    }
    if (days == 1) {
      return VaultNotice(l10n.vaultKindTokenExpiresTomorrow, urgent: true);
    }
    if (days <= 14) {
      return VaultNotice(
        l10n.vaultKindTokenExpiresInDays(days: days),
        urgent: true,
      );
    }
    return VaultNotice(l10n.vaultKindTokenExpiresOn(date: date), urgent: false);
  }
  return null;
}

const gitLabVaultKind = VaultKindDescriptor(
  kind: GitLabSettings.kind,
  label: _gitLabLabel,
  icon: Icons.cloud_rounded,
  locationLine: _gitLabLocation,
  buildForm: _gitLabForm,
  notice: tokenExpiryNotice,
);

String _giteaLabel(AppLocalizations l10n) => 'Gitea / Forgejo';

String _giteaLocation(Vault vault, AppLocalizations l10n) =>
    switch (vault.location) {
      RemoteVaultLocation(:final settings) => GiteaSettings.fromSettings(
        settings,
      ).locationLine,
      LocalVaultLocation() => '',
    };

Widget _giteaForm(BuildContext context, Vault? existing) =>
    GiteaVaultForm(key: ValueKey(existing?.id), existing: existing);

const giteaVaultKind = VaultKindDescriptor(
  kind: GiteaSettings.kind,
  label: _giteaLabel,
  icon: Icons.dns_rounded,
  locationLine: _giteaLocation,
  buildForm: _giteaForm,
);

String _gitHubLabel(AppLocalizations l10n) => 'GitHub';

String _gitHubLocation(Vault vault, AppLocalizations l10n) =>
    switch (vault.location) {
      RemoteVaultLocation(:final settings) => GitHubSettings.fromSettings(
        settings,
      ).locationLine,
      LocalVaultLocation() => '',
    };

Widget _gitHubForm(BuildContext context, Vault? existing) =>
    GitHubVaultForm(key: ValueKey(existing?.id), existing: existing);

const gitHubVaultKind = VaultKindDescriptor(
  kind: GitHubSettings.kind,
  label: _gitHubLabel,
  icon: Icons.hub_rounded,
  locationLine: _gitHubLocation,
  buildForm: _gitHubForm,
  notice: tokenExpiryNotice,
);

String _s3Label(AppLocalizations l10n) => l10n.vaultKindS3;

String _s3Location(Vault vault, AppLocalizations l10n) =>
    switch (vault.location) {
      RemoteVaultLocation(:final settings) => S3Settings.fromSettings(
        settings,
      ).locationLine,
      LocalVaultLocation() => '',
    };

Widget _s3Form(BuildContext context, Vault? existing) =>
    S3VaultForm(key: ValueKey(existing?.id), existing: existing);

/// While the server does not check a condition, two devices saving the
/// same file at the same moment can overwrite each other: the vault list
/// says so under the vault.
VaultNotice? _s3Notice(
  Vault vault,
  DateTime now,
  AppLocalizations l10n,
  AppFormats formats,
) {
  if (vault.location case RemoteVaultLocation(:final settings)) {
    if (!S3Settings.fromSettings(settings).allConditionsHonoured) {
      return VaultNotice(l10n.s3ConditionsUnchecked, urgent: false);
    }
  }
  return null;
}

const s3VaultKind = VaultKindDescriptor(
  kind: S3Settings.kind,
  label: _s3Label,
  icon: Icons.all_inbox_rounded,
  locationLine: _s3Location,
  buildForm: _s3Form,
  notice: _s3Notice,
);

String _webDavLabel(AppLocalizations l10n) => 'WebDAV / Nextcloud';

String _webDavLocation(Vault vault, AppLocalizations l10n) =>
    switch (vault.location) {
      RemoteVaultLocation(:final settings) => WebDavSettings.fromSettings(
        settings,
      ).locationLine,
      LocalVaultLocation() => '',
    };

Widget _webDavForm(BuildContext context, Vault? existing) =>
    WebDavVaultForm(key: ValueKey(existing?.id), existing: existing);

const webDavVaultKind = VaultKindDescriptor(
  kind: WebDavSettings.kind,
  label: _webDavLabel,
  icon: Icons.cloud_sync_rounded,
  locationLine: _webDavLocation,
  buildForm: _webDavForm,
);

/// A remote kind this build does not know.
VaultKindDescriptor unsupportedVaultKind(String kind) => VaultKindDescriptor(
  kind: kind,
  label: (l10n) => l10n.vaultKindUnsupported(kind: kind),
  icon: Icons.cloud_off_rounded,
  locationLine: (_, l10n) => l10n.vaultAccessKindUnsupported,
  buildForm: (context, existing) => const UnsupportedVaultNotice(),
);

/// Kinds a user can create. Providers append to this list.
List<VaultKindDescriptor> get vaultKinds => const [
  localVaultKind,
  gitLabVaultKind,
  giteaVaultKind,
  gitHubVaultKind,
  s3VaultKind,
  webDavVaultKind,
];

VaultKindDescriptor vaultKindFor(Vault vault) => switch (vault.location) {
  LocalVaultLocation() => localVaultKind,
  RemoteVaultLocation(:final kind) =>
    vaultKinds.where((d) => d.kind == kind).firstOrNull ??
        unsupportedVaultKind(kind),
};
