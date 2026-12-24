import 'dart:async';
import 'dart:io' show FileSystemException;

import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/providers/all_periods_provider.dart';
import 'package:flatplan/src/providers/current_period_provider.dart';
import 'package:flatplan/src/providers/repository_provider.dart';
import 'package:flatplan/src/providers/save_notice_provider.dart';
import 'package:flatplan/src/storage/period_lineage.dart';
import 'package:flatplan/src/storage/period_repository.dart';
import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hooks_riverpod/misc.dart';

Period _december() => Period(
  id: 'p1',
  name: 'December',
  startDate: DateTime(2026, 12, 1),
  baseCurrency: 'EUR',
  lastModified: DateTime(2026, 12, 24, 9),
);

/// Refuses writes while [failWrites] is set, as a read-only folder does.
class _RefusingWorkspace extends MemoryWorkspace {
  bool failWrites = false;

  @override
  Future<bool> writeStringIf(
    String name,
    String content, {
    required String? expected,
  }) => failWrites
      ? Future.error(const FileSystemException('Permission denied'))
      : super.writeStringIf(name, content, expected: expected);
}

void main() {
  // A build invalidated while it waits for the repository, which arrives
  // before the rebuild runs: Riverpod still reports the ref as mounted
  // then. A subscription that build made would outlive it and, on the next
  // event, act on a disposed ref.
  final providers = <String, ProviderBase<Object?>>{
    'periodLoadResultProvider': periodLoadResultProvider,
    'unsavedEditsProvider': unsavedEditsProvider,
    'currentPeriodProvider': currentPeriodProvider,
  };
  for (final MapEntry(key: name, value: provider) in providers.entries) {
    test('a superseded build of $name leaves no subscription behind', () async {
      final ws = _RefusingWorkspace();
      final repo = PeriodRepository(
        workspace: ws,
        retryDelay: (_) => const Duration(hours: 1),
      );
      await repo.savePeriod(_december());
      final gate = Completer<PeriodRepository>();
      final errors = <Object>[];

      await runZonedGuarded(() async {
        final container = ProviderContainer(
          overrides: [
            periodRepositoryProvider.overrideWith((ref) => gate.future),
          ],
        );
        addTearDown(container.dispose);
        container.listen(provider, (_, _) {});
        await pumpEventQueue();
        container.invalidate(provider);
        gate.complete(repo);
        await pumpEventQueue();
        await Future<void>.delayed(const Duration(milliseconds: 20));

        // Every event a period provider listens to: a save, a failed one.
        final loaded = (await repo.loadAllPeriods()).single;
        final renamed = markEdited(loaded, loaded.copyWith(name: 'Renamed'));
        await repo.savePeriod(renamed);
        ws.failWrites = true;
        await repo.saveLater(
          markEdited(renamed, renamed.copyWith(name: 'Again')),
          delay: Duration.zero,
        );
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }, (e, _) => errors.add(e));

      expect(errors, isEmpty);
    });
  }
}
