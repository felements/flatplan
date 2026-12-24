import 'dart:io';
import 'dart:ui' as ui;

import 'package:flatplan/l10n/app_localizations.dart';
import 'package:flatplan/main.dart';
import 'package:flatplan/src/app_fonts.dart';
import 'package:flatplan/src/components/period_save_banner.dart';
import 'package:flatplan/src/models/models.dart';
import 'package:flatplan/src/providers/open_vault_provider.dart';
import 'package:flatplan/src/providers/period_reload.dart';
import 'package:flatplan/src/providers/repository_provider.dart';
import 'package:flatplan/src/providers/vaults_provider.dart';
import 'package:flatplan/src/routing/app_router.dart';
import 'package:flatplan/src/storage/period_lineage.dart';
import 'package:flatplan/src/storage/period_repository.dart';
import 'package:flatplan/src/storage/vault_resolver.dart';
import 'package:flatplan/src/storage/vault_workspace.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_vaults.dart';

/// Every screen and the main dialogs, drawn in every shipped language with the
/// app's real fonts at the window sizes the spec names (1280×720, the Linux
/// runner's default, and 900×700): a translation must not make anything
/// overflow, be cut short by an ellipsis no tooltip completes, scroll out of
/// sight in a field too narrow for it, or break inside a word. Problems
/// English already has are a layout bug of their own and fail the English
/// run.
///
/// To look at the screens themselves, set `FLATPLAN_LAYOUT_SHOTS` to a folder:
/// the sweep then writes a PNG of every stop there, named by language, size
/// and stop (`flutter test test/translated_layout_test.dart --plain-name de`).

const _sizes = [Size(1280, 720), Size(900, 700)];

DateTime _day(int offset) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + offset);
}

/// A period around today with every kind of category the screens draw
/// differently: income, mandatory with planned payments (one overdue),
/// a daily allowance with a big-purchase threshold, and one over its limit.
Period _period() {
  final start = _day(-10);
  FactExpense fact(String id, double amount, int day, [String? text]) =>
      FactExpense(
        id: id,
        amount: amount,
        description: text,
        timestamp: _day(day),
      );
  return Period(
    id: 'p1',
    name: 'December 2026',
    startDate: start,
    baseCurrency: 'EUR',
    lastModified: start,
    categories: [
      Category(
        id: 'salary',
        name: 'Salary',
        type: CategoryType.income,
        limit: 3200,
        plannedExpenses: [
          PlannedExpense(
            id: 'pay',
            description: 'Monthly salary',
            amount: 3200,
            dueDate: DueDate.dayOfMonth(day: _day(3).day),
          ),
        ],
        factExpenses: [fact('s1', 1200, -9, 'advance')],
      ),
      Category(
        id: 'rent',
        name: 'Rent and utilities',
        type: CategoryType.mandatoryExpense,
        limit: 1400,
        plannedExpenses: [
          PlannedExpense(
            id: 'rent-p',
            description: 'Rent',
            amount: 1100,
            dueDate: DueDate.exact(date: _day(-3)),
          ),
          PlannedExpense(
            id: 'power',
            description: 'Electricity',
            amount: 90,
            dueDate: DueDate.exact(date: _day(5)),
            isCompleted: true,
          ),
        ],
        factExpenses: [fact('r1', 90, -2)],
      ),
      Category(
        id: 'groceries',
        name: 'Groceries',
        limit: 600,
        isDailyAllowance: true,
        bigPurchaseThreshold: 40,
        factExpenses: [
          fact('g1', 62, -9, 'weekly shop #food'),
          fact('g2', 8, -7, 'bread #food'),
          fact('g3', 71, -5, 'weekly shop #food'),
          fact('g4', 12, -2, 'fruit'),
        ],
      ),
      Category(
        id: 'fun',
        name: 'Restaurants',
        limit: 150,
        factExpenses: [
          fact('f1', 120, -6, 'dinner #friends'),
          fact('f2', 75, -1),
        ],
      ),
    ],
  );
}

Vault _vault(String id, String name, VaultLocation location) => Vault(
  id: id,
  name: name,
  location: location,
  createdAt: DateTime.utc(2026, 1, 1),
);

final _home = _vault(
  'home',
  'Home',
  const VaultLocation.local(path: '/home/me/FlatPlan'),
);
final _work = _vault(
  'work',
  'Work',
  const VaultLocation.local(path: '/home/me/Work'),
);

/// The vault the sweep draws: an in-memory folder that can be made to refuse
/// writes, as a full disk does.
class _SweepWorkspace extends MemoryWorkspace {
  bool failWrites = false;

  @override
  Future<void> writeString(String name, String content) => failWrites
      ? Future.error(const FileSystemException('No space left on device'))
      : super.writeString(name, content);

  @override
  Future<bool> writeStringIf(
    String name,
    String content, {
    required String? expected,
  }) => failWrites
      ? Future.error(const FileSystemException('No space left on device'))
      : super.writeStringIf(name, content, expected: expected);
}

late _SweepWorkspace _sweepWorkspace;
late PeriodRepository _sweepRepo;

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(MyApp)));

/// The vault refuses writes and an edit of the period fails to save: the
/// dashboard lists the edit as not saved, and a message says so.
final _Stop _saveFails = (
  'unsaved edits banner',
  (t, l, r) async {
    r.go('/');
    await _settle(t);
    _sweepWorkspace.failWrites = true;
    await t.runAsync(() async {
      final period = (await _sweepRepo.loadAllPeriods()).single;
      final edited = markEdited(period, period.copyWith(baseCurrency: 'CZK'));
      await _sweepRepo.savePeriod(edited).then((_) {}, onError: (_) {});
    });
    await _settle(t);
    expect(find.byType(PeriodSaveFailureBanner), findsOneWidget);
  },
);

/// Every period file vanished at once, as when a share is unmounted: the
/// dashboard shows the vault as unavailable, with what can be done.
final _Stop _folderEmptied = (
  'vault folder emptied',
  (t, l, r) async {
    _sweepWorkspace.files.clear();
    reloadPeriods(_container(t).invalidate);
    await _settle(t);
    expect(find.text(l.dashboardUseEmptyFolder), findsOneWidget);
  },
);

/// One place the sweep visits: a screen, or a dialog or menu opened on it.
typedef _Stop = (
  String where,
  Future<void> Function(WidgetTester, AppLocalizations, GoRouter),
);

_Stop _route(String route) => (
  route,
  (t, l, r) async {
    r.go(route);
    await _settle(t);
  },
);

/// Taps [target] to open [where]; [shows] is what must then be on screen, so
/// a tap that missed fails instead of checking nothing.
_Stop _open(
  String where,
  Finder Function(AppLocalizations) target,
  Finder shows,
) => (
  where,
  (t, l, r) async {
    final found = target(l).first;
    await t.ensureVisible(found);
    await _settle(t);
    await t.tap(found);
    await _settle(t);
    expect(shows, findsWidgets, reason: '$where did not open');
  },
);

final _dialog = find.byType(Dialog);
final _menu = find.byType(PopupMenuItem<String>);

/// Closes the dialog or menu on top: a tap on its barrier, or a pop when it
/// has none.
final _Stop _close = (
  'close',
  (t, l, r) async {
    await t.tapAt(const Offset(1, 1));
    await _settle(t);
    final dialogs = find.byType(Dialog);
    if (dialogs.evaluate().isNotEmpty) {
      Navigator.of(t.element(dialogs.last)).pop();
      await _settle(t);
    }
  },
);

/// Every screen, and the dialogs and menus opened from them.
final _stops = <_Stop>[
  _route('/'),
  _open('period menu', (l) => find.byTooltip(l.dashboardPeriodActions), _menu),
  _open('edit period dialog', (l) => find.text(l.dashboardEditPeriod), _dialog),
  _close,
  _open('new period dialog', (l) => find.text(l.shellNextPeriod), _dialog),
  _close,
  _route('/period/p1/category/groceries'),
  _route('/period/p1/category/rent'),
  _open(
    'planned expense dialog',
    (l) => find.byTooltip(l.categoryDetailEdit),
    _dialog,
  ),
  _close,
  _open(
    'remove planned dialog',
    (l) => find.byTooltip(l.categoryDetailRemove),
    _dialog,
  ),
  _close,
  _open(
    'planned payment dialog',
    (l) => find.byWidgetPredicate((w) => w is Checkbox && w.value == false),
    _dialog,
  ),
  _close,
  _route('/period/p1/category/salary'),
  _route('/period/p1/categories'),
  _open(
    'category dialog',
    (l) => find.text(l.categoryEditorAddCategory),
    _dialog,
  ),
  _close,
  _open(
    'delete category dialog',
    (l) => find.byTooltip(l.categoryEditorDeleteTooltip),
    _dialog,
  ),
  _close,
  _route('/stats'),
  _route('/settings'),
  _open(
    'language menu',
    (l) => find.byType(DropdownButtonFormField<Locale?>),
    find.byType(DropdownMenuItem<Locale?>),
  ),
  _close,
  _route('/settings/vaults'),
  _open('vault menu', (l) => find.byIcon(Icons.more_vert_rounded), _menu),
  _open('remove vault dialog', (l) => find.text(l.vaultRemoveAction), _dialog),
  _close,
  _route('/settings/vaults/home/edit'),
  _route('/settings/vaults/new'),
  _open('GitLab form', (l) => find.text('GitLab'), find.byType(TextField)),
  _route('/settings/vaults'),
  _route('/settings/vaults/new'),
  _open(
    'Gitea / Forgejo form',
    (l) => find.text('Gitea / Forgejo'),
    find.byType(TextField),
  ),
  _route('/settings/vaults'),
  _route('/settings/vaults/new'),
  _open('GitHub form', (l) => find.text('GitHub'), find.byType(TextField)),
  _saveFails,
  _folderEmptied,
];

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    for (final (family, path) in [
      (AppFonts.primary, 'assets/fonts/Outfit-VariableFont_wght.ttf'),
      (
        AppFonts.companion,
        'assets/fonts/GoogleSans-Companion-VariableFont_wght.ttf',
      ),
    ]) {
      final bytes = ByteData.sublistView(File(path).readAsBytesSync());
      await (FontLoader(family)..addFont(Future.value(bytes))).load();
    }
  });

  for (final locale in AppLocalizations.supportedLocales) {
    for (final size in _sizes) {
      final name =
          '${locale.toLanguageTag()} at ${size.width.toInt()}×${size.height.toInt()}';

      testWidgets('$name: no screen or dialog overflows or cuts text short', (
        tester,
      ) async {
        final overflows = await _visit(tester, locale, size);
        expect(overflows, isEmpty, reason: overflows.join('\n'));
      });
    }
  }
}

/// Pumps the app in [locale] at [size], makes every one of [_stops], and
/// returns one line per problem seen: an overflow (the stop and Flutter's own
/// message) or a text cut short (the stop and the whole text).
Future<List<String>> _visit(
  WidgetTester tester,
  Locale locale,
  Size size,
) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({
    'app_locale': locale.toLanguageTag(),
  });
  PackageInfo.setMockInitialValues(
    appName: 'FlatPlan',
    packageName: 'app.flatplan',
    version: '1.2.3',
    buildNumber: '45',
    buildSignature: '',
  );

  final workspace = _sweepWorkspace = _SweepWorkspace();
  // The vault folder the user picked: it may vanish, as a disk or a share.
  final repo = _sweepRepo = PeriodRepository(
    workspace: workspace,
    folderMayVanish: true,
  );
  await tester.runAsync(() async {
    await repo.savePeriod(_period());
    // A sync client's copy of the period, which the dashboard announces and
    // Settings lists.
    final file = repo.filenameForPeriod('p1')!;
    await workspace.writeString(
      file.replaceFirst('.yaml', '.sync-conflict-20261224-101500-ABCDEF.yaml'),
      await workspace.readString(file),
    );
  });
  addTearDown(() => tester.runAsync(repo.dispose));

  final overflows = <String>[];
  var where = 'start';
  final previous = FlutterError.onError;
  FlutterError.onError = (details) {
    final text = details.exceptionAsString();
    if (text.contains('overflowed')) {
      overflows.add('$where: ${text.split('\n').first}');
    } else {
      previous?.call(details);
    }
  };

  try {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          openVaultProvider.overrideWith(
            (ref) async => OpenVault(vault: _home, workspace: workspace),
          ),
          periodRepositoryProvider.overrideWith((ref) => repo),
          vaultsProvider.overrideWith(
            () => FakeVaults(
              VaultRegistry(
                vaults: [_home, _work],
                lastSelectedVaultId: 'home',
              ),
            ),
          ),
        ],
        child: const MyApp(),
      ),
    );
    await _settle(tester);
    final router = ProviderScope.containerOf(
      tester.element(find.byType(MyApp)),
    ).read(appRouterProvider);
    final l10n = lookupAppLocalizations(locale);
    final shots = Platform.environment['FLATPLAN_LAYOUT_SHOTS'];
    var index = 0;
    for (final (stop, act) in _stops) {
      where = stop;
      await act(tester, l10n, router);
      index++;
      if (shots != null) {
        final name =
            '${locale.toLanguageTag()}-${size.width.toInt()}-'
            '${index.toString().padLeft(2, '0')}-'
            '${stop.replaceAll(RegExp('[^A-Za-z0-9]+'), '_')}.png';
        await _shoot(tester, '$shots/$name');
      }
      for (final text in _truncated()) {
        final line = '$stop: cut short: $text';
        if (!overflows.contains(line)) overflows.add(line);
      }
    }
  } finally {
    FlutterError.onError = previous;
  }
  return overflows;
}

/// The texts on screen drawn cut short (an ellipsis, a fade or a clip at
/// their line limit) with no tooltip that shows them whole, and the fields
/// whose text is wider than the field (a dropdown menu's chosen entry, say),
/// so the field scrolls it out of sight: a word the reader cannot see. An
/// ellipsis is fine when a tooltip carries the text.
Iterable<String> _truncated() sync* {
  for (final element in find.byType(RichText).evaluate()) {
    final paragraph = element.renderObject! as RenderParagraph;
    if (!paragraph.attached || !paragraph.hasSize) continue;
    if (!paragraph.didExceedMaxLines) continue;
    final text = paragraph.text.toPlainText();
    var shownWhole = false;
    element.visitAncestorElements((ancestor) {
      final widget = ancestor.widget;
      shownWhole = widget is Tooltip && widget.message == text;
      return !shownWhole;
    });
    if (!shownWhole) yield text;
  }
  for (final element in find.byType(RichText).evaluate()) {
    final word = _brokenWord(element.renderObject! as RenderParagraph);
    if (word != null) yield 'broken inside "$word"';
  }
  for (final element in find.byType(EditableText).evaluate()) {
    final text = (element.widget as EditableText).controller.text;
    if (text.isEmpty) continue;
    ScrollableState? scroll;
    void visit(Element child) {
      if (child is StatefulElement && child.state is ScrollableState) {
        scroll = child.state as ScrollableState;
      } else {
        child.visitChildren(visit);
      }
    }

    element.visitChildren(visit);
    final position = scroll?.position;
    if (position != null &&
        position.hasContentDimensions &&
        position.maxScrollExtent > 0) {
      yield text;
    }
  }
}

/// The first word [paragraph] draws on two lines: a box too narrow for the
/// word, so the line breaks inside it. A break after a hyphen, a dash or a
/// slash is a word's own and fine.
String? _brokenWord(RenderParagraph paragraph) {
  if (!paragraph.attached || !paragraph.hasSize) return null;
  final text = paragraph.text.toPlainText(includePlaceholders: false);
  for (final match in RegExp(r'[^\s\-‐–—/]{2,}').allMatches(text)) {
    final boxes = paragraph.getBoxesForSelection(
      TextSelection(baseOffset: match.start, extentOffset: match.end),
    );
    if (boxes.map((box) => box.top.round()).toSet().length > 1) {
      return match.group(0);
    }
  }
  return null;
}

/// Writes what the window shows to [path] as a PNG.
Future<void> _shoot(WidgetTester tester, String path) async {
  final element = find.byType(MyApp).evaluate().single;
  await tester.runAsync(() async {
    final image = await captureImage(element);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    File(path)
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync(png!.buffer.asUint8List());
  });
}

/// Lets the in-memory loads finish and the frame settle, without waiting on
/// timers that never end (the sync scheduler, the clock).
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}
