import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flatplan/l10n/formats.dart';
import 'package:flatplan/src/components/wizard_steps.dart';
import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/providers/app_paths_provider.dart';
import 'package:flatplan/src/providers/open_vault_provider.dart';
import 'package:flatplan/src/providers/vaults_provider.dart';
import 'package:flatplan/src/providers/webdav_connect_controller.dart';
import 'package:flatplan/src/storage/app_paths.dart';
import 'package:flatplan/src/storage/vault_resolver.dart';
import 'package:flatplan/src/storage/vault_secrets.dart';
import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flatplan/src/sync/conflict_policy.dart';
import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flatplan/src/sync/retiring_schedulers.dart';
import 'package:flatplan/src/sync/sync_engine.dart';
import 'package:flatplan/src/sync/sync_journal.dart';
import 'package:flatplan/src/sync/sync_scheduler.dart';
import 'package:flatplan/src/sync/webdav/webdav_api.dart';
import 'package:flatplan/src/sync/webdav/webdav_settings.dart';
import 'package:flatplan/src/views/vault_kinds.dart';
import 'package:flatplan/src/views/webdav_vault_form.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'helpers/failing_vault_secrets.dart';
import 'helpers/forward_request.dart';
import 'helpers/localized_app.dart';
import 'support/fake_vaults.dart';
import 'sync/in_memory_remote_store.dart';
import 'sync/webdav/fake_webdav.dart';

/// Holds every vault's retiring schedulers busy until [gate] completes.
class _GatedRetiring extends RetiringSchedulers {
  final gate = Completer<void>();
  final List<String> waitedFor = [];

  @override
  Future<void> whenIdle(String vaultId) {
    waitedFor.add(vaultId);
    return gate.future;
  }
}

const storedMarker = '.flatplan-vault-aaaaaaaaaaaaaaaa';

void main() {
  late FakeWebDav server;
  late FakeVaults fakeVaults;
  late MemoryVaultSecrets secrets;
  late Directory tempDir;
  final created = DateTime.utc(2026, 1, 1);
  final home = Vault(
    id: 'home',
    name: 'Home',
    location: const VaultLocation.local(path: '/Users/me/budget'),
    createdAt: created,
  );

  Vault webDavVault({String? fingerprint}) => Vault(
    id: 'w',
    name: 'Budget',
    location: VaultLocation.remote(
      kind: 'webdav',
      settings: {
        'url': server.url,
        'username': 'alice',
        'marker': storedMarker,
        'cert_fingerprint': ?fingerprint,
      },
      secretNames: const ['password'],
    ),
    createdAt: created,
  );

  Widget app(
    Widget child, {
    CertificateRejected? offer,
    VaultSecrets? secretsOverride,
    http.Client? client,
    RetiringSchedulers? retiring,
    OpenVault? open,
  }) {
    fakeVaults = FakeVaults(VaultRegistry(lastSelectedVaultId: 'home', vaults: [home]));
    var offered = false;
    return ProviderScope(
      overrides: [
        vaultsProvider.overrideWith(() => fakeVaults),
        vaultSecretsProvider.overrideWith((ref) => secretsOverride ?? secrets),
        appPathsProvider.overrideWith((ref) async => AppPaths(appSupportDir: tempDir.path)),
        if (retiring != null) retiringSchedulersProvider.overrideWith((ref) => retiring),
        if (open != null) openVaultProvider.overrideWith((ref) async => open),
        webDavApiFactoryProvider.overrideWith(
          (ref) => ({required settings, required password}) => WebDavApi(
            client: client ?? server.client,
            username: settings.username,
            password: password,
            takeRejectedCertificate: () {
              if (offer == null || offered) return null;
              offered = true;
              return offer;
            },
          ),
        ),
      ],
      child: localizedApp(Scaffold(body: SingleChildScrollView(child: child))),
    );
  }

  setUp(() {
    server = FakeWebDav();
    secrets = MemoryVaultSecrets();
    tempDir = Directory.systemTemp.createTempSync('flatplan_webdav_form_');
  });

  tearDown(() => tempDir.deleteSync(recursive: true));

  Future<void> signIn(WidgetTester tester, {String? url}) async {
    await tester.enterText(find.byKey(const Key('webdav-url')), url ?? server.url);
    await tester.enterText(find.byKey(const Key('webdav-user')), 'alice');
    await tester.enterText(find.byKey(const Key('webdav-password')), 'app-password');
    await tester.tap(find.text('Connect'));
    await tester.pumpAndSettle();
  }

  FilledButton submitButton(WidgetTester tester, String label) =>
      tester.widget<FilledButton>(find.widgetWithText(FilledButton, label));

  testWidgets('starts on the sign-in step with address, user and password', (tester) async {
    await tester.pumpWidget(app(const WebDavVaultForm()));
    await tester.pumpAndSettle();

    final steps = tester.widget<WizardSteps>(find.byType(WizardSteps));
    expect(steps.labels, ['Sign in', 'Vault']);
    expect(steps.current, 0);
    final url = tester.widget<TextField>(find.byKey(const Key('webdav-url'))).decoration!;
    expect(url.labelText, 'Folder address');
    expect(url.hintText, 'https://cloud.example.com/remote.php/dav/files/alice/Budget');
    expect(url.helperText, 'http:// is allowed for internal servers.');
    expect(tester.widget<TextField>(find.byKey(const Key('webdav-user'))).decoration!.labelText, 'User name');
    final password = tester.widget<TextField>(find.byKey(const Key('webdav-password')));
    expect(password.decoration!.labelText, 'App password');
    expect(password.obscureText, isTrue);
    expect(find.text('Create vault'), findsNothing);
  });

  testWidgets('the help says where Nextcloud shows the address and the app password', (tester) async {
    await tester.pumpWidget(app(const WebDavVaultForm()));
    await tester.tap(find.text('Where to find the address'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('How to create an app password'));
    await tester.pumpAndSettle();

    expect(find.textContaining('"WebDAV URL"'), findsOneWidget);
    expect(find.textContaining('"Create new app password"'), findsOneWidget);
  });

  testWidgets('connecting without a password says so and sends nothing', (tester) async {
    await tester.pumpWidget(app(const WebDavVaultForm()));
    await tester.enterText(find.byKey(const Key('webdav-url')), server.url);
    await tester.enterText(find.byKey(const Key('webdav-user')), 'alice');
    await tester.tap(find.text('Connect'));
    await tester.pumpAndSettle();

    expect(find.text('Enter the app password.'), findsOneWidget);
    expect(server.requests, isEmpty);
  });

  testWidgets('signing in shows the folder and Create vault saves the vault', (tester) async {
    server.write('2026-12-december.yaml', 'a');
    await tester.pumpWidget(app(const WebDavVaultForm()));
    await tester.pumpAndSettle();

    await signIn(tester, url: 'nas.local/dav/Мой бюджет');

    expect(tester.widget<WizardSteps>(find.byType(WizardSteps)).current, 1);
    expect(find.byKey(const Key('webdav-url')), findsNothing);
    expect(find.text('nas.local · dav/Мой бюджет · signed in'), findsOneWidget);
    expect(find.text('1 period file found'), findsOneWidget);
    expect(find.text('2026-12-december'), findsOneWidget);
    expect(tester.widget<TextField>(find.byKey(const Key('webdav-name'))).controller!.text, 'Мой бюджет');

    await tester.tap(find.text('Create vault'));
    await tester.pumpAndSettle();

    final vault = fakeVaults.added.single;
    expect(vault.name, 'Мой бюджет');
    final location = vault.location as RemoteVaultLocation;
    expect(location.kind, 'webdav');
    expect(location.secretNames, ['password']);
    expect(location.settings['url'], server.url);
    expect(location.settings['username'], 'alice');
    final marker = location.settings['marker'] as String;
    expect(WebDavSettings.isMarkerName(marker), isTrue);
    expect(server.names, contains(marker));
    expect(location.settings.containsKey('cert_fingerprint'), isFalse);
    expect(await secrets.read(vault.id, 'password'), 'app-password');
  });

  testWidgets('a missing folder is offered for creation', (tester) async {
    server.folderExists = false;
    await tester.pumpWidget(app(const WebDavVaultForm()));
    await tester.pumpAndSettle();

    await signIn(tester);

    expect(find.text('This folder does not exist yet.'), findsOneWidget);
    expect(submitButton(tester, 'Create vault').onPressed, isNull);

    await tester.tap(find.byKey(const Key('webdav-create-folder')));
    await tester.pumpAndSettle();

    expect(server.folderExists, isTrue);
    expect(find.text('This folder is empty.'), findsOneWidget);
    expect(find.byKey(const Key('webdav-create-folder')), findsNothing);
    expect(submitButton(tester, 'Create vault').onPressed, isNotNull);
  });

  testWidgets('a redirect on the same host offers its address', (tester) async {
    server.answerOverride = (request) => request.url.path.startsWith('/old')
        ? http.Response('', 301, headers: {'location': server.url})
        : null;
    await tester.pumpWidget(app(const WebDavVaultForm()));
    await tester.pumpAndSettle();

    await signIn(tester, url: 'https://nas.local/old/');
    expect(find.text('This address redirects to ${server.url}.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('webdav-use-address')));
    await tester.pumpAndSettle();

    expect(find.text('nas.local · dav/Мой бюджет · signed in'), findsOneWidget);
  });

  testWidgets('a redirect to another host is only named', (tester) async {
    server.answerOverride = (_) => http.Response('', 302, headers: {'location': 'https://login.example/'});
    await tester.pumpWidget(app(const WebDavVaultForm()));
    await tester.pumpAndSettle();

    await signIn(tester);

    expect(find.text('This address redirects to https://login.example/.'), findsOneWidget);
    expect(find.byKey(const Key('webdav-use-address')), findsNothing);
  });

  testWidgets('a read-only account says so and stays on sign-in', (tester) async {
    server.readOnly = true;
    await tester.pumpWidget(app(const WebDavVaultForm()));
    await tester.pumpAndSettle();

    await signIn(tester);

    expect(find.text('This account can read the folder but not change files in it.'), findsOneWidget);
    expect(find.byKey(const Key('webdav-password')), findsOneWidget);
  });

  testWidgets('a probe leftover is named as a warning', (tester) async {
    server.answerOverride = (request) =>
        request.method == 'DELETE' &&
            request.url.pathSegments.last.endsWith('-a') &&
            request.headers['If-Match'] == null
        ? http.Response('', 500)
        : null;
    await tester.pumpWidget(app(const WebDavVaultForm()));
    await tester.pumpAndSettle();

    await signIn(tester);

    expect(find.textContaining('FlatPlan could not remove its test file .flatplan-check-'), findsOneWidget);
    expect(find.textContaining('You can delete it.'), findsOneWidget);
    expect(submitButton(tester, 'Create vault').onPressed, isNotNull);
  });

  testWidgets('a failed probe names both test files it left', (tester) async {
    // The server refuses a delete with the current tag, so the probe fails,
    // and its clean-up fails too.
    server.answerOverride = (request) {
      if (request.method != 'DELETE' || !request.url.pathSegments.last.startsWith('.flatplan-check-')) {
        return null;
      }
      final ifMatch = request.headers['If-Match'];
      if (ifMatch == null) return http.Response('', 500);
      return ifMatch == '"flatplan-never"' ? null : http.Response('', 412);
    };
    await tester.pumpWidget(app(const WebDavVaultForm()));
    await tester.pumpAndSettle();

    await signIn(tester);

    final line = find.textContaining('FlatPlan could not remove its test files .flatplan-check-');
    expect(line, findsOneWidget);
    final text = tester.widget<Text>(line).data!;
    expect(RegExp(r'\.flatplan-check-[0-9a-f]+-a, \.flatplan-check-[0-9a-f]+-b\. You can delete them\.$').hasMatch(text), isTrue, reason: text);
  });

  testWidgets('Back returns to sign-in', (tester) async {
    await tester.pumpWidget(app(const WebDavVaultForm()));
    await tester.pumpAndSettle();
    await signIn(tester);

    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('webdav-password')), findsOneWidget);
    expect(find.text('Create vault'), findsNothing);
  });

  group('edit', () {
    testWidgets('shows the location read-only and the stored password', (tester) async {
      await secrets.write('w', 'password', 'stored');
      await tester.pumpWidget(app(WebDavVaultForm(existing: webDavVault())));
      await tester.pumpAndSettle();

      expect(find.text('nas.local · dav/Мой бюджет'), findsOneWidget);
      expect(find.text('To use a different folder, create a new vault.'), findsOneWidget);
      expect(find.byKey(const Key('webdav-url')), findsNothing);
      expect(find.text('alice · The app password is stored.'), findsOneWidget);
      expect(find.text('Replace password'), findsOneWidget);
      expect(find.byType(WizardSteps), findsNothing);
      expect(find.text('Trust again'), findsNothing);
    });

    testWidgets('a rename saves without a request', (tester) async {
      await secrets.write('w', 'password', 'stored');
      await tester.pumpWidget(app(WebDavVaultForm(existing: webDavVault())));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('webdav-name')), 'Household');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      final updated = fakeVaults.updated.single;
      expect(updated.name, 'Household');
      expect((updated.location as RemoteVaultLocation).settings, webDavVault().location.settingsOrEmpty);
      expect(server.requests, isEmpty);
    });

    testWidgets('a replacement password is verified and saved', (tester) async {
      await secrets.write('w', 'password', 'old');
      server.write(storedMarker, 'FlatPlan vault');
      await tester.pumpWidget(app(WebDavVaultForm(existing: webDavVault())));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Replace password'));
      await tester.pumpAndSettle();
      expect(submitButton(tester, 'Save').onPressed, isNull, reason: 'a replacement must be verified first');
      expect(tester.widget<TextField>(find.byKey(const Key('webdav-user'))).controller!.text, 'alice');
      await tester.enterText(find.byKey(const Key('webdav-password')), 'new');
      await tester.tap(find.text('Connect'));
      await tester.pumpAndSettle();
      expect(submitButton(tester, 'Save').onPressed, isNotNull);

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(await secrets.read('w', 'password'), 'new');
      final saved = fakeVaults.updated.single.location as RemoteVaultLocation;
      expect(saved.settings['marker'], storedMarker);
    });

    testWidgets('a redirect while editing offers no address to use', (tester) async {
      await secrets.write('w', 'password', 'stored');
      server.answerOverride = (request) =>
          http.Response('', 301, headers: {'location': 'https://${FakeWebDav.host}/elsewhere/'});
      await tester.pumpWidget(app(WebDavVaultForm(existing: webDavVault())));
      await tester.pumpAndSettle();
      // The sign-in part, where the offer would show, is open while a
      // password is being replaced.
      await tester.tap(find.text('Replace password'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Check folder'));
      await tester.pumpAndSettle();

      expect(find.text('This address redirects to https://${FakeWebDav.host}/elsewhere/.'), findsWidgets);
      expect(find.byKey(const Key('webdav-use-address')), findsNothing);
    });

    testWidgets('Trust again after a verified replacement keeps the new password', (tester) async {
      await secrets.write('w', 'password', 'old');
      server.write(storedMarker, 'FlatPlan vault');
      var handshakes = 0;
      const offer = CertificateRejected(host: FakeWebDav.host, subject: 'CN=nas', fingerprint: 'CC:DD');
      final client = MockClient((request) async {
        // The certificate changes once the replacement has been verified.
        if (request.headers['authorization'] != null && handshakes == 1) {
          handshakes++;
          throw const HandshakeException('untrusted');
        }
        return forward(server.client, request);
      });
      await tester.pumpWidget(
        app(WebDavVaultForm(existing: webDavVault(fingerprint: 'AA:BB')), offer: offer, client: client),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Replace password'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('webdav-password')), 'new');
      await tester.tap(find.text('Connect'));
      await tester.pumpAndSettle();
      handshakes = 1;
      final before = server.requests.length;

      await tester.tap(find.text('Trust again'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Trust'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Save'));
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      final basicNew = 'Basic ${base64Encode(utf8.encode('alice:new'))}';
      expect([for (final r in server.requests.skip(before)) r.headers['authorization']], everyElement(basicNew));
      expect(await secrets.read('w', 'password'), 'new');
      final saved = fakeVaults.updated.single.location as RemoteVaultLocation;
      expect(saved.settings['cert_fingerprint'], 'CC:DD');
    });

    testWidgets('a replacement for a folder without the marker is refused', (tester) async {
      await secrets.write('w', 'password', 'old');
      await tester.pumpWidget(app(WebDavVaultForm(existing: webDavVault())));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Replace password'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('webdav-user')), 'bob');
      await tester.enterText(find.byKey(const Key('webdav-password')), 'pw');
      await tester.tap(find.text('Connect'));
      await tester.pumpAndSettle();

      expect(
        find.text("This folder does not hold this vault's marker file. Use the account the vault was created with."),
        findsOneWidget,
      );
      expect(submitButton(tester, 'Save').onPressed, isNull);
      expect(server.sent('PUT'), isEmpty);
    });

    testWidgets('Check folder finds the marker', (tester) async {
      await secrets.write('w', 'password', 'stored');
      server
        ..write(storedMarker, 'FlatPlan vault')
        ..write('2026-12-december.yaml', 'a');
      await tester.pumpWidget(app(WebDavVaultForm(existing: webDavVault())));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Check folder'));
      await tester.pumpAndSettle();

      expect(find.text("The folder holds this vault's marker file."), findsOneWidget);
      expect(find.text('1 period file found'), findsOneWidget);
      expect(find.text('Use this folder for this vault'), findsNothing);
    });

    /// A closed vault whose folder lost its marker, with a synced
    /// December in the mirror and the journal.
    AppPaths markerLostVault() {
      server.write('2026-12-december.yaml', 'a');
      final paths = AppPaths(appSupportDir: tempDir.path);
      final mirror = Directory(paths.mirrorFor('w'))..createSync(recursive: true);
      File(p.join(mirror.path, '2026-12-december.yaml')).writeAsStringSync('a');
      File(paths.journalFor('w')).writeAsStringSync(
        jsonEncode({
          'version': 1,
          'baseline': {
            '2026-12-december.yaml': {'version': '"old"', 'content_hash': 'h'},
          },
          'dirty': <String>[],
        }),
      );
      return paths;
    }

    Map<String, dynamic> journalOnDisk(AppPaths paths) =>
        jsonDecode(File(paths.journalFor('w')).readAsStringSync()) as Map<String, dynamic>;

    Future<void> useThisFolder(WidgetTester tester) async {
      await tester.tap(find.text('Check folder'));
      await tester.pumpAndSettle();
      expect(find.text("The folder does not hold this vault's marker file."), findsOneWidget);

      await tester.tap(find.text('Use this folder for this vault'));
      await tester.pumpAndSettle();
      expect(find.text("Saving makes this folder the vault's folder again."), findsOneWidget);
    }

    /// Pumps until [done], for at most 5 s: the save reads and writes the
    /// journal on disk, which a loaded test run can slow down a lot.
    Future<void> saveUntil(WidgetTester tester, bool Function() done) async {
      await tester.runAsync(() async {
        for (var i = 0; i < 250 && !done(); i++) {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          await tester.pump();
        }
      });
    }

    testWidgets('Use this folder resets the sync before it saves the new marker', (tester) async {
      await secrets.write('w', 'password', 'stored');
      final paths = markerLostVault();
      await tester.pumpWidget(app(WebDavVaultForm(existing: webDavVault())));
      await tester.pumpAndSettle();
      await useThisFolder(tester);
      Map<String, dynamic>? journalAtUpdate;
      fakeVaults.onUpdate = (_) => journalAtUpdate = journalOnDisk(paths);

      await tester.tap(find.text('Save'));
      await saveUntil(tester, () => fakeVaults.updated.isNotEmpty);
      await tester.pumpAndSettle();

      final saved = fakeVaults.updated.single.location as RemoteVaultLocation;
      final marker = saved.settings['marker'] as String;
      expect(marker, isNot(storedMarker));
      expect(server.names, contains(marker));
      expect(journalAtUpdate, isNotNull);
      expect(journalAtUpdate!['baseline'], isEmpty, reason: 'reset before the vault points at the folder');
      expect(journalAtUpdate!['dirty'], ['2026-12-december.yaml']);
    });

    testWidgets('Use this folder waits for a sync the vault left running before it resets', (tester) async {
      await secrets.write('w', 'password', 'stored');
      final paths = markerLostVault();
      final retiring = _GatedRetiring();
      await tester.pumpWidget(app(WebDavVaultForm(existing: webDavVault()), retiring: retiring));
      await tester.pumpAndSettle();
      await useThisFolder(tester);

      await tester.tap(find.text('Save'));
      await saveUntil(tester, () => retiring.waitedFor.isNotEmpty);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));

      expect(retiring.waitedFor, ['w']);
      expect(journalOnDisk(paths)['baseline'], isNotEmpty);
      expect(fakeVaults.updated, isEmpty);

      retiring.gate.complete();
      await saveUntil(tester, () => fakeVaults.updated.isNotEmpty);
      await tester.pumpAndSettle();

      expect(journalOnDisk(paths)['baseline'], isEmpty);
      expect(fakeVaults.updated, hasLength(1));
    });

    testWidgets('Use this folder on the open vault resets its journal in memory', (tester) async {
      await secrets.write('w', 'password', 'stored');
      final paths = markerLostVault();
      final journal = SyncJournal(filePath: paths.journalFor('w'))
        ..baseline['2026-12-december.yaml'] = const JournalEntry(version: '"old"', contentHash: 'h');
      final scheduler = SyncScheduler(
        engine: SyncEngine(
          mirror: MemoryWorkspace(files: {'2026-12-december.yaml': 'a'}),
          remote: InMemoryRemoteStore(),
          journal: journal,
          policy: periodConflictPolicy,
        ),
        onStatus: (_) {},
      );
      addTearDown(scheduler.dispose);
      final vault = webDavVault();
      await tester.pumpWidget(
        app(WebDavVaultForm(existing: vault), open: OpenVault(vault: vault, scheduler: scheduler)),
      );
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(tester.element(find.byType(WebDavVaultForm)));
      await tester.runAsync(() => container.read(openVaultProvider.future));
      await useThisFolder(tester);
      JournalEntry? baselineAtUpdate;
      fakeVaults.onUpdate = (_) => baselineAtUpdate = journal.baseline['2026-12-december.yaml'];

      await tester.tap(find.text('Save'));
      await saveUntil(tester, () => fakeVaults.updated.isNotEmpty);
      await tester.pumpAndSettle();

      expect(fakeVaults.updated, hasLength(1));
      expect(baselineAtUpdate, isNull);
      expect(journal.baseline, isEmpty);
      expect(journal.dirty, {'2026-12-december.yaml'});
    });

    testWidgets('a pinned vault shows its fingerprint and Trust again', (tester) async {
      await secrets.write('w', 'password', 'stored');
      await tester.pumpWidget(app(WebDavVaultForm(existing: webDavVault(fingerprint: 'AA:BB'))));
      await tester.pumpAndSettle();

      expect(find.text('Trusted certificate'), findsOneWidget);
      expect(find.text('AA:BB'), findsOneWidget);
      expect(find.text('Trust again'), findsOneWidget);
    });

    testWidgets('Trust again offers a changed certificate and saves the new pin', (tester) async {
      await secrets.write('w', 'password', 'stored');
      var calls = 0;
      final client = MockClient((request) async {
        if (++calls == 1) throw const HandshakeException('untrusted');
        return forward(server.client, request);
      });
      const offer = CertificateRejected(host: FakeWebDav.host, subject: 'CN=nas', fingerprint: 'CC:DD');
      await tester.pumpWidget(
        app(WebDavVaultForm(existing: webDavVault(fingerprint: 'AA:BB')), offer: offer, client: client),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Trust again'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Trust'));
      await tester.pumpAndSettle();

      expect(find.text('CC:DD'), findsOneWidget);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      final saved = fakeVaults.updated.single.location as RemoteVaultLocation;
      expect(saved.settings['cert_fingerprint'], 'CC:DD');
      expect(saved.settings['marker'], storedMarker);
    });

    testWidgets('an unreadable password says so and asks for one', (tester) async {
      await tester.pumpWidget(
        app(WebDavVaultForm(existing: webDavVault()), secretsOverride: ThrowingVaultSecrets()),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('The stored password could not be read:'), findsOneWidget);
      expect(find.byKey(const Key('webdav-password')), findsOneWidget);
      expect(submitButton(tester, 'Save').onPressed, isNull);
    });
  });

  test('the WebDAV kind is listed last, with its label, icon and location line', () {
    final vault = Vault(
      id: 'w',
      name: 'Budget',
      location: const VaultLocation.remote(
        kind: 'webdav',
        settings: {
          'url': 'https://cloud.example.com/remote.php/dav/files/alice/Budget/',
          'username': 'alice',
          'marker': storedMarker,
        },
        secretNames: ['password'],
      ),
      createdAt: created,
    );
    expect(vaultKindFor(vault), same(webDavVaultKind));
    expect(webDavVaultKind.label(enL10n), 'WebDAV / Nextcloud');
    expect(webDavVaultKind.icon, Icons.cloud_sync_rounded);
    expect(webDavVaultKind.locationLine(vault, enL10n), 'cloud.example.com · Budget');
    expect(webDavVaultKind.notice(vault, DateTime.utc(2026, 12, 24), enL10n, AppFormats('en')), isNull);
    expect(vaultKinds.last, same(webDavVaultKind));
  });
}

extension on VaultLocation {
  Map<String, dynamic> get settingsOrEmpty => switch (this) {
    RemoteVaultLocation(:final settings) => settings,
    LocalVaultLocation() => const {},
  };
}
