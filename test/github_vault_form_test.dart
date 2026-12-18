import 'package:flatplan/l10n/formats.dart';
import 'package:flatplan/src/components/wizard_steps.dart';
import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/providers/github_connect_controller.dart';
import 'package:flatplan/src/providers/link_opener.dart';
import 'package:flatplan/src/providers/vaults_provider.dart';
import 'package:flatplan/src/storage/vault_secrets.dart';
import 'package:flatplan/src/sync/git_host/token_expiry.dart';
import 'package:flatplan/src/sync/github/github_api.dart';
import 'package:flatplan/src/views/github_vault_form.dart';
import 'package:flatplan/src/views/project_initial.dart';
import 'package:flatplan/src/views/vault_kinds.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/localized_app.dart';
import 'support/fake_vaults.dart';
import 'sync/github/fake_github.dart';

/// A [VaultSecrets] whose [read] always fails, to prove the form surfaces
/// the failure instead of hanging on a blank token section forever.
class _ThrowingVaultSecrets implements VaultSecrets {
  @override
  Future<String?> read(String vaultId, String name) => throw StateError('keychain locked');

  @override
  Future<void> write(String vaultId, String name, String value) async {}

  @override
  Future<void> deleteAll(String vaultId, List<String> names) async {}
}

/// A registry that refuses to add a vault, to prove what is already saved
/// when the registry write fails.
class _FailingVaults extends FakeVaults {
  _FailingVaults(super.registry);

  @override
  Future<void> add(Vault vault) => throw StateError('registry on a read-only disk');
}

void main() {
  late FakeGitHub gitHub;
  late FakeVaults fakeVaults;
  late MemoryVaultSecrets secrets;
  late List<Uri> opened;
  final created = DateTime.utc(2026, 1, 1);
  final home = Vault(
    id: 'home',
    name: 'Home',
    location: const VaultLocation.local(path: '/Users/me/budget'),
    createdAt: created,
  );

  Widget app(Widget child, {VaultSecrets? secretsOverride, FakeVaults? vaults}) {
    fakeVaults = vaults ?? FakeVaults(VaultRegistry(lastSelectedVaultId: 'home', vaults: [home]));
    return ProviderScope(
      overrides: [
        vaultsProvider.overrideWith(() => fakeVaults),
        vaultSecretsProvider.overrideWith((ref) => secretsOverride ?? secrets),
        gitHubApiFactoryProvider.overrideWith(
          (ref) =>
              ({required token}) => GitHubApi(client: gitHub.client, baseUrl: FakeGitHub.baseUrl, token: token),
        ),
        linkOpenerProvider.overrideWith(
          (ref) => (url) async {
            opened.add(url);
            return true;
          },
        ),
      ],
      child: localizedApp(
        Scaffold(body: SingleChildScrollView(child: child)),
      ),
    );
  }

  setUp(() {
    gitHub = FakeGitHub()..addCommit('main', {'budget/2026-09-september.yaml': 'id: p\n'});
    secrets = MemoryVaultSecrets();
    opened = [];
  });

  /// The local calendar date of [utc], which is what the form stores.
  String localDate(DateTime utc) {
    final local = utc.toLocal();
    return formatTokenDate(DateTime(local.year, local.month, local.day));
  }

  Future<void> connect(WidgetTester tester, {String? token}) async {
    await tester.enterText(find.byKey(const Key('github-token')), token ?? gitHub.validToken);
    await tester.tap(find.text('Connect'));
    await tester.pumpAndSettle();
  }

  Future<void> chooseRepo(WidgetTester tester) async {
    await tester.tap(find.text('alice/budget'));
    await tester.pumpAndSettle();
  }

  FilledButton saveButton(WidgetTester tester) =>
      tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Save'));

  testWidgets('starts on the token step with the token button and no repository fields', (tester) async {
    await tester.pumpWidget(app(const GitHubVaultForm()));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('github-token')), findsOneWidget);
    expect(find.byKey(const Key('github-create-token')), findsOneWidget);
    expect(find.text('Connect'), findsOneWidget);
    expect(find.byKey(const Key('github-search')), findsNothing);
    expect(find.text('Create vault'), findsNothing);
    expect(find.byKey(const Key('github-url')), findsNothing, reason: 'github.com is the only host');
  });

  testWidgets('the token field and the token button carry the agreed labels', (tester) async {
    await tester.pumpWidget(app(const GitHubVaultForm()));
    await tester.pumpAndSettle();

    final token = tester.widget<TextField>(find.byKey(const Key('github-token')));
    expect(token.decoration!.labelText, 'Fine-grained personal access token');
    expect(token.obscureText, isTrue);
    expect(find.text('Create a token on GitHub'), findsOneWidget);
  });

  testWidgets('the token help says what the token needs', (tester) async {
    await tester.pumpWidget(app(const GitHubVaultForm()));
    const body =
        'Under "Repository access", choose "Only select repositories" and pick the repository '
        'for your budget. "Contents: Read and write" is already set. You may change the expiry, '
        'up to "No expiration". Press "Generate token" and paste the token here: GitHub shows '
        'it only once.';
    expect(find.text(body), findsNothing, reason: 'the help starts collapsed');

    await tester.tap(find.text('What the token needs'));
    await tester.pumpAndSettle();

    expect(find.text(body), findsOneWidget);
  });

  testWidgets('the token button opens the pre-filled form', (tester) async {
    await tester.pumpWidget(app(const GitHubVaultForm()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('github-create-token')));
    await tester.pumpAndSettle();

    final url = opened.single;
    expect(url.scheme, 'https');
    expect(url.host, 'github.com');
    expect(url.path, '/settings/personal-access-tokens/new');
    expect(url.queryParameters['contents'], 'write');
    expect(url.queryParameters['expires_in'], '366');
    expect(url.queryParameters['description'], 'FlatPlan budget sync');
    expect(url.queryParameters['name'], startsWith('FlatPlan 20'));
    expect(url.query, contains('%20'), reason: 'a space is written %20, never +');
    expect(url.query, isNot(contains('+')));
  });

  testWidgets('connecting without a token says so', (tester) async {
    await tester.pumpWidget(app(const GitHubVaultForm()));
    await tester.tap(find.text('Connect'));
    await tester.pumpAndSettle();

    expect(find.text('Enter an access token first.'), findsOneWidget);
    expect(find.byKey(const Key('github-search')), findsNothing);
    expect(gitHub.calls, isEmpty, reason: 'no request goes out without a token');
  });

  testWidgets('a rejected token shows the error and stays on the token step', (tester) async {
    await tester.pumpWidget(app(const GitHubVaultForm()));
    await connect(tester, token: 'wrong');

    expect(find.text('GitHub rejected this token. Check it and try again.'), findsOneWidget);
    expect(find.byKey(const Key('github-search')), findsNothing);
    expect(find.byKey(const Key('github-token')), findsOneWidget);
  });

  testWidgets('the steps reveal in order', (tester) async {
    await tester.pumpWidget(app(const GitHubVaultForm()));
    await tester.pumpAndSettle();
    WizardSteps steps() => tester.widget<WizardSteps>(find.byType(WizardSteps));
    expect(steps().labels, ['Token', 'Repository', 'Location']);
    expect(steps().current, 0);

    await connect(tester);

    // Repository step: the token step folded into one line.
    expect(steps().current, 1);
    expect(find.byKey(const Key('github-token')), findsNothing);
    expect(find.byKey(const Key('github-create-token')), findsNothing);
    expect(find.text('Connected to GitHub'), findsOneWidget);
    expect(find.byKey(const Key('github-search')), findsOneWidget);
    expect(find.text('alice/budget'), findsOneWidget);
    expect(find.byKey(const Key('github-branch')), findsNothing);
    expect(find.byKey(const Key('github-folder')), findsNothing);
    expect(find.text('Create vault'), findsNothing);

    await chooseRepo(tester);

    // Location step: the repository list folded into one line.
    expect(steps().current, 2);
    expect(find.byKey(const Key('github-search')), findsNothing);
    expect(find.byType(ListTile), findsNothing);
    expect(find.text('alice/budget'), findsOneWidget);
    expect(find.byKey(const Key('github-branch')), findsOneWidget);
    expect(find.byKey(const Key('github-folder')), findsOneWidget);
    expect(find.byKey(const Key('github-name')), findsOneWidget);
    expect(find.text('Create vault'), findsOneWidget);
  });

  testWidgets('creating a vault saves the token and the settings', (tester) async {
    gitHub.tokenExpiration = '2027-01-09 23:00:00 UTC';
    await tester.pumpWidget(app(const GitHubVaultForm()));
    await connect(tester);
    await chooseRepo(tester);

    // The fully expanded form is taller than the default 800x600 test
    // surface, so the button starts below the fold.
    await tester.ensureVisible(find.text('Create vault'));
    await tester.tap(find.text('Create vault'));
    await tester.pumpAndSettle();

    final vault = fakeVaults.added.single;
    expect(vault.name, 'budget');
    final location = vault.location as RemoteVaultLocation;
    expect(location.kind, 'github');
    expect(location.secretNames, ['token']);
    expect(location.settings, {
      'owner': 'alice',
      'repo': 'budget',
      'repo_id': 42,
      'branch': 'main',
      'folder': 'budget',
      'token_expires_at': localDate(DateTime.utc(2027, 1, 9, 23)),
    });
    expect(await secrets.read(vault.id, 'token'), gitHub.validToken);
  });

  testWidgets('a token that never expires leaves token_expires_at out', (tester) async {
    await tester.pumpWidget(app(const GitHubVaultForm()));
    await connect(tester);
    await chooseRepo(tester);
    await tester.ensureVisible(find.text('Create vault'));
    await tester.tap(find.text('Create vault'));
    await tester.pumpAndSettle();

    final location = fakeVaults.added.single.location as RemoteVaultLocation;
    expect(location.settings.containsKey('token_expires_at'), isFalse);
  });

  testWidgets('the token is trimmed before it is verified and saved', (tester) async {
    await tester.pumpWidget(app(const GitHubVaultForm()));
    await connect(tester, token: '  ${gitHub.validToken}\n');
    await chooseRepo(tester);
    await tester.ensureVisible(find.text('Create vault'));
    await tester.tap(find.text('Create vault'));
    await tester.pumpAndSettle();

    expect(await secrets.read(fakeVaults.added.single.id, 'token'), gitHub.validToken);
  });

  testWidgets('the token is stored before the registry entry is written', (tester) async {
    final failing = _FailingVaults(VaultRegistry(lastSelectedVaultId: 'home', vaults: [home]));
    await tester.pumpWidget(app(const GitHubVaultForm(), vaults: failing));
    await connect(tester);
    await chooseRepo(tester);
    await tester.ensureVisible(find.text('Create vault'));
    await tester.tap(find.text('Create vault'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Could not save the vault'), findsOneWidget);
    expect(find.text('Could not save the vault: Bad state: registry on a read-only disk'), findsOneWidget);
    expect(failing.added, isEmpty);
    expect(secrets.values.values, [
      gitHub.validToken,
    ], reason: 'a crash between the two leaves a secret, not a bare vault');
  });

  testWidgets('the repository field and the public hint carry the agreed copy', (tester) async {
    await tester.pumpWidget(app(const GitHubVaultForm()));
    const hint = 'Public repository? Paste owner/repo.';
    expect(find.text(hint), findsNothing, reason: 'the token step has no repository list');

    await connect(tester);

    expect(find.text(hint), findsOneWidget);
    final list = tester.getBottomLeft(find.byType(ListTile).last);
    expect(tester.getTopLeft(find.text(hint)).dy, greaterThan(list.dy));
    expect(
      tester.widget<TextField>(find.byKey(const Key('github-search'))).decoration!.hintText,
      'Filter, or paste owner/repo',
    );

    await chooseRepo(tester);
    expect(find.text(hint), findsNothing);
  });

  testWidgets('a token with no private repositories says how to reach one', (tester) async {
    gitHub.isPrivate = false;
    await tester.pumpWidget(app(const GitHubVaultForm()));
    await connect(tester);

    expect(
      find.text(
        'This token has no private repositories. Pick one under Repository access when creating '
        'the token, or paste owner/repo.',
      ),
      findsOneWidget,
    );
    expect(find.byType(ListTile), findsNothing);
  });

  testWidgets('repository rows show the name, owner/repo and an initial', (tester) async {
    await tester.pumpWidget(app(const GitHubVaultForm()));
    await connect(tester);

    final row = tester.widget<ListTile>(find.byType(ListTile).first);
    expect(row.contentPadding, const EdgeInsets.symmetric(horizontal: 16));
    expect(find.descendant(of: find.byType(ListTile), matching: find.text('budget')), findsOneWidget);
    expect(find.descendant(of: find.byType(ListTile), matching: find.text('alice/budget')), findsOneWidget);
    expect(find.byType(ProjectInitial), findsOneWidget);
  });

  testWidgets('typing in the repository field filters the list', (tester) async {
    gitHub.otherRepos.add(FakeGitHub.repoEntry(id: 7, fullName: 'alice/notes'));
    await tester.pumpWidget(app(const GitHubVaultForm()));
    await connect(tester);
    expect(find.byType(ListTile), findsNWidgets(2));

    await tester.enterText(find.byKey(const Key('github-search')), 'note');
    await tester.pumpAndSettle();

    expect(find.descendant(of: find.byType(ListTile), matching: find.text('alice/notes')), findsOneWidget);
    expect(find.descendant(of: find.byType(ListTile), matching: find.text('alice/budget')), findsNothing);
  });

  testWidgets('a pasted owner/repo that the list lacks is still offered', (tester) async {
    gitHub.otherRepos.add(FakeGitHub.repoEntry(id: 7, fullName: 'bob/shared', private: false));
    await tester.pumpWidget(app(const GitHubVaultForm()));
    await connect(tester);

    await tester.enterText(find.byKey(const Key('github-search')), 'https://github.com/bob/shared');
    await tester.pump(GitHubConnectController.searchDebounce);
    await tester.pumpAndSettle();

    expect(find.descendant(of: find.byType(ListTile), matching: find.text('bob/shared')), findsOneWidget);
  });

  testWidgets('a token that can read but not write says so and stays on the list', (tester) async {
    await tester.pumpWidget(app(const GitHubVaultForm()));
    await connect(tester, token: gitHub.readOnlyToken);
    await chooseRepo(tester);

    expect(
      find.text('This token can read but not write. Create a token with Contents: Read and write.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('github-search')), findsOneWidget);
    expect(find.text('Create vault'), findsNothing);
  });

  testWidgets('an empty repository offers its branch as one created on first sync', (tester) async {
    gitHub = FakeGitHub();
    await tester.pumpWidget(app(const GitHubVaultForm()));
    await connect(tester);
    await chooseRepo(tester);

    expect(find.text('Will be created on first sync'), findsOneWidget);
    expect(find.byKey(const Key('github-branch')), findsOneWidget);
  });

  testWidgets('an existing branch has no new-branch helper', (tester) async {
    await tester.pumpWidget(app(const GitHubVaultForm()));
    await connect(tester);
    await chooseRepo(tester);

    expect(find.text('Will be created on first sync'), findsNothing);
  });

  testWidgets('Back walks the wizard backwards and the token step ends with Connect again', (tester) async {
    await tester.pumpWidget(app(const GitHubVaultForm()));
    await connect(tester);
    await chooseRepo(tester);
    WizardSteps steps() => tester.widget<WizardSteps>(find.byType(WizardSteps));

    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(steps().current, 1);
    expect(find.text('Create vault'), findsNothing);
    expect(find.byKey(const Key('github-search')), findsOneWidget);

    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(steps().current, 0);
    expect(find.text('Back'), findsNothing);
    expect(find.byKey(const Key('github-token')), findsOneWidget);

    // The token is still in its field: Connect moves forward again.
    await tester.tap(find.text('Connect'));
    await tester.pumpAndSettle();
    expect(find.text('alice/budget'), findsOneWidget);
  });

  testWidgets('a folder typed and left with Tab is what gets saved', (tester) async {
    gitHub.addCommit('main', {'finance/2026-09-september.yaml': 'id: p\n'});
    await tester.pumpWidget(app(const GitHubVaultForm()));
    await connect(tester);
    await chooseRepo(tester);
    await tester.ensureVisible(find.text('Create vault'));

    await tester.enterText(find.byKey(const Key('github-folder')), 'finance');
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(find.text('1 period file found'), findsOneWidget, reason: 'losing focus runs the folder check');

    await tester.tap(find.text('Create vault'));
    await tester.pumpAndSettle();

    final location = fakeVaults.added.single.location as RemoteVaultLocation;
    expect(location.settings['folder'], 'finance');
  });

  testWidgets('the folder status sits in the field helper with an icon per state', (tester) async {
    gitHub.addCommit('main', {'budget/2026-01-january.yaml': 'a', 'budget/2026-11-november.yaml': 'c'});
    await tester.pumpWidget(app(const GitHubVaultForm()));
    await connect(tester);
    await chooseRepo(tester);

    TextField folderField() => tester.widget<TextField>(find.byKey(const Key('github-folder')));
    expect(folderField().decoration!.helper, isNotNull, reason: 'status aligns with the helper text');
    expect(find.text('3 period files found'), findsOneWidget);
    expect(find.text('2026-01-january … 2026-11-november'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('github-folder')), 'nowhere');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('Folder not found, it will be created on first sync'), findsOneWidget);
    expect(find.byIcon(Icons.create_new_folder_outlined), findsOneWidget);
    expect(find.byIcon(Icons.error_outline_rounded), findsNothing);
  });

  testWidgets('saving requires a name', (tester) async {
    await tester.pumpWidget(app(const GitHubVaultForm()));
    await connect(tester);
    await chooseRepo(tester);
    await tester.enterText(find.byKey(const Key('github-name')), '');
    await tester.ensureVisible(find.text('Create vault'));
    await tester.tap(find.text('Create vault'));
    await tester.pumpAndSettle();

    expect(find.text('Give the vault a name.'), findsOneWidget);
    expect(fakeVaults.added, isEmpty);
  });

  Vault gitHubVault({String? expiresAt}) => Vault(
    id: 'g',
    name: 'Budget',
    location: VaultLocation.remote(
      kind: 'github',
      settings: {
        'owner': 'alice',
        'repo': 'budget',
        'repo_id': 42,
        'branch': 'main',
        'folder': 'budget',
        'token_expires_at': ?expiresAt,
      },
      secretNames: const ['token'],
    ),
    createdAt: created,
  );

  testWidgets('the edit form shows the location read-only and offers Replace token', (tester) async {
    await secrets.write('g', 'token', 'old');
    await tester.pumpWidget(app(GitHubVaultForm(existing: gitHubVault())));
    await tester.pumpAndSettle();

    expect(find.text('GitHub · alice/budget/budget'), findsOneWidget);
    expect(find.text('To use a different repository or folder, create a new vault.'), findsOneWidget);
    expect(find.byKey(const Key('github-branch')), findsNothing);
    expect(find.byKey(const Key('github-folder')), findsNothing);
    expect(find.byKey(const Key('github-search')), findsNothing);
    expect(find.byKey(const Key('github-token')), findsNothing);
    expect(find.text('Token stored'), findsOneWidget);
    expect(find.text('Replace token'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('Trust again'), findsNothing);
    expect(find.byType(WizardSteps), findsNothing);
  });

  testWidgets('saving only a new name keeps the stored settings and the token', (tester) async {
    await secrets.write('g', 'token', 'old');
    final plain = gitHubVault(expiresAt: '2026-12-20');
    // A key a newer version wrote must survive an edit that never touched it.
    final vault = plain.copyWith(
      location: VaultLocation.remote(
        kind: 'github',
        settings: {...(plain.location as RemoteVaultLocation).settings, 'future_key': 'kept'},
        secretNames: const ['token'],
      ),
    );
    await tester.pumpWidget(app(GitHubVaultForm(existing: vault)));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('github-name')), 'Family budget');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final updated = fakeVaults.updated.single;
    expect(updated.id, 'g');
    expect(updated.name, 'Family budget');
    expect((updated.location as RemoteVaultLocation).settings, (vault.location as RemoteVaultLocation).settings);
    expect(await secrets.read('g', 'token'), 'old');
  });

  testWidgets('replacing the token verifies it and saves the new secret and expiry', (tester) async {
    gitHub.tokenExpiration = '2027-01-09 23:00:00 UTC';
    await secrets.write('g', 'token', 'old');
    await tester.pumpWidget(app(GitHubVaultForm(existing: gitHubVault(expiresAt: '2026-12-20'))));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Replace token'));
    await tester.pumpAndSettle();
    expect(saveButton(tester).onPressed, isNull, reason: 'a replacement must be verified first');
    expect(find.byKey(const Key('github-create-token')), findsOneWidget);
    await connect(tester);
    expect(find.text('Connected to GitHub'), findsOneWidget);
    expect(saveButton(tester).onPressed, isNotNull);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final updated = fakeVaults.updated.single;
    expect(updated.name, 'Budget');
    expect(await secrets.read('g', 'token'), gitHub.validToken);
    expect((updated.location as RemoteVaultLocation).settings, {
      'owner': 'alice',
      'repo': 'budget',
      'repo_id': 42,
      'branch': 'main',
      'folder': 'budget',
      'token_expires_at': localDate(DateTime.utc(2027, 1, 9, 23)),
    });
  });

  testWidgets('a replacement token without an expiry removes token_expires_at', (tester) async {
    await secrets.write('g', 'token', 'old');
    await tester.pumpWidget(app(GitHubVaultForm(existing: gitHubVault(expiresAt: '2026-12-20'))));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Replace token'));
    await tester.pumpAndSettle();
    await connect(tester);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final saved = fakeVaults.updated.single.location as RemoteVaultLocation;
    expect(saved.settings.containsKey('token_expires_at'), isFalse);
    expect(saved.settings['repo_id'], 42);
    expect(saved.settings['folder'], 'budget');
    expect(await secrets.read('g', 'token'), gitHub.validToken);
  });

  testWidgets('a replacement token for another repository is refused', (tester) async {
    await secrets.write('g', 'token', 'old');
    gitHub.repoId = 99;
    await tester.pumpWidget(app(GitHubVaultForm(existing: gitHubVault())));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Replace token'));
    await tester.pumpAndSettle();
    await connect(tester);

    expect(
      find.text('alice/budget is no longer the repository this vault was created with. Create a new vault.'),
      findsOneWidget,
    );
    expect(saveButton(tester).onPressed, isNull);
  });

  testWidgets('a missing secret makes the token field required', (tester) async {
    await tester.pumpWidget(app(GitHubVaultForm(existing: gitHubVault())));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('github-token')), findsOneWidget);
    expect(find.text('Token stored'), findsNothing);
    expect(saveButton(tester).onPressed, isNull);

    await connect(tester);

    expect(saveButton(tester).onPressed, isNotNull);
  });

  testWidgets('a secret read failure shows an error and still requires a token', (tester) async {
    await tester.pumpWidget(app(GitHubVaultForm(existing: gitHubVault()), secretsOverride: _ThrowingVaultSecrets()));
    await tester.pumpAndSettle();

    expect(find.textContaining('Could not read the stored token'), findsOneWidget);
    expect(find.text('Could not read the stored token: Bad state: keychain locked'), findsOneWidget);
    expect(find.byKey(const Key('github-token')), findsOneWidget);
  });

  testWidgets('the repository and location steps carry the agreed labels', (tester) async {
    await tester.pumpWidget(app(const GitHubVaultForm()));
    await connect(tester);

    expect(tester.widget<TextField>(find.byKey(const Key('github-search'))).decoration!.labelText, 'Repository');

    await chooseRepo(tester);

    expect(find.text('Branch'), findsOneWidget);
    expect(tester.widget<TextField>(find.byKey(const Key('github-folder'))).decoration!.labelText, 'Folder');
    expect(tester.widget<TextField>(find.byKey(const Key('github-name'))).decoration!.labelText, 'Name');
    // The folder field's helper shows only until the first check has begun,
    // so its wording is pinned on the message itself. The form hands that
    // message to `helperText` unchanged, so pinning it pins what the form shows.
    expect(enL10n.remoteFormFolderHelper, 'Empty means the repository root.');
  });

  test('the kind chooser lists GitHub', () {
    expect(vaultKinds.map((k) => k.kind), ['local', 'gitlab', 'gitea', 'github']);
    expect(vaultKinds.last, same(gitHubVaultKind));
    expect(
      vaultKinds.map((k) => k.icon).toSet(),
      hasLength(vaultKinds.length),
      reason: 'every kind has an icon of its own',
    );
  });

  test('the descriptor renders the location line', () {
    final vault = Vault(
      id: 'g',
      name: 'G',
      location: const VaultLocation.remote(
        kind: 'github',
        settings: {'owner': 'alice', 'repo': 'budget', 'repo_id': 42, 'branch': 'main', 'folder': 'budget'},
        secretNames: ['token'],
      ),
      createdAt: created,
    );
    expect(vaultKindFor(vault), same(gitHubVaultKind));
    expect(gitHubVaultKind.label(enL10n), 'GitHub');
    expect(gitHubVaultKind.icon, Icons.hub_rounded);
    expect(vaultKindFor(vault).locationLine(vault, enL10n), 'GitHub · alice/budget/budget');
    expect(
      gitHubVaultKind.notice(vault, DateTime.utc(2026, 12, 11), enL10n, AppFormats('en')),
      isNull,
    );
  });
}
