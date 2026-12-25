import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flatplan/src/components/vault_texts.dart';
import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/providers/all_periods_provider.dart';
import 'package:flatplan/src/providers/app_paths_provider.dart';
import 'package:flatplan/src/providers/current_period_provider.dart';
import 'package:flatplan/src/providers/open_vault_provider.dart';
import 'package:flatplan/src/providers/period_notifier_provider.dart';
import 'package:flatplan/src/providers/period_reload.dart';
import 'package:flatplan/src/providers/repository_provider.dart';
import 'package:flatplan/src/providers/vaults_provider.dart';
import 'package:flatplan/src/storage/app_paths.dart';
import 'package:flatplan/src/storage/period_lineage.dart';
import 'package:flatplan/src/storage/period_repository.dart';
import 'package:flatplan/src/storage/vault_access_problem.dart';
import 'package:flatplan/src/storage/vault_registry_service.dart';
import 'package:flatplan/src/storage/vault_resolver.dart';
import 'package:flatplan/src/storage/vault_secrets.dart';
import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flatplan/src/sync/github/github_provider.dart';
import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flatplan/src/sync/s3/s3_provider.dart';
import 'package:flatplan/src/sync/webdav/webdav_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:path/path.dart' as p;

import 'helpers/localized_app.dart';
import 'support/fake_vaults.dart';
import 'sync/in_memory_remote_store.dart';

void main() {
  late Directory tempDir;
  late AppPaths paths;
  late RemoteStoreRegistry stores;
  late InMemoryRemoteStore remote;
  late MemoryVaultSecrets secrets;
  late FakeVaults fakeVaults;
  late ProviderContainer container;
  final created = DateTime.utc(2026, 1, 1);

  Vault localVault(String id) => Vault(
    id: id,
    name: id,
    location: VaultLocation.local(path: p.join(tempDir.path, id)),
    createdAt: created,
  );

  Vault remoteVault() => Vault(
    id: 'r',
    name: 'Remote',
    location: const VaultLocation.remote(kind: 'memory'),
    createdAt: created,
  );

  ProviderContainer makeContainer(VaultRegistry registry) {
    fakeVaults = FakeVaults(registry);
    return ProviderContainer(
      overrides: [
        appPathsProvider.overrideWith((ref) async => paths),
        remoteStoreRegistryProvider.overrideWith((ref) => stores),
        vaultsProvider.overrideWith(() => fakeVaults),
        vaultResolverProvider.overrideWith(
          (ref) async => VaultResolver(
            paths: paths,
            remoteStores: stores,
            secrets: MemoryVaultSecrets(),
            useBookmarks: false,
            idleDelay: const Duration(milliseconds: 20),
            switchTimeout: const Duration(milliseconds: 200),
          ),
        ),
      ],
    );
  }

  /// Like [makeContainer] but with the real [Vaults] notifier over a seeded
  /// `vaults.json`, so `remove` runs its real cleanup.
  ProviderContainer makeContainerWithRealVaults(
    VaultRegistry registry, {
    Duration idleDelay = const Duration(milliseconds: 20),
    Duration switchTimeout = const Duration(milliseconds: 200),
  }) {
    File(paths.registryFile).parent.createSync(recursive: true);
    File(paths.registryFile).writeAsStringSync(jsonEncode(registry.toJson()));
    return ProviderContainer(
      overrides: [
        appPathsProvider.overrideWith((ref) async => paths),
        remoteStoreRegistryProvider.overrideWith((ref) => stores),
        vaultSecretsProvider.overrideWith((ref) => secrets),
        vaultRegistryServiceProvider.overrideWith(
          (ref) async => VaultRegistryService(
            paths: paths,
            readLegacy: () async => null,
            clearLegacy: () async {},
          ),
        ),
        vaultResolverProvider.overrideWith(
          (ref) async => VaultResolver(
            paths: paths,
            remoteStores: stores,
            secrets: secrets,
            useBookmarks: false,
            idleDelay: idleDelay,
            switchTimeout: switchTimeout,
          ),
        ),
      ],
    );
  }

  /// Waits for the open vault's first pull to land. The pull runs in the
  /// background after [openVaultProvider] resolves, and `lastPullAt` is
  /// published only once the mirror is written and the period providers
  /// invalidated. A fixed delay raced it on a loaded CI runner.
  Future<void> pullLanded() async {
    final deadline = DateTime.now().add(const Duration(seconds: 5));
    while (container.read(currentSyncStatusProvider)?.lastPullAt == null) {
      if (DateTime.now().isAfter(deadline)) {
        fail('the first pull did not land within 5 s');
      }
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
  }

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('flatplan_open_');
    paths = AppPaths(appSupportDir: p.join(tempDir.path, 'support'));
    stores = RemoteStoreRegistry();
    secrets = MemoryVaultSecrets();
    remote = InMemoryRemoteStore();
    stores.register('memory', (location, secrets) async => remote);
    Directory(p.join(tempDir.path, 'a')).createSync();
    Directory(p.join(tempDir.path, 'b')).createSync();
  });

  tearDown(() {
    container.dispose();
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  test('the registry opens GitLab and Gitea / Forgejo vaults', () {
    container = ProviderContainer();
    final registry = container.read(remoteStoreRegistryProvider);

    expect(registry.supports('gitlab'), isTrue);
    expect(registry.supports('gitea'), isTrue);
  });

  test('registry opens GitHub vaults', () {
    container = ProviderContainer();
    final registry = container.read(remoteStoreRegistryProvider);

    expect(registry.supports('github'), isTrue);
    expect(registry.factoryFor('github'), same(gitHubStoreFactory));
  });

  test('registry opens S3 vaults', () {
    container = ProviderContainer();
    final registry = container.read(remoteStoreRegistryProvider);

    expect(registry.supports('s3'), isTrue);
    expect(registry.factoryFor('s3'), same(s3StoreFactory));
  });

  test('registry opens WebDAV vaults', () {
    container = ProviderContainer();
    final registry = container.read(remoteStoreRegistryProvider);

    expect(registry.supports('webdav'), isTrue);
    expect(registry.factoryFor('webdav'), same(webDavStoreFactory));
  });

  test('opens the selected vault and builds a repository over it', () async {
    container = makeContainer(
      VaultRegistry(lastSelectedVaultId: 'a', vaults: [localVault('a'), localVault('b')]),
    );

    final open = await container.read(openVaultProvider.future);
    final repo = await container.read(periodRepositoryProvider.future);

    expect(open.vault.id, 'a');
    expect(repo.workspace.displayPath, p.join(tempDir.path, 'a'));
  });

  test('selecting another vault re-opens and rebuilds the repository',
      () async {
    container = makeContainer(
      VaultRegistry(lastSelectedVaultId: 'a', vaults: [localVault('a'), localVault('b')]),
    );
    container.listen(periodRepositoryProvider, (_, _) {});
    await container.read(periodRepositoryProvider.future);

    await container.read(vaultsProvider.notifier).select('b');

    final repo = await container.read(periodRepositoryProvider.future);
    expect(repo.workspace.displayPath, p.join(tempDir.path, 'b'));
  });

  test('a vault with an access error makes the repository unavailable',
      () async {
    final missing = Vault(
      id: 'm',
      name: 'Missing',
      location: VaultLocation.local(path: p.join(tempDir.path, 'gone')),
      createdAt: created,
    );
    container = makeContainer(VaultRegistry(lastSelectedVaultId: 'm', vaults: [missing]));

    final open = await container.read(openVaultProvider.future);

    expect(open.accessError, isA<VaultFolderMissing>());
    await expectLater(
      container.read(periodRepositoryProvider.future),
      throwsA(isA<VaultUnavailable>().having((e) => e.problem, 'problem', open.accessError)),
    );
  });

  test('a vault with neither workspace nor reason still says it cannot open',
      () async {
    final nothing = localVault('n');
    container = ProviderContainer(
      overrides: [
        openVaultProvider.overrideWith((ref) async => OpenVault(vault: nothing)),
      ],
    );

    await expectLater(
      container.read(periodRepositoryProvider.future),
      throwsA(
        isA<VaultUnavailable>()
            .having((e) => e.problem, 'problem', const VaultOpenFailed())
            // Fix 6: it used to read "The vault could not be opened."
            .having(
              (e) => vaultAccessProblemText(enL10n, e.problem),
              'text',
              'This vault could not be opened.',
            ),
      ),
    );
  });

  test('a remote vault pulls on open and publishes its status', () async {
    remote.seed('x.yaml', 'x');
    container = makeContainer(VaultRegistry(lastSelectedVaultId: 'r', vaults: [remoteVault()]));

    final open = await container.read(openVaultProvider.future);
    await pullLanded();

    expect(await open.workspace!.readString('x.yaml'), 'x');
    expect(container.read(currentSyncStatusProvider), isNotNull);
    expect(container.read(currentSyncStatusProvider)!.lastPullAt, isNotNull);
  });

  test('periods pulled after a remote vault opens show up without a switch', () async {
    // Serialise a real period the way the repository writes it.
    final scratch = MemoryWorkspace();
    await PeriodRepository(workspace: scratch).savePeriod(
      Period(
        id: 'p1',
        name: 'September 2026',
        startDate: DateTime(2026, 9, 1),
        baseCurrency: 'EUR',
        lastModified: DateTime(2026, 9, 1),
      ),
    );
    final fileName = (await scratch.listFiles()).single;
    remote.seed(fileName, await scratch.readString(fileName));
    container = makeContainer(VaultRegistry(lastSelectedVaultId: 'r', vaults: [remoteVault()]));

    // The UI holds these alive from the first frame, before the pull lands.
    container.listen(allPeriodsProvider, (_, _) {});
    container.listen(currentPeriodProvider, (_, _) {});
    await container.read(openVaultProvider.future);
    await pullLanded();

    final periods = await container.read(allPeriodsProvider.future);
    expect(periods.map((p) => p.id), ['p1']);
    expect((await container.read(currentPeriodProvider.future))?.id, 'p1');
  });

  test('switching away from a remote vault flushes its pending changes',
      () async {
    container = makeContainer(
      VaultRegistry(lastSelectedVaultId: 'r', vaults: [remoteVault(), localVault('a')]),
    );
    container.listen(openVaultProvider, (_, _) {});
    final open = await container.read(openVaultProvider.future);
    await open.workspace!.writeString('new.yaml', 'n');

    await container.read(vaultsProvider.notifier).select('a');
    await container.read(openVaultProvider.future);
    // The farewell push runs after the switch; under a loaded test run it
    // can take longer than a fixed pause.
    for (var i = 0; i < 40; i++) {
      if ((await remote.listTree()).containsKey('new.yaml')) break;
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }

    expect((await remote.listTree()).keys, contains('new.yaml'));
  });

  test('switching away from a remote vault pushes an edit still waiting '
      'for its debounce', () async {
    container = makeContainer(
      VaultRegistry(
        lastSelectedVaultId: 'r',
        vaults: [remoteVault(), localVault('a')],
      ),
    );
    container.listen(periodRepositoryProvider, (_, _) {});
    final repo = await container.read(periodRepositoryProvider.future);
    await repo.savePeriod(
      Period(
        id: 'p1',
        name: 'September 2026',
        startDate: DateTime(2026, 9, 1),
        baseCurrency: 'EUR',
        lastModified: DateTime(2026, 9, 1),
      ),
    );
    final saved = (await repo.loadAllPeriods()).single;
    repo.saveLater(markEdited(saved, saved.copyWith(baseCurrency: 'CZK')));

    await container.read(vaultsProvider.notifier).select('a');
    await container.read(openVaultProvider.future);
    String? pushed;
    for (var i = 0; i < 40; i++) {
      final tree = await remote.listTree();
      pushed = tree.isEmpty ? null : (await remote.read(tree.keys.single)).content;
      if (pushed != null && pushed.contains('CZK')) break;
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }

    expect(pushed, contains('CZK'));
  });

  test('a vault open that a newer one replaced while it ran leaves no '
      'scheduler running', () async {
    // The replaced open gets a remote of its own, so a pull it should not
    // make shows there and nowhere else.
    final replaced = InMemoryRemoteStore();
    final gate = Completer<void>();
    var opens = 0;
    stores.register('gated', (location, secrets) async {
      opens++;
      if (opens > 1) return remote;
      await gate.future;
      return replaced;
    });
    container = makeContainer(
      VaultRegistry(
        lastSelectedVaultId: 'g',
        vaults: [
          Vault(
            id: 'g',
            name: 'Gated',
            location: const VaultLocation.remote(kind: 'gated'),
            createdAt: created,
          ),
        ],
      ),
    );
    // Nothing listens yet, so nothing rebuilds the provider at once after
    // the invalidation below: the replaced open finishes before that, while
    // its ref still reads as mounted.
    unawaited(
      container.read(openVaultProvider.future).then((_) {}, onError: (_) {}),
    );
    await Future<void>.delayed(const Duration(milliseconds: 20));

    // A check on focus: the open still running is replaced.
    container.invalidate(openVaultProvider);
    gate.complete();
    await Future<void>.delayed(const Duration(milliseconds: 200));
    container.listen(openVaultProvider, (_, _) {});
    await container.read(openVaultProvider.future);
    expect(opens, 2);
    await pullLanded();

    expect(
      replaced.calls,
      isEmpty,
      reason: 'the replaced open pulled with a scheduler of its own',
    );
  });

  test('switching to a local vault clears the sync status', () async {
    container = makeContainer(
      VaultRegistry(
        lastSelectedVaultId: 'r',
        vaults: [remoteVault(), localVault('a')],
      ),
    );
    container.listen(openVaultProvider, (_, _) {});
    await container.read(openVaultProvider.future);
    expect(container.read(currentSyncStatusProvider), isNotNull);

    await container.read(vaultsProvider.notifier).select('a');
    await container.read(openVaultProvider.future);
    await Future<void>.delayed(const Duration(milliseconds: 100));

    expect(container.read(currentSyncStatusProvider), isNull);
  });

  test('a debounced save lands in the vault that was open when it was made',
      () async {
    container = makeContainer(
      VaultRegistry(
        lastSelectedVaultId: 'a',
        vaults: [localVault('a'), localVault('b')],
      ),
    );
    container.listen(periodRepositoryProvider, (_, _) {});
    final repo = await container.read(periodRepositoryProvider.future);
    await repo.savePeriod(
      Period(
        id: 'p1',
        name: 'September 2026',
        startDate: DateTime(2026, 9, 1),
        baseCurrency: 'EUR',
        lastModified: DateTime(2026, 9, 1),
        categories: [
          Category(
            id: 'c1',
            name: 'Groceries',
            type: CategoryType.optionalExpense,
            limit: 500,
          ),
        ],
      ),
    );

    // The notifier must stay alive across the switch, like the open screen.
    container.listen(periodProvider('p1'), (_, _) {});
    await container.read(periodProvider('p1').future);

    container.read(periodProvider('p1').notifier).addFactExpense(
      'c1',
      FactExpense(id: 'f1', amount: 42, timestamp: DateTime(2026, 9, 10)),
    );
    // Switch vaults inside the 500 ms debounce window.
    await container.read(vaultsProvider.notifier).select('b');
    await Future<void>.delayed(const Duration(milliseconds: 800));

    final inA = Directory(p.join(tempDir.path, 'a'))
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.yaml'))
        .toList();
    final inB = Directory(p.join(tempDir.path, 'b'))
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.yaml'))
        .toList();

    expect(inA, hasLength(1));
    expect(inA.single.readAsStringSync(), contains('f1'));
    expect(inB, isEmpty, reason: 'the edit belongs to the vault it was made in');
  });

  test('removing the open remote vault pushes its pending change first',
      () async {
    container = makeContainerWithRealVaults(
      VaultRegistry(
        lastSelectedVaultId: 'r',
        vaults: [remoteVault(), localVault('a')],
      ),
    );
    container.listen(openVaultProvider, (_, _) {});
    final open = await container.read(openVaultProvider.future);
    await open.workspace!.writeString('new.yaml', 'n');

    await container.read(vaultsProvider.notifier).remove('r');
    await Future<void>.delayed(const Duration(milliseconds: 100));

    expect((await remote.listTree()).keys, contains('new.yaml'));
    expect(Directory(paths.privateAreaFor('r')).existsSync(), isFalse);
  });

  /// Opens the remote vault `r` (beside a local `a`) with the real
  /// [Vaults] notifier, saves one period, and returns the repository and
  /// that period as read back.
  Future<(PeriodRepository, Period)> openRemoteWithPeriod({
    Duration idleDelay = const Duration(milliseconds: 20),
    Duration switchTimeout = const Duration(milliseconds: 200),
  }) async {
    container = makeContainerWithRealVaults(
      VaultRegistry(
        lastSelectedVaultId: 'r',
        vaults: [remoteVault(), localVault('a')],
      ),
      idleDelay: idleDelay,
      switchTimeout: switchTimeout,
    );
    container.listen(periodRepositoryProvider, (_, _) {});
    final repo = await container.read(periodRepositoryProvider.future);
    await repo.savePeriod(
      Period(
        id: 'p1',
        name: 'September 2026',
        startDate: DateTime(2026, 9, 1),
        baseCurrency: 'EUR',
        lastModified: DateTime(2026, 9, 1),
      ),
    );
    return (repo, (await repo.loadAllPeriods()).single);
  }

  Future<String> pushedContent() async {
    final pushed = await remote.listTree();
    expect(pushed, hasLength(1));
    return (await remote.read(pushed.keys.single)).content;
  }

  test('removing the open remote vault pushes an edit still waiting for its '
      'debounce', () async {
    final (repo, saved) = await openRemoteWithPeriod();
    repo.saveLater(markEdited(saved, saved.copyWith(baseCurrency: 'CZK')));

    await container.read(vaultsProvider.notifier).remove('r');

    expect(await pushedContent(), contains('CZK'));
    expect(Directory(paths.privateAreaFor('r')).existsSync(), isFalse);
  });

  test('during the farewell push of a removal the vault still reads, and an '
      'edit made then goes out too', () async {
    // The period is left for the farewell push: an idle push that got to it
    // first would leave the removal nothing to send, and it would be over
    // before the edit. The timeout must not end that push either.
    final (repo, saved) = await openRemoteWithPeriod(
      idleDelay: const Duration(minutes: 1),
      switchTimeout: const Duration(seconds: 20),
    );
    await pullLanded();
    // The sidebar's list, read again on every save.
    final listed = <AsyncValue<List<Period>>>[];
    container.listen(allPeriodsProvider, (_, next) => listed.add(next));
    await container.read(allPeriodsProvider.future);

    // The farewell push is slow; the periods are read again meanwhile (a
    // pull, a check on focus), and the person edits on.
    final pushStarted = Completer<void>();
    final pushing = Completer<void>();
    remote.onListTree = () {
      if (!pushStarted.isCompleted) pushStarted.complete();
      return pushing.future;
    };
    final removing = container.read(vaultsProvider.notifier).remove('r');
    await pushStarted.future;
    reloadPeriods(container.invalidate);
    await container.read(allPeriodsProvider.future);
    repo.saveLater(markEdited(saved, saved.copyWith(baseCurrency: 'CZK')));
    remote.onListTree = null;
    pushing.complete();
    await removing;

    expect(
      listed.where((value) => value.hasError),
      isEmpty,
      reason: 'the vault being removed still answered while it was open',
    );
    expect(await pushedContent(), contains('CZK'));
    expect(Directory(paths.privateAreaFor('r')).existsSync(), isFalse);
  });

  test('removing a remote vault after switching away waits for its outgoing '
      'push, so its mirror is never read as deleted files', () async {
    remote.seed('december.yaml', 'synced');
    container = makeContainerWithRealVaults(
      VaultRegistry(
        lastSelectedVaultId: 'r',
        vaults: [remoteVault(), localVault('a')],
      ),
    );
    container.listen(openVaultProvider, (_, _) {});
    final open = await container.read(openVaultProvider.future);
    await pullLanded();
    // The outgoing push hangs on its listing, past the flush timeout. Set
    // before the edit: on a loaded machine the write can outlast the idle
    // delay, and the push would run ungated.
    final gate = Completer<void>();
    remote.onListTree = () => gate.future;
    await open.workspace!.writeString('december.yaml', 'edited');

    await container.read(vaultsProvider.notifier).select('a');
    await container.read(openVaultProvider.future);
    var removed = false;
    final removing = container.read(vaultsProvider.notifier).remove('r').then((_) => removed = true);
    await Future<void>.delayed(const Duration(milliseconds: 400));

    expect(removed, isFalse);
    expect(File(p.join(paths.mirrorFor('r'), 'december.yaml')).existsSync(), isTrue);

    gate.complete();
    await removing;

    expect((await remote.read('december.yaml')).content, 'edited');
    expect(Directory(paths.privateAreaFor('r')).existsSync(), isFalse);
  });

  test('removing a remote vault whose push outlasts the flush deletes its '
      'mirror only once the push is done', () async {
    container = makeContainerWithRealVaults(
      VaultRegistry(
        lastSelectedVaultId: 'r',
        vaults: [remoteVault(), localVault('a')],
      ),
    );
    container.listen(openVaultProvider, (_, _) {});
    final open = await container.read(openVaultProvider.future);
    await pullLanded();
    final gate = Completer<void>();
    remote.onWriteBatch = () => gate.future;
    await open.workspace!.writeString('new.yaml', 'n');

    var removed = false;
    final removing = container.read(vaultsProvider.notifier).remove('r').then((_) => removed = true);
    // Longer than the 200 ms switch timeout: the flush has given up.
    await Future<void>.delayed(const Duration(milliseconds: 400));

    expect(removed, isFalse);
    expect(File(p.join(paths.mirrorFor('r'), 'new.yaml')).existsSync(), isTrue);

    gate.complete();
    await removing;

    expect((await remote.listTree()).keys, contains('new.yaml'));
    expect(Directory(paths.privateAreaFor('r')).existsSync(), isFalse);
  });
}
