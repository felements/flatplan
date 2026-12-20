import 'package:flatplan/l10n/formats.dart';
import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/providers/open_vault_provider.dart';
import 'package:flatplan/src/providers/vaults_provider.dart';
import 'package:flatplan/src/storage/vault_access_problem.dart';
import 'package:flatplan/src/storage/vault_resolver.dart';
import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flatplan/src/sync/conflict_policy.dart';
import 'package:flatplan/src/sync/sync_engine.dart';
import 'package:flatplan/src/sync/sync_journal.dart';
import 'package:flatplan/src/sync/sync_problem.dart';
import 'package:flatplan/src/sync/sync_scheduler.dart';
import 'package:flatplan/src/sync/sync_status.dart';
import 'package:flatplan/src/views/vault_kinds.dart';
import 'package:flatplan/src/views/vault_list_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'helpers/localized_app.dart';
import 'support/fake_vaults.dart';
import 'sync/in_memory_remote_store.dart';

void main() {
  setUpAll(initializeDateFormatting);

  final formats = AppFormats('en');
  final created = DateTime.utc(2026, 1, 1);
  final home = Vault(
    id: 'home',
    name: 'Home',
    location: const VaultLocation.local(path: '/Users/me/budget'),
    createdAt: created,
  );
  final future = Vault(
    id: 'f',
    name: 'Future',
    location: const VaultLocation.remote(kind: 'teleport'),
    createdAt: created,
  );

  late FakeVaults fakeVaults;

  Widget app(
    List<Vault> vaults, {
    VaultAccessProblem? accessError,
    SyncStatus? status,
  }) {
    fakeVaults = FakeVaults(
      VaultRegistry(lastSelectedVaultId: vaults.first.id, vaults: vaults),
    );
    return ProviderScope(
      overrides: [
        vaultsProvider.overrideWith(() => fakeVaults),
        openVaultProvider.overrideWith(
          (ref) async => OpenVault(
            vault: vaults.first,
            workspace: accessError == null ? MemoryWorkspace() : null,
            accessError: accessError,
          ),
        ),
        currentSyncStatusProvider.overrideWith(() => _FixedStatus(status)),
      ],
      child: localizedApp(const VaultListView()),
    );
  }

  test('vaultKindFor describes local, and unknown remote kinds', () {
    expect(vaultKindFor(home).label(enL10n), 'Local folder');
    expect(vaultKindFor(home).locationLine(home, enL10n), '/Users/me/budget');
    expect(vaultKindFor(future).label(enL10n), 'Unsupported (teleport)');
    expect(
      vaultKindFor(future).locationLine(future, enL10n),
      'This vault type is not supported in this version.',
    );
  });

  test('the brand labels stay as written', () {
    expect(gitLabVaultKind.label(enL10n), 'GitLab');
    expect(giteaVaultKind.label(enL10n), 'Gitea / Forgejo');
    expect(gitHubVaultKind.label(enL10n), 'GitHub');
  });

  Vault gitLab(String? expiresAt) => Vault(
    id: 'g',
    name: 'Budget',
    location: VaultLocation.remote(
      kind: 'gitlab',
      settings: {
        'base_url': 'https://gitlab.com',
        'project_id': 1,
        'project_path': 'me/budget',
        'branch': 'main',
        'folder': '',
        'token_expires_at': ?expiresAt,
      },
      secretNames: const ['token'],
    ),
    createdAt: created,
  );

  test('the GitLab kind reports the token expiry as a notice', () {
    final now = DateTime(2026, 9, 17, 10);
    VaultNotice? notice(String? at) =>
        gitLabVaultKind.notice(gitLab(at), now, enL10n, formats);

    expect(notice(null), isNull);
    expect(notice('2026-09-22'), const VaultNotice('Token expires in 5 days', urgent: true));
    expect(notice('2026-09-18'), const VaultNotice('Token expires tomorrow', urgent: true));
    expect(notice('2026-09-17'), const VaultNotice('Token expires today', urgent: true));
    expect(notice('2026-09-01'), const VaultNotice('Token expired on Sep 1, 2026', urgent: true));
    expect(notice('2027-03-01'), const VaultNotice('Token expires on Mar 1, 2027', urgent: false));
    expect(localVaultKind.notice(home, now, enL10n, formats), isNull);
  });

  Vault gitHub(String? expiresAt) => Vault(
    id: 'h',
    name: 'Budget',
    location: VaultLocation.remote(
      kind: 'github',
      settings: {
        'owner': 'alice',
        'repo': 'budget',
        'repo_id': 42,
        'branch': 'main',
        'folder': '',
        'token_expires_at': ?expiresAt,
      },
      secretNames: const ['token'],
    ),
    createdAt: created,
  );

  test('the GitHub kind reports the token expiry as a notice', () {
    final now = DateTime(2026, 9, 17, 10);
    VaultNotice? notice(String? at) =>
        gitHubVaultKind.notice(gitHub(at), now, enL10n, formats);

    expect(notice(null), isNull);
    expect(notice('2026-09-22'), const VaultNotice('Token expires in 5 days', urgent: true));
    expect(notice('2026-09-18'), const VaultNotice('Token expires tomorrow', urgent: true));
    expect(notice('2026-09-17'), const VaultNotice('Token expires today', urgent: true));
    expect(notice('2026-09-01'), const VaultNotice('Token expired on Sep 1, 2026', urgent: true));
    expect(notice('2027-03-01'), const VaultNotice('Token expires on Mar 1, 2027', urgent: false));
    expect(vaultKindFor(gitHub(null)), same(gitHubVaultKind));
  });

  test('the token expiry notice names the day through the app formats', () {
    // Fix 3: "Aug 1, 2026" (AppFormats.fullDate), not the stored "2026-08-01".
    final now = DateTime(2026, 8, 20, 10);
    VaultNotice? notice(String at, {AppFormats? withFormats}) =>
        gitLabVaultKind.notice(
          gitLab(at),
          now,
          enL10n,
          withFormats ?? formats,
        );

    expect(
      notice('2026-08-01'),
      const VaultNotice('Token expired on Aug 1, 2026', urgent: true),
    );
    expect(
      notice('2026-08-19'),
      const VaultNotice('Token expired on Aug 19, 2026', urgent: true),
    );
    expect(
      notice('2026-08-20'),
      const VaultNotice('Token expires today', urgent: true),
    );
    expect(
      notice('2026-08-21'),
      const VaultNotice('Token expires tomorrow', urgent: true),
    );
    expect(
      notice('2026-09-01'),
      const VaultNotice('Token expires in 12 days', urgent: true),
    );
    // The last day that counts as urgent, and the first that does not.
    expect(
      notice('2026-09-03'),
      const VaultNotice('Token expires in 14 days', urgent: true),
    );
    expect(
      notice('2026-09-04'),
      const VaultNotice('Token expires on Sep 4, 2026', urgent: false),
    );
    expect(
      notice('2026-09-19'),
      const VaultNotice('Token expires on Sep 19, 2026', urgent: false),
    );
    // A full timestamp names the same day.
    expect(
      notice('2026-09-19T23:59:00Z'),
      const VaultNotice('Token expires on Sep 19, 2026', urgent: false),
    );
    // Another language's date order comes through the formats it is given.
    expect(
      notice('2026-08-01', withFormats: AppFormats('de'))?.text,
      'Token expired on 1. Aug. 2026',
    );
  });

  test('the token expiry plural has a branch for one day', () {
    // English never shows it (one day is "tomorrow"), but a language that
    // inflects its plural needs it, with the number in both branches.
    expect(enL10n.vaultKindTokenExpiresInDays(days: 1), 'Token expires in 1 day');
    expect(enL10n.vaultKindTokenExpiresInDays(days: 12), 'Token expires in 12 days');
  });

  testWidgets('shows the token expiry notice on a GitLab vault card', (tester) async {
    await tester.pumpWidget(app([home, gitLab(DateTime.now().add(const Duration(days: 5)).toIso8601String().substring(0, 10))]));
    await tester.pumpAndSettle();

    expect(find.text('Token expires in 5 days'), findsOneWidget);
  });

  testWidgets('a token expiry date on a vault card follows the app formats', (
    tester,
  ) async {
    // Fix 3: the card shows the date as the app writes dates ("Feb 3, 2020"),
    // not as the stored ISO form ("2020-02-03").
    await tester.pumpWidget(app([home, gitLab('2020-02-03')]));
    await tester.pumpAndSettle();

    expect(find.text('Token expired on Feb 3, 2020'), findsOneWidget);
    expect(find.textContaining('2020-02-03'), findsNothing);
  });

  testWidgets('a distant token expiry reads as a plain notice', (tester) async {
    await tester.pumpWidget(app([home, gitLab('2099-12-24')]));
    await tester.pumpAndSettle();

    expect(find.text('Token expires on Dec 24, 2099'), findsOneWidget);
  });

  testWidgets('a remote vault shows its sync status, with the problem in words', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        [gitLab(null), home],
        status: const SyncStatus(
          state: SyncState.error,
          dirtyCount: 0,
          lastProblem: RemoteBranchMissing(
            branch: 'main',
            repository: 'me/budget',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text("Sync failed: Branch 'main' was not found in me/budget."),
      findsOneWidget,
    );
  });

  testWidgets('a local vault shows no sync status', (tester) async {
    await tester.pumpWidget(
      app(
        [home, gitLab(null)],
        status: const SyncStatus(state: SyncState.error, dirtyCount: 0),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Sync failed'), findsNothing);
  });

  testWidgets('lists vaults with location, current chip and kind', (tester) async {
    await tester.pumpWidget(app([home, future]));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('/Users/me/budget'), findsOneWidget);
    expect(find.text('Current'), findsOneWidget);
    expect(find.text('Future'), findsOneWidget);
    expect(find.textContaining('not supported'), findsOneWidget);
    expect(find.text('New vault'), findsOneWidget);
  });

  testWidgets('the list, its card actions and its menu read as before', (
    tester,
  ) async {
    final remote = InMemoryRemoteStore();
    final journal = SyncJournal();
    final scheduler = SyncScheduler(
      engine: SyncEngine(
        mirror: MemoryWorkspace(),
        remote: remote,
        journal: journal,
        policy: periodConflictPolicy,
      ),
      onStatus: (_) {},
      idleDelay: const Duration(hours: 1),
    );
    addTearDown(scheduler.dispose);
    final vault = gitLab(null);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          vaultsProvider.overrideWith(
            () => FakeVaults(
              VaultRegistry(
                lastSelectedVaultId: vault.id,
                vaults: [vault, home],
              ),
            ),
          ),
          openVaultProvider.overrideWith(
            (ref) async => OpenVault(
              vault: vault,
              workspace: MemoryWorkspace(),
              scheduler: scheduler,
            ),
          ),
        ],
        child: localizedApp(const VaultListView()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Vaults'), findsOneWidget);
    expect(find.text('New vault'), findsOneWidget);
    expect(find.text('Current'), findsOneWidget);
    expect(find.text('Sync now'), findsOneWidget);
    expect(find.text('GitLab · me/budget'), findsOneWidget);
    expect(find.text('The last vault cannot be removed.'), findsNothing);

    await tester.tap(find.byIcon(Icons.more_vert_rounded).first);
    await tester.pumpAndSettle();
    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Remove'), findsOneWidget);
  });

  testWidgets('shows a needs-attention chip when the current vault cannot open',
      (tester) async {
    await tester.pumpWidget(app([home, future], accessError: const VaultOpenFailed()));
    await tester.pumpAndSettle();

    expect(find.text('Needs attention'), findsOneWidget);
  });

  testWidgets('remove asks for confirmation and forgets the vault', (tester) async {
    await tester.pumpWidget(app([home, future]));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.more_vert_rounded).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();

    expect(find.text('Remove "Future"?'), findsOneWidget);
    expect(
      find.text('FlatPlan will forget this vault. Your files are not deleted.'),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
    await tester.pumpAndSettle();

    expect(fakeVaults.removed, ['f']);
  });

  testWidgets('the last vault cannot be removed', (tester) async {
    await tester.pumpWidget(app([home]));
    await tester.pumpAndSettle();

    expect(find.text('The last vault cannot be removed.'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.more_vert_rounded));
    await tester.pumpAndSettle();

    final item = tester.widget<PopupMenuItem<String>>(
      find.widgetWithText(PopupMenuItem<String>, 'Remove'),
    );
    expect(item.enabled, isFalse);
  });

  testWidgets('shows an error snack bar when remove fails', (tester) async {
    final throwingVaults = _ThrowingVaults(
      VaultRegistry(lastSelectedVaultId: home.id, vaults: [home, future]),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          vaultsProvider.overrideWith(() => throwingVaults),
          openVaultProvider.overrideWith(
            (ref) async =>
                OpenVault(vault: home, workspace: MemoryWorkspace()),
          ),
        ],
        child: localizedApp(const VaultListView()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.more_vert_rounded).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
    await tester.pumpAndSettle();

    expect(
      find.text('Could not remove "Future": Bad state: disk is read-only'),
      findsOneWidget,
    );
  });

  testWidgets('the refusal to remove the last vault is named in full', (
    tester,
  ) async {
    final refusing = _RefusingVaults(
      VaultRegistry(lastSelectedVaultId: home.id, vaults: [home, future]),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          vaultsProvider.overrideWith(() => refusing),
          openVaultProvider.overrideWith(
            (ref) async => OpenVault(vault: home, workspace: MemoryWorkspace()),
          ),
        ],
        child: localizedApp(const VaultListView()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.more_vert_rounded).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
    await tester.pumpAndSettle();

    // No "Bad state: " in front of the reason: the error is named, not printed.
    expect(
      find.text('Could not remove "Future": The last vault cannot be removed.'),
      findsOneWidget,
    );
  });
}

class _RefusingVaults extends FakeVaults {
  _RefusingVaults(super.registry);

  @override
  Future<void> remove(String id) async => throw const LastVaultNotRemovable();
}

class _ThrowingVaults extends FakeVaults {
  _ThrowingVaults(super.registry);

  @override
  Future<void> remove(String id) async =>
      throw StateError('disk is read-only');
}

/// A sync status that stays as given, whatever the open vault does.
class _FixedStatus extends CurrentSyncStatus {
  _FixedStatus(this.fixed);
  final SyncStatus? fixed;

  @override
  SyncStatus? build() => fixed;
}
