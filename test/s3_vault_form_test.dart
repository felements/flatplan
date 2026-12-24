import 'dart:io' show HandshakeException;

import 'package:flatplan/l10n/formats.dart';
import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/providers/s3_connect_controller.dart';
import 'package:flatplan/src/providers/vaults_provider.dart';
import 'package:flatplan/src/storage/vault_secrets.dart';
import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flatplan/src/sync/s3/s3_api.dart';
import 'package:flatplan/src/sync/s3/s3_settings.dart';
import 'package:flatplan/src/views/s3_vault_form.dart';
import 'package:flatplan/src/views/vault_kinds.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/localized_app.dart';
import 'support/fake_vaults.dart';
import 'sync/s3/fake_s3.dart';

const markerId = '0123456789abcdef0123456789abcdef';

/// Records whether the vault's secret was already stored when the vault
/// was added, and which secret was stored when it was updated.
class _CheckingVaults extends FakeVaults {
  final MemoryVaultSecrets secrets;
  bool? secretFirst;
  String? secretAtUpdate;

  _CheckingVaults(super.registry, this.secrets);

  @override
  Future<void> add(Vault vault) {
    secretFirst = secrets.values.keys.any((k) => k.contains(vault.id));
    return super.add(vault);
  }

  @override
  Future<void> updateVault(Vault vault) {
    secretAtUpdate =
        secrets.values[vaultSecretKey(vault.id, S3Settings.secretName)];
    return super.updateVault(vault);
  }
}

void main() {
  late FakeS3 s3;
  late MemoryVaultSecrets secrets;
  late _CheckingVaults vaults;

  /// The server's certificate: unpinned while null, else what a client
  /// must pin to get through; any other pin is rejected with this offer.
  CertificateRejected? serverCertificate;
  final created = DateTime.utc(2026, 1, 1);
  final home = Vault(
    id: 'home',
    name: 'Home',
    location: const VaultLocation.local(path: '/Users/me/budget'),
    createdAt: created,
  );

  setUp(() {
    s3 = FakeS3();
    secrets = MemoryVaultSecrets();
    serverCertificate = null;
  });

  Widget app(Widget child) {
    vaults = _CheckingVaults(
      VaultRegistry(lastSelectedVaultId: 'home', vaults: [home]),
      secrets,
    );
    return ProviderScope(
      overrides: [
        vaultsProvider.overrideWith(() => vaults),
        vaultSecretsProvider.overrideWith((ref) => secrets),
        s3ApiFactoryProvider.overrideWith((ref) {
          return ({required settings, required secret}) {
            final certificate = serverCertificate;
            final rejected =
                certificate != null &&
                settings.certFingerprint != certificate.fingerprint;
            return S3Api(
              client: rejected
                  ? MockClient(
                      (_) async => throw const HandshakeException('untrusted'),
                    )
                  : s3.client,
              settings: settings,
              secretAccessKey: secret,
              takeRejectedCertificate: () => rejected ? certificate : null,
            );
          };
        }),
      ],
      child: localizedApp(Scaffold(body: SingleChildScrollView(child: child))),
    );
  }

  Future<void> fill(WidgetTester tester, {String? secret}) async {
    await tester.enterText(
      find.byKey(const Key('s3-endpoint')),
      FakeS3.endpoint,
    );
    await tester.enterText(find.byKey(const Key('s3-region')), FakeS3.region);
    await tester.enterText(find.byKey(const Key('s3-bucket')), s3.bucket);
    await tester.enterText(find.byKey(const Key('s3-folder')), 'budget');
    await tester.enterText(
      find.byKey(const Key('s3-access-key-id')),
      s3.accessKeyId,
    );
    await tester.enterText(
      find.byKey(const Key('s3-secret')),
      secret ?? s3.secretAccessKey,
    );
  }

  Future<void> connect(WidgetTester tester) async {
    await fill(tester);
    await tester.tap(find.text('Connect'));
    await tester.pumpAndSettle();
  }

  testWidgets('starts with the connection fields and nothing to create yet', (
    tester,
  ) async {
    await tester.pumpWidget(app(const S3VaultForm()));
    await tester.pumpAndSettle();

    for (final key in [
      's3-endpoint',
      's3-region',
      's3-bucket',
      's3-folder',
      's3-access-key-id',
      's3-secret',
    ]) {
      expect(find.byKey(Key(key)), findsOneWidget, reason: key);
    }
    final endpoint = tester
        .widget<TextField>(find.byKey(const Key('s3-endpoint')))
        .decoration!;
    expect(endpoint.labelText, 'Endpoint');
    expect(endpoint.hintText, 'https://s3.eu-central-1.amazonaws.com');
    expect(endpoint.helperText, 'http:// is allowed for internal servers.');
    expect(
      tester.widget<TextField>(find.byKey(const Key('s3-secret'))).obscureText,
      isTrue,
    );
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('s3-folder')))
          .controller!
          .text,
      'budget',
    );
    expect(find.text('Path style (endpoint/bucket)'), findsOneWidget);
    expect(find.text('Create vault'), findsNothing);
    expect(find.byKey(const Key('s3-name')), findsNothing);
  });

  testWidgets(
    'the help names where to find the endpoint and the key on each service',
    (tester) async {
      await tester.pumpWidget(app(const S3VaultForm()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Where to find these'));
      await tester.pumpAndSettle();

      expect(find.textContaining('s3:ListBucket'), findsOneWidget);
      expect(find.textContaining('Cloudflare R2'), findsOneWidget);
      expect(find.textContaining('Backblaze B2'), findsOneWidget);
      expect(find.textContaining('Garage, SeaweedFS, MinIO'), findsOneWidget);
      expect(find.textContaining('lifecycle rule expire'), findsOneWidget);
    },
  );

  testWidgets(
    'leaving the endpoint fills the region it names and the addressing follows it',
    (tester) async {
      await tester.pumpWidget(app(const S3VaultForm()));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('s3-endpoint')),
        'https://s3.eu-central-1.amazonaws.com',
      );
      await tester.tap(find.byKey(const Key('s3-bucket')));
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<TextField>(find.byKey(const Key('s3-region')))
            .controller!
            .text,
        'eu-central-1',
      );
      expect(
        find.text('Virtual-hosted style (bucket.endpoint)'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Connect shows the folder check, the other files, the name and Create',
    (tester) async {
      s3
        ..put('budget/2026-09-september.yaml', 'a')
        ..put('budget/current_stats.md', 's');
      await tester.pumpWidget(app(const S3VaultForm()));
      await tester.pumpAndSettle();
      await connect(tester);

      expect(find.text('Connected'), findsOneWidget);
      expect(find.text('1 period file found'), findsOneWidget);
      expect(
        find.text(
          'The folder also holds 1 other file, which will be synced too.',
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining(
          'does not check for changes made at the same moment',
        ),
        findsNothing,
      );
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('s3-name')))
            .controller!
            .text,
        'budget',
      );
      expect(find.text('Create vault'), findsOneWidget);
    },
  );

  testWidgets('a server that does not check conditions says so before Create', (
    tester,
  ) async {
    s3.conditions = ConditionSupport.ignored;
    await tester.pumpWidget(app(const S3VaultForm()));
    await tester.pumpAndSettle();
    await connect(tester);

    expect(
      find.text(
        'This server does not check for changes made at the same moment. Avoid editing the same period on two '
        'devices at once.',
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'Create stores the secret before the vault, with the marker and findings',
    (tester) async {
      await tester.pumpWidget(app(const S3VaultForm()));
      await tester.pumpAndSettle();
      await connect(tester);
      await tester.ensureVisible(find.text('Create vault'));
      await tester.tap(find.text('Create vault'));
      await tester.pumpAndSettle();

      final vault = vaults.added.single;
      expect(vaults.secretFirst, isTrue);
      expect(
        secrets.values[vaultSecretKey(vault.id, S3Settings.secretName)],
        s3.secretAccessKey,
      );
      final location = vault.location as RemoteVaultLocation;
      expect(location.kind, 's3');
      expect(location.secretNames, [S3Settings.secretName]);
      final settings = S3Settings.fromSettings(location.settings);
      expect(settings.markerId, matches(RegExp(r'^[0-9a-f]{32}$')));
      expect(settings.markerEtag, s3.etags['budget/.flatplan-vault']);
      expect(settings.putIfMatch, S3Condition.honoured);
      expect(location.settings.containsKey('secret_access_key'), isFalse);
      expect(location.settings.values, isNot(contains(s3.secretAccessKey)));
      expect(vault.name, 'budget');
    },
  );

  testWidgets('a read-only key keeps the form with its error', (tester) async {
    s3.denied['write'] = {'budget/'};
    await tester.pumpWidget(app(const S3VaultForm()));
    await tester.pumpAndSettle();
    await connect(tester);

    expect(
      find.textContaining('This key can read the folder but not write to it'),
      findsOneWidget,
    );
    expect(find.text('Create vault'), findsNothing);
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('s3-bucket')))
          .controller!
          .text,
      s3.bucket,
    );
  });

  testWidgets('a wrong secret is named under Connect', (tester) async {
    await tester.pumpWidget(app(const S3VaultForm()));
    await tester.pumpAndSettle();
    await fill(tester, secret: 'wrong');
    await tester.tap(find.text('Connect'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('The server did not accept the signature'),
      findsOneWidget,
    );
  });

  testWidgets('changing a field after Connect asks for Connect again', (
    tester,
  ) async {
    await tester.pumpWidget(app(const S3VaultForm()));
    await tester.pumpAndSettle();
    await connect(tester);
    await tester.enterText(find.byKey(const Key('s3-folder')), 'other');
    await tester.pumpAndSettle();

    expect(find.text('Connected'), findsNothing);
    expect(find.text('Create vault'), findsNothing);
  });

  group('the edit form', () {
    late Vault vault;

    setUp(() {
      final etag = s3.put('budget/.flatplan-vault', '$markerId\n');
      vault = Vault(
        id: 'v1',
        name: 'Family',
        location: VaultLocation.remote(
          kind: S3Settings.kind,
          settings: S3Settings(
            endpoint: FakeS3.endpoint,
            region: FakeS3.region,
            bucket: s3.bucket,
            folder: 'budget',
            addressing: S3Addressing.path,
            accessKeyId: 'AKIDOLD',
            markerId: markerId,
            markerEtag: etag,
          ).toSettings(),
          secretNames: const [S3Settings.secretName],
        ),
        createdAt: created,
      );
      secrets.values[vaultSecretKey('v1', S3Settings.secretName)] =
          'old-secret';
    });

    testWidgets('shows the location read-only and the stored key', (
      tester,
    ) async {
      await tester.pumpWidget(app(S3VaultForm(existing: vault)));
      await tester.pumpAndSettle();

      expect(find.text('s3.test · family-budget/budget'), findsOneWidget);
      expect(find.text('Region test-region-1 · path style'), findsOneWidget);
      expect(
        find.text('To use a different bucket or folder, create a new vault.'),
        findsOneWidget,
      );
      expect(find.text('Key stored'), findsOneWidget);
      expect(find.byKey(const Key('s3-endpoint')), findsNothing);
      expect(find.byKey(const Key('s3-secret')), findsNothing);
    });

    testWidgets('Replace key verifies the new key and saves it with its ID', (
      tester,
    ) async {
      await tester.pumpWidget(app(S3VaultForm(existing: vault)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Replace key'));
      await tester.pumpAndSettle();

      FilledButton save() => tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Save'),
      );
      expect(save().onPressed, isNull);

      await tester.enterText(
        find.byKey(const Key('s3-access-key-id')),
        s3.accessKeyId,
      );
      await tester.enterText(
        find.byKey(const Key('s3-secret')),
        s3.secretAccessKey,
      );
      await tester.tap(find.text('Connect'));
      await tester.pumpAndSettle();
      expect(save().onPressed, isNotNull);
      await tester.ensureVisible(find.text('Save'));
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      final saved = vaults.updated.single;
      final settings = S3Settings.fromSettings(
        (saved.location as RemoteVaultLocation).settings,
      );
      expect(settings.accessKeyId, s3.accessKeyId);
      expect(settings.markerId, markerId);
      expect(
        secrets.values[vaultSecretKey('v1', S3Settings.secretName)],
        s3.secretAccessKey,
      );
      // The new secret is stored before the settings naming its key ID, so
      // a crash between the two never pairs the new ID with the old secret.
      expect(vaults.secretAtUpdate, s3.secretAccessKey);
    });

    testWidgets('Trust again offers a changed certificate and saves the new '
        'pin, keeping the stored key', (tester) async {
      final pinned = vault.copyWith(
        location: (vault.location as RemoteVaultLocation).copyWith(
          settings: {
            ...(vault.location as RemoteVaultLocation).settings,
            'cert_fingerprint': 'AA:BB',
            'access_key_id': s3.accessKeyId,
          },
        ),
      );
      secrets.values[vaultSecretKey('v1', S3Settings.secretName)] =
          s3.secretAccessKey;
      serverCertificate = const CertificateRejected(
        host: 's3.test',
        subject: 'CN=s3.test',
        fingerprint: 'CC:DD',
      );
      await tester.pumpWidget(app(S3VaultForm(existing: pinned)));
      await tester.pumpAndSettle();
      expect(find.text('AA:BB'), findsOneWidget);

      await tester.tap(find.text('Trust again'));
      await tester.pumpAndSettle();
      expect(find.text('Trust this certificate?'), findsOneWidget);
      await tester.tap(find.text('Trust'));
      await tester.pumpAndSettle();

      expect(find.text('CC:DD'), findsOneWidget);
      await tester.ensureVisible(find.text('Save'));
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      final saved = vaults.updated.single.location as RemoteVaultLocation;
      expect(saved.settings['cert_fingerprint'], 'CC:DD');
      expect(saved.settings['access_key_id'], s3.accessKeyId);
      expect(
        secrets.values[vaultSecretKey('v1', S3Settings.secretName)],
        s3.secretAccessKey,
      );
    });

    testWidgets('a replacement key that sees another vault is refused', (
      tester,
    ) async {
      s3.put('budget/.flatplan-vault', 'ffffffffffffffffffffffffffffffff\n');
      await tester.pumpWidget(app(S3VaultForm(existing: vault)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Replace key'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('s3-access-key-id')),
        s3.accessKeyId,
      );
      await tester.enterText(
        find.byKey(const Key('s3-secret')),
        s3.secretAccessKey,
      );
      await tester.tap(find.text('Connect'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining(
          "This key reaches a different folder than the vault's",
        ),
        findsOneWidget,
      );
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Save'))
            .onPressed,
        isNull,
      );
    });
  });

  group('the vault kind', () {
    Vault s3Vault({S3Condition conditions = S3Condition.honoured}) => Vault(
      id: 'v',
      name: 'S3',
      location: VaultLocation.remote(
        kind: S3Settings.kind,
        settings: S3Settings(
          endpoint: 'https://s3.eu-central-1.amazonaws.com',
          region: 'eu-central-1',
          bucket: 'family',
          folder: '',
          addressing: S3Addressing.virtualHost,
          accessKeyId: 'AKID',
          putIfMatch: conditions,
          putIfNoneMatch: conditions,
          deleteIfMatch: conditions,
        ).toSettings(),
        secretNames: const [S3Settings.secretName],
      ),
      createdAt: created,
    );

    test('is listed, with its label, icon and location line', () {
      final kind = vaultKindFor(s3Vault());
      expect(vaultKinds, contains(s3VaultKind));
      expect(kind, same(s3VaultKind));
      expect(kind.label(enL10n), 'S3-compatible storage');
      expect(kind.icon, Icons.all_inbox_rounded);
      expect(
        kind.locationLine(s3Vault(), enL10n),
        's3.eu-central-1.amazonaws.com · family',
      );
    });

    test('the notice shows while any condition is not honoured', () {
      final formats = AppFormats('en');
      final now = DateTime(2026, 12, 24);
      expect(s3VaultKind.notice(s3Vault(), now, enL10n, formats), isNull);
      for (final condition in [S3Condition.ignored, S3Condition.refused]) {
        final notice = s3VaultKind.notice(
          s3Vault(conditions: condition),
          now,
          enL10n,
          formats,
        );
        expect(
          notice?.text,
          startsWith(
            'This server does not check for changes made at the same moment.',
          ),
        );
        expect(notice?.urgent, isFalse);
      }
    });
  });
}
