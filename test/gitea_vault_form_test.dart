import 'dart:async';
import 'dart:io' show HandshakeException, SocketException;

import 'package:flatplan/l10n/formats.dart';
import 'package:flatplan/src/components/wizard_steps.dart';
import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/providers/gitea_connect_controller.dart';
import 'package:flatplan/src/providers/vaults_provider.dart';
import 'package:flatplan/src/storage/vault_secrets.dart';
import 'package:flatplan/src/sync/gitea/gitea_api.dart';
import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flatplan/src/views/gitea_vault_form.dart';
import 'package:flatplan/src/views/project_initial.dart';
import 'package:flatplan/src/views/vault_kinds.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/localized_app.dart';
import 'support/fake_vaults.dart';
import 'sync/gitea/fake_gitea.dart';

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

/// A [VaultSecrets] that refuses every write, to prove a failed save is
/// reported with the reason and leaves the form open.
class _RefusingVaultSecrets implements VaultSecrets {
  @override
  Future<String?> read(String vaultId, String name) async => null;

  @override
  Future<void> write(String vaultId, String name, String value) => throw StateError('keychain refused the write');

  @override
  Future<void> deleteAll(String vaultId, List<String> names) async {}
}

void main() {
  late FakeGitea gitea;
  late FakeVaults fakeVaults;
  late MemoryVaultSecrets secrets;
  final created = DateTime.utc(2026, 1, 1);
  final home = Vault(
    id: 'home',
    name: 'Home',
    location: const VaultLocation.local(path: '/Users/me/budget'),
    createdAt: created,
  );

  Widget app(Widget child, {CertificateRejected? offer, VaultSecrets? secretsOverride, http.Client? client}) {
    fakeVaults = FakeVaults(VaultRegistry(lastSelectedVaultId: 'home', vaults: [home]));
    var offered = false;
    return ProviderScope(
      overrides: [
        vaultsProvider.overrideWith(() => fakeVaults),
        vaultSecretsProvider.overrideWith((ref) => secretsOverride ?? secrets),
        giteaApiFactoryProvider.overrideWith(
          (ref) => ({required settings, required token}) => GiteaApi(
            client: client ?? gitea.client,
            baseUrl: settings.baseUrl,
            token: token,
            takeRejectedCertificate: () {
              if (offer == null || offered) return null;
              offered = true;
              gitea.throwOnRequest = null;
              return offer;
            },
          ),
        ),
      ],
      child: localizedApp(Scaffold(body: SingleChildScrollView(child: child))),
    );
  }

  setUp(() {
    gitea = FakeGitea();
    secrets = MemoryVaultSecrets();
  });

  Future<void> connect(WidgetTester tester, {String url = FakeGitea.baseUrl}) async {
    await tester.enterText(find.byKey(const Key('gitea-url')), url);
    await tester.enterText(find.byKey(const Key('gitea-token')), gitea.validToken);
    await tester.tap(find.text('Connect'));
    await tester.pumpAndSettle();
  }

  Future<void> chooseRepo(WidgetTester tester) async {
    await tester.tap(find.text('alice/budget'));
    await tester.pumpAndSettle();
  }

  FilledButton saveButton(WidgetTester tester) =>
      tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Save'));

  testWidgets('starts on the token step with the server address and no repository fields', (tester) async {
    await tester.pumpWidget(app(const GiteaVaultForm()));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('gitea-url')), findsOneWidget);
    expect(find.byKey(const Key('gitea-token')), findsOneWidget);
    expect(find.text('Connect'), findsOneWidget);
    expect(find.byKey(const Key('gitea-search')), findsNothing);
    expect(find.text('Create vault'), findsNothing);
  });

  testWidgets('the server and token fields carry the agreed label, hint and helper', (tester) async {
    await tester.pumpWidget(app(const GiteaVaultForm()));
    await tester.pumpAndSettle();

    final url = tester.widget<TextField>(find.byKey(const Key('gitea-url'))).decoration!;
    expect(url.labelText, 'Server URL');
    expect(url.hintText, 'https://git.example.com');
    expect(url.helperText, 'http:// is allowed for internal servers.');
    final token = tester.widget<TextField>(find.byKey(const Key('gitea-token')));
    expect(token.decoration!.labelText, 'Access token');
    expect(token.obscureText, isTrue);
  });

  testWidgets('the token help says which permission the token needs', (tester) async {
    await tester.pumpWidget(app(const GiteaVaultForm()));
    await tester.tap(find.text('How to create a token'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'In User settings → Applications, generate a new token. Give it a name, set "Repository '
        'and organization access" to "All" (or, where the server offers it, the repositories the '
        'vault needs), and set the "repository" permission to read and write. Nothing else is '
        'needed. The token is shown once; copy it before leaving the page.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('connecting without an address says so', (tester) async {
    await tester.pumpWidget(app(const GiteaVaultForm()));
    await tester.enterText(find.byKey(const Key('gitea-token')), gitea.validToken);
    await tester.tap(find.text('Connect'));
    await tester.pumpAndSettle();

    expect(find.text('Enter the server address first.'), findsOneWidget);
    expect(find.byKey(const Key('gitea-search')), findsNothing);
    expect(gitea.calls, isEmpty, reason: 'no request goes out without an address');
  });

  testWidgets('connecting without a token says so', (tester) async {
    await tester.pumpWidget(app(const GiteaVaultForm()));
    await tester.enterText(find.byKey(const Key('gitea-url')), FakeGitea.baseUrl);
    await tester.tap(find.text('Connect'));
    await tester.pumpAndSettle();

    expect(find.text('Enter an access token first.'), findsOneWidget);
    expect(find.byKey(const Key('gitea-search')), findsNothing);
    expect(gitea.calls, isEmpty, reason: 'no request goes out without a token');
  });

  testWidgets('a rejected token shows the error and stays on the token step', (tester) async {
    gitea.validToken = 'other';
    await tester.pumpWidget(app(const GiteaVaultForm()));
    await tester.enterText(find.byKey(const Key('gitea-url')), FakeGitea.baseUrl);
    await tester.enterText(find.byKey(const Key('gitea-token')), 'wrong');
    await tester.tap(find.text('Connect'));
    await tester.pumpAndSettle();

    expect(find.text('The server rejected this token. Check it and try again.'), findsOneWidget);
    expect(find.byKey(const Key('gitea-search')), findsNothing);
  });

  testWidgets('the steps reveal in order and Create vault saves the vault', (tester) async {
    await tester.pumpWidget(app(const GiteaVaultForm()));
    await tester.pumpAndSettle();
    WizardSteps steps() => tester.widget<WizardSteps>(find.byType(WizardSteps));
    expect(steps().labels, ['Token', 'Repository', 'Location']);
    expect(steps().current, 0);

    await connect(tester);

    // Repository step: the token step folded into one line.
    expect(steps().current, 1);
    expect(find.byKey(const Key('gitea-url')), findsNothing);
    expect(find.byKey(const Key('gitea-token')), findsNothing);
    expect(find.byKey(const Key('gitea-search')), findsOneWidget);
    expect(find.text('alice/budget'), findsOneWidget);
    expect(find.byKey(const Key('gitea-branch')), findsNothing);
    expect(find.text('Create vault'), findsNothing);

    await chooseRepo(tester);

    // Location step: the repository list folded into one line.
    expect(steps().current, 2);
    expect(find.byKey(const Key('gitea-search')), findsNothing);
    expect(find.byType(ListTile), findsNothing);
    expect(find.text('alice/budget'), findsOneWidget);
    expect(find.byKey(const Key('gitea-branch')), findsOneWidget);
    expect(find.byKey(const Key('gitea-folder')), findsOneWidget);
    expect(find.byKey(const Key('gitea-name')), findsOneWidget);

    // The fully expanded form is taller than the default 800x600 test
    // surface, so the button starts below the fold.
    await tester.ensureVisible(find.text('Create vault'));
    await tester.tap(find.text('Create vault'));
    await tester.pumpAndSettle();

    final vault = fakeVaults.added.single;
    expect(vault.name, 'budget');
    final location = vault.location as RemoteVaultLocation;
    expect(location.kind, 'gitea');
    expect(location.secretNames, ['token']);
    expect(location.settings['base_url'], FakeGitea.baseUrl);
    expect(location.settings['owner'], 'alice');
    expect(location.settings['repo'], 'budget');
    expect(location.settings['repo_id'], 42);
    expect(location.settings['branch'], 'main');
    expect(location.settings['folder'], 'budget');
    expect(location.settings.containsKey('cert_fingerprint'), isFalse);
    expect(await secrets.read(vault.id, 'token'), gitea.validToken);
  });

  testWidgets('the done line names the server', (tester) async {
    await tester.pumpWidget(app(const GiteaVaultForm()));
    await connect(tester);

    expect(find.textContaining('Gitea 28.4.0 · git.test'), findsOneWidget);
    expect(find.text('Gitea 28.4.0 · git.test · Token verified'), findsOneWidget);
  });

  testWidgets('the done line says Forgejo for a Forgejo server', (tester) async {
    gitea = FakeGitea(flavor: GiteaFlavor.forgejo);
    await tester.pumpWidget(app(const GiteaVaultForm()));
    await connect(tester);

    expect(find.text('Forgejo 16.0.7 · git.test · Token verified'), findsOneWidget);
  });

  testWidgets('the public-repository hint is shown under the list', (tester) async {
    await tester.pumpWidget(app(const GiteaVaultForm()));
    const hint = 'Public repository? Type its name or paste owner/repo.';
    expect(find.text(hint), findsNothing, reason: 'the token step has no repository list');

    await connect(tester);

    expect(find.text(hint), findsOneWidget);
    final list = tester.getBottomLeft(find.byType(ListTile).last);
    expect(tester.getTopLeft(find.text(hint)).dy, greaterThan(list.dy));
    expect(
      tester.widget<TextField>(find.byKey(const Key('gitea-search'))).decoration!.hintText,
      'Type to search, or paste owner/repo',
    );

    await chooseRepo(tester);
    expect(find.text(hint), findsNothing);
  });

  testWidgets('repository rows show the name, owner/repo and an initial, inset like the search field', (tester) async {
    await tester.pumpWidget(app(const GiteaVaultForm()));
    await connect(tester);

    final row = tester.widget<ListTile>(find.byType(ListTile).first);
    expect(row.contentPadding, const EdgeInsets.symmetric(horizontal: 16));
    expect(find.descendant(of: find.byType(ListTile), matching: find.text('budget')), findsOneWidget);
    expect(find.descendant(of: find.byType(ListTile), matching: find.text('alice/budget')), findsOneWidget);
    expect(find.byType(ProjectInitial), findsOneWidget);
    expect(find.descendant(of: find.byType(ListTile), matching: find.text('B')), findsOneWidget);
  });

  testWidgets('a repository the token cannot write to says so and stays on the list', (tester) async {
    gitea.writeScope = false;
    await tester.pumpWidget(app(const GiteaVaultForm()));
    await connect(tester);
    await chooseRepo(tester);

    expect(
      find.text('This token can read but not write. Create a token with Repository: Read and Write.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('gitea-search')), findsOneWidget);
    expect(find.text('Create vault'), findsNothing);
  });

  testWidgets('an empty repository offers its branch as one created on first sync', (tester) async {
    gitea.empty = true;
    await tester.pumpWidget(app(const GiteaVaultForm()));
    await connect(tester);
    await chooseRepo(tester);

    expect(find.text('Will be created on first sync'), findsOneWidget);
    expect(find.byKey(const Key('gitea-branch')), findsOneWidget);
  });

  testWidgets('an existing branch has no new-branch helper', (tester) async {
    await tester.pumpWidget(app(const GiteaVaultForm()));
    await connect(tester);
    await chooseRepo(tester);

    expect(find.text('Will be created on first sync'), findsNothing);
  });

  testWidgets('a pasted owner/repo that the search misses is still listed', (tester) async {
    gitea.searchable = false;
    await tester.pumpWidget(app(const GiteaVaultForm()));
    await connect(tester);
    expect(find.byType(ListTile), findsNothing);

    await tester.enterText(find.byKey(const Key('gitea-search')), 'alice/budget');
    await tester.pump(GiteaConnectController.searchDebounce);
    await tester.pumpAndSettle();

    expect(find.descendant(of: find.byType(ListTile), matching: find.text('alice/budget')), findsOneWidget);
  });

  testWidgets('Back walks the wizard backwards and the token step ends with Connect again', (tester) async {
    await tester.pumpWidget(app(const GiteaVaultForm()));
    await connect(tester);
    await chooseRepo(tester);
    WizardSteps steps() => tester.widget<WizardSteps>(find.byType(WizardSteps));
    expect(find.text('Create vault'), findsOneWidget);

    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(steps().current, 1);
    expect(find.text('Create vault'), findsNothing);
    expect(find.byKey(const Key('gitea-search')), findsOneWidget);

    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(steps().current, 0);
    expect(find.text('Back'), findsNothing);
    expect(find.byKey(const Key('gitea-url')), findsOneWidget);
    expect(find.byKey(const Key('gitea-token')), findsOneWidget);

    // Address and token are still in their fields: Connect moves forward again.
    await tester.tap(find.text('Connect'));
    await tester.pumpAndSettle();
    expect(find.text('alice/budget'), findsOneWidget);
  });

  testWidgets('changing the address after Back drops the verified server', (tester) async {
    await tester.pumpWidget(app(const GiteaVaultForm()));
    await connect(tester);
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('gitea-url')), 'https://other.test');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('gitea-search')), findsNothing);
    expect(find.text('Connect'), findsOneWidget);
  });

  testWidgets('the trust dialog appears and Trust continues', (tester) async {
    gitea.throwOnRequest = const HandshakeException('untrusted');
    final offer = CertificateRejected(host: 'git.test', subject: 'CN=git.test', fingerprint: 'AA:BB:CC');
    await tester.pumpWidget(app(const GiteaVaultForm(), offer: offer));
    await connect(tester);

    expect(find.text('Trust this certificate?'), findsOneWidget);
    expect(find.textContaining('AA:BB:CC'), findsOneWidget);

    await tester.tap(find.text('Trust'));
    await tester.pumpAndSettle();

    expect(find.text('Gitea 28.4.0 · git.test · Token verified'), findsOneWidget);
  });

  testWidgets('a trusted certificate is saved as the pin', (tester) async {
    gitea.throwOnRequest = const HandshakeException('untrusted');
    final offer = CertificateRejected(host: 'git.test', subject: 'CN=git.test', fingerprint: 'AA:BB:CC');
    await tester.pumpWidget(app(const GiteaVaultForm(), offer: offer));
    await connect(tester);
    await tester.tap(find.text('Trust'));
    await tester.pumpAndSettle();
    await chooseRepo(tester);
    await tester.ensureVisible(find.text('Create vault'));
    await tester.tap(find.text('Create vault'));
    await tester.pumpAndSettle();

    final location = fakeVaults.added.single.location as RemoteVaultLocation;
    expect(location.settings['cert_fingerprint'], 'AA:BB:CC');
  });

  testWidgets('cancelling the trust dialog stays on the token step', (tester) async {
    gitea.throwOnRequest = const HandshakeException('untrusted');
    final offer = CertificateRejected(host: 'git.test', subject: 'CN=git.test', fingerprint: 'AA:BB:CC');
    await tester.pumpWidget(app(const GiteaVaultForm(), offer: offer));
    await connect(tester);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.text('Trust this certificate?'), findsNothing);
    expect(find.byKey(const Key('gitea-search')), findsNothing);
    expect(find.text('Connect'), findsOneWidget);
  });

  testWidgets('a folder typed and left with Tab is what gets saved', (tester) async {
    gitea.files['finance/2026-09-september.yaml'] = 'id: p\n';
    await tester.pumpWidget(app(const GiteaVaultForm()));
    await connect(tester);
    await chooseRepo(tester);
    await tester.ensureVisible(find.text('Create vault'));

    await tester.enterText(find.byKey(const Key('gitea-folder')), 'finance');
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(find.text('1 period file found'), findsOneWidget, reason: 'losing focus runs the folder check');

    await tester.tap(find.text('Create vault'));
    await tester.pumpAndSettle();

    final location = fakeVaults.added.single.location as RemoteVaultLocation;
    expect(location.settings['folder'], 'finance');
  });

  testWidgets('the folder status sits in the field helper with an icon per state', (tester) async {
    gitea.files['budget/2026-01-january.yaml'] = 'a';
    gitea.files['budget/2026-11-november.yaml'] = 'c';
    await tester.pumpWidget(app(const GiteaVaultForm()));
    await connect(tester);

    // In flight: a progress indicator and "Checking folder…".
    final gate = Completer<void>();
    gitea.pauseList = gate;
    await tester.tap(find.text('alice/budget'));
    for (var i = 0; i < 10 && find.text('Checking folder…').evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(find.text('Checking folder…'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    gate.complete();
    await tester.pumpAndSettle();

    // Found: green check, count, first … last.
    TextField folderField() => tester.widget<TextField>(find.byKey(const Key('gitea-folder')));
    expect(folderField().decoration!.helper, isNotNull, reason: 'status aligns with the helper text');
    expect(find.text('2 period files found'), findsOneWidget);
    expect(find.text('2026-01-january … 2026-11-november'), findsOneWidget);

    // Missing: its own icon, not an error.
    await tester.enterText(find.byKey(const Key('gitea-folder')), 'nowhere');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('Folder not found, it will be created on first sync'), findsOneWidget);
    expect(find.byIcon(Icons.create_new_folder_outlined), findsOneWidget);
    expect(find.byIcon(Icons.error_outline_rounded), findsNothing);
  });

  testWidgets('Create vault and Back stay clickable while a folder check runs', (tester) async {
    await tester.pumpWidget(app(const GiteaVaultForm()));
    await connect(tester);
    await chooseRepo(tester);
    await tester.ensureVisible(find.text('Create vault'));

    final gate = Completer<void>();
    gitea.pauseList = gate;
    await tester.enterText(find.byKey(const Key('gitea-folder')), 'reports');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(find.text('Checking folder…'), findsOneWidget);

    expect(
      tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Create vault')).onPressed,
      isNotNull,
      reason: 'a folder check in flight must not disable Create vault',
    );
    expect(
      tester.widget<TextButton>(find.widgetWithText(TextButton, 'Back')).onPressed,
      isNotNull,
      reason: 'a folder check in flight must not disable Back',
    );

    gate.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('saving requires a name', (tester) async {
    await tester.pumpWidget(app(const GiteaVaultForm()));
    await connect(tester);
    await chooseRepo(tester);
    await tester.enterText(find.byKey(const Key('gitea-name')), '');
    await tester.ensureVisible(find.text('Create vault'));
    await tester.tap(find.text('Create vault'));
    await tester.pumpAndSettle();

    expect(find.text('Give the vault a name.'), findsOneWidget);
    expect(fakeVaults.added, isEmpty);
  });

  Vault giteaVault({String? fingerprint}) => Vault(
    id: 'g',
    name: 'Budget',
    location: VaultLocation.remote(
      kind: 'gitea',
      settings: {
        'base_url': FakeGitea.baseUrl,
        'owner': 'alice',
        'repo': 'budget',
        'repo_id': 42,
        'branch': 'main',
        'folder': 'budget',
        'cert_fingerprint': ?fingerprint,
      },
      secretNames: const ['token'],
    ),
    createdAt: created,
  );

  testWidgets('the edit form shows the location read-only and offers Replace token', (tester) async {
    await secrets.write('g', 'token', 'old');
    await tester.pumpWidget(app(GiteaVaultForm(existing: giteaVault())));
    await tester.pumpAndSettle();

    expect(find.text('git.test · alice/budget/budget'), findsOneWidget);
    expect(find.text('To use a different repository or folder, create a new vault.'), findsOneWidget);
    expect(find.byKey(const Key('gitea-branch')), findsNothing);
    expect(find.byKey(const Key('gitea-folder')), findsNothing);
    expect(find.byKey(const Key('gitea-search')), findsNothing);
    expect(tester.widget<TextField>(find.byKey(const Key('gitea-url'))).enabled, isFalse);
    expect(find.text('Token stored'), findsOneWidget);
    expect(find.text('Replace token'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    expect(find.byType(WizardSteps), findsNothing);
  });

  testWidgets('replacing the token verifies it and saves the new secret', (tester) async {
    await secrets.write('g', 'token', 'old');
    await tester.pumpWidget(app(GiteaVaultForm(existing: giteaVault())));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Replace token'));
    await tester.pumpAndSettle();
    expect(saveButton(tester).onPressed, isNull, reason: 'a replacement must be verified first');
    await tester.enterText(find.byKey(const Key('gitea-token')), gitea.validToken);
    await tester.tap(find.text('Connect'));
    await tester.pumpAndSettle();
    expect(find.text('Connected to Gitea 28.4.0'), findsOneWidget);
    expect(saveButton(tester).onPressed, isNotNull);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final updated = fakeVaults.updated.single;
    expect(updated.id, 'g');
    expect(updated.name, 'Budget');
    expect(await secrets.read('g', 'token'), gitea.validToken);
    final saved = updated.location as RemoteVaultLocation;
    expect(saved.settings['repo_id'], 42);
    expect(saved.settings['folder'], 'budget');
  });

  testWidgets('a replacement token for another repository is refused', (tester) async {
    await secrets.write('g', 'token', 'old');
    gitea.repoId = 99;
    await tester.pumpWidget(app(GiteaVaultForm(existing: giteaVault())));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Replace token'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('gitea-token')), gitea.validToken);
    await tester.tap(find.text('Connect'));
    await tester.pumpAndSettle();

    expect(
      find.text('alice/budget is no longer the repository this vault was created with. Create a new vault.'),
      findsOneWidget,
    );
    expect(saveButton(tester).onPressed, isNull);
  });

  testWidgets('a missing secret makes the token field required', (tester) async {
    await tester.pumpWidget(app(GiteaVaultForm(existing: giteaVault())));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('gitea-token')), findsOneWidget);
    expect(find.text('Token stored'), findsNothing);
    expect(saveButton(tester).onPressed, isNull);

    await tester.enterText(find.byKey(const Key('gitea-token')), gitea.validToken);
    await tester.tap(find.text('Connect'));
    await tester.pumpAndSettle();

    expect(saveButton(tester).onPressed, isNotNull);
  });

  testWidgets('a secret read failure shows an error and still requires a token', (tester) async {
    await tester.pumpWidget(app(GiteaVaultForm(existing: giteaVault()), secretsOverride: _ThrowingVaultSecrets()));
    await tester.pumpAndSettle();

    expect(find.textContaining('Could not read the stored token'), findsOneWidget);
    expect(find.text('Could not read the stored token: Bad state: keychain locked'), findsOneWidget);
    expect(find.byKey(const Key('gitea-token')), findsOneWidget);
  });

  testWidgets('a failed save says why and leaves the form open', (tester) async {
    await tester.pumpWidget(app(const GiteaVaultForm(), secretsOverride: _RefusingVaultSecrets()));
    await connect(tester);
    await chooseRepo(tester);
    await tester.ensureVisible(find.text('Create vault'));
    await tester.tap(find.text('Create vault'));
    await tester.pumpAndSettle();

    expect(find.text('Could not save the vault: Bad state: keychain refused the write'), findsOneWidget);
    expect(fakeVaults.added, isEmpty);
    expect(find.text('Create vault'), findsOneWidget);
  });

  testWidgets('the repository and location steps carry the agreed labels', (tester) async {
    await tester.pumpWidget(app(const GiteaVaultForm()));
    await connect(tester);

    expect(tester.widget<TextField>(find.byKey(const Key('gitea-search'))).decoration!.labelText, 'Repository');

    await chooseRepo(tester);

    expect(find.text('Branch'), findsOneWidget);
    expect(tester.widget<TextField>(find.byKey(const Key('gitea-folder'))).decoration!.labelText, 'Folder');
    expect(tester.widget<TextField>(find.byKey(const Key('gitea-name'))).decoration!.labelText, 'Name');
    // The folder field's helper shows only until the first check has begun,
    // so its wording is pinned on the message itself. The form hands that
    // message to `helperText` unchanged, so pinning it pins what the form shows.
    expect(enL10n.remoteFormFolderHelper, 'Empty means the repository root.');
  });

  testWidgets('the edit form of a pinned vault shows the fingerprint and Trust again', (tester) async {
    await secrets.write('g', 'token', gitea.validToken);
    await tester.pumpWidget(app(GiteaVaultForm(existing: giteaVault(fingerprint: 'AA:BB'))));
    await tester.pumpAndSettle();

    expect(find.text('Trusted certificate'), findsOneWidget);
    expect(find.text('AA:BB'), findsOneWidget);
    expect(find.text('Trust again'), findsOneWidget);
  });

  testWidgets('an unpinned vault offers no Trust again', (tester) async {
    await secrets.write('g', 'token', gitea.validToken);
    await tester.pumpWidget(app(GiteaVaultForm(existing: giteaVault())));
    await tester.pumpAndSettle();

    expect(find.text('Trusted certificate'), findsNothing);
    expect(find.text('Trust again'), findsNothing);
  });

  testWidgets('Trust again offers a changed certificate and saves the new pin', (tester) async {
    await secrets.write('g', 'token', gitea.validToken);
    gitea.throwOnRequest = const HandshakeException('untrusted');
    final offer = CertificateRejected(host: 'git.test', subject: 'CN=git.test', fingerprint: 'CC:DD');
    await tester.pumpWidget(app(GiteaVaultForm(existing: giteaVault(fingerprint: 'AA:BB')), offer: offer));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Trust again'));
    await tester.pumpAndSettle();
    expect(find.text('Trust this certificate?'), findsOneWidget);
    await tester.tap(find.text('Trust'));
    await tester.pumpAndSettle();

    expect(find.text('CC:DD'), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final saved = fakeVaults.updated.single.location as RemoteVaultLocation;
    expect(saved.settings['cert_fingerprint'], 'CC:DD');
  });

  testWidgets('Save is disabled while a Trust again is in flight', (tester) async {
    await secrets.write('g', 'token', gitea.validToken);
    final gate = Completer<void>();
    // Holds every request until the gate opens, then lets the fake answer it.
    final held = MockClient((request) async {
      await gate.future;
      final copy = http.Request(request.method, request.url)..headers.addAll(request.headers);
      return http.Response.fromStream(await gitea.client.send(copy));
    });
    await tester.pumpWidget(app(GiteaVaultForm(existing: giteaVault(fingerprint: 'AA:BB')), client: held));
    await tester.pumpAndSettle();
    expect(saveButton(tester).onPressed, isNotNull);

    await tester.tap(find.text('Trust again'));
    await tester.pump();

    expect(saveButton(tester).onPressed, isNull, reason: 'the fingerprint is still being checked');

    gate.complete();
    await tester.pumpAndSettle();

    expect(saveButton(tester).onPressed, isNotNull);
  });

  testWidgets('a failed re-trust shows the error next to the certificate', (tester) async {
    await secrets.write('g', 'token', gitea.validToken);
    gitea.throwOnRequest = const SocketException('connection refused');
    await tester.pumpWidget(app(GiteaVaultForm(existing: giteaVault(fingerprint: 'AA:BB'))));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Trust again'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Could not reach'), findsOneWidget);
  });

  test('the descriptor renders the location line', () {
    final vault = Vault(
      id: 'g',
      name: 'G',
      location: const VaultLocation.remote(
        kind: 'gitea',
        settings: {
          'base_url': 'https://git.test',
          'owner': 'alice',
          'repo': 'budget',
          'repo_id': 42,
          'branch': 'main',
          'folder': 'budget',
        },
        secretNames: ['token'],
      ),
      createdAt: created,
    );
    expect(vaultKindFor(vault), same(giteaVaultKind));
    expect(giteaVaultKind.label(enL10n), 'Gitea / Forgejo');
    expect(giteaVaultKind.icon, Icons.dns_rounded);
    expect(vaultKindFor(vault).locationLine(vault, enL10n), 'git.test · alice/budget/budget');
    expect(
      giteaVaultKind.notice(vault, DateTime.utc(2026, 12, 9), enL10n, AppFormats('en')),
      isNull,
    );
    expect(vaultKinds.map((k) => k.kind), ['local', 'gitlab', 'gitea', 'github']);
  });
}
