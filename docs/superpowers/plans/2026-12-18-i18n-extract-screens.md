# i18n Extraction, part 1 (budget screens) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Move every user-facing text of the budget screens (shell, settings, dashboard, category screen, editors and dialogs, stats) into `app_en.arb`, format their dates and amounts with the active locale, and tighten the hard-coded-text scan, so those 17 files leave `tool/l10n/unmigrated.txt`.

**Architecture:** Views read texts through a `context.l10n` extension and formats through `context.formats` (an `AppFormats` built from `AppLocalizations.localeName`); counts go through ICU plurals; amounts and dates reach a message as already-formatted `String` placeholders. Logic code (`stats_series.dart`) stops carrying English and exposes the subject / role the view names. No translation ships; the English UI stays as it is, except where English grammar was wrong ("1 days").

**Tech Stack:** Flutter 3.50 `gen-l10n`, `intl` 0.20, `material_ui` 1.14, Riverpod 3.

**Spec:** `docs/superpowers/specs/2026-12-18-internationalization-design.md` (PR 2, "Extraction"). Handoff doc: https://claude.ai/artifact/S7cxZEdEZSd9qx8vzSEX5K.

**Where this sits:** the spec's PR 2 ships as three stacked PRs: **2a** (this plan: budget screens, formats, scan), **2b** (vaults and sync: the typed failures of approach A in `sync/`, `storage/`, `providers/` and the vault screens), **2c** (period files: typed load failures in `PeriodRepository` and the transliterated file names). 2a stacks on `feat/i18n-foundation` (PR #44).

## Global Constraints

- Branch `feat/i18n-extract-screens` (exists, on top of `feat/i18n-foundation`). Conventional-commit messages ending with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>` (an implementer on another model writes its own model name).
- After every task: `flutter gen-l10n` leaves no diff, `flutter analyze` is clean, `dart run tool/l10n/check.dart` exits 0, the full `flutter test` is green.
- Only `en` ships. No other ARB file is created.
- `Intl.defaultLocale` is never assigned. `period_stats_markdown.dart` is not touched.
- **English stays as it is.** An expected string in an existing test is never edited to make it pass, with one exception: an English plural that was wrong ("1 days remaining") becomes right, and each such change is listed in the task report and gets a test for both 1 and 2.
- Keys: camelCase with the prefix of the file's screen (`shell…`, `settings…`, `dashboard…`, `categoryTile…`, `periodLoad…`, `tagChip…`, `topTags…`, `categoryDetail…`, `budgetScale…`, `plannedPayment…`, `categoryEditor…`, `categoryDialog…`, `periodDialog…`, `plannedExpense…`, `stats…`, `statsChart…`); `common…` only for a word with the same meaning on several screens (`commonCancel`, `commonSave`). Every key has an `@key` with a `description` saying where it appears and, per placeholder, what it holds with an example (`"amount": {"type": "String", "example": "€12.50"}`).
- A whole sentence is one message. Never join translated fragments into a sentence; a separator between independent items (`' · '`) may stay in code.
- Every count is an ICU plural with `one` and `other` (and `=0` only where English says something else for zero). Never `=1` next to `one`. The count placeholder appears in every branch that shows a number.
- English ordinals ("21st") are an ICU `select` on the day's English ordinal category, picked in code: `{ordinal, select, one{{day}st} two{{day}nd} few{{day}rd} other{{day}th}}` inside the sentence that uses them (gen-l10n rejects plural cases above `=…` small values such as `=21`, so a plural cannot carry them). The description tells translators their language may give every case the same text.
- Amounts and dates are formatted in code with `context.formats` and reach the message as `String` placeholders. Numbers that are counts reach it as `int`.
- An enum a user reads (`status.name`) is named by a `switch` in the view over keys, or by an ICU `select` whose case keys are the enum's `name`s.
- A sentence split over differently styled spans (`TextSpan(text: "At last period's pace, ")` + a bold amount + …) stays **one** message; the view passes marker placeholders and styles the values with `styledMessage` (Task 1), so a translation may reorder them.
- A count that can be fractional ("one every 2.5 days") is a `num` plural placeholder with `"format": "decimalPattern"`, the value rounded to one decimal in code before the call (so 2 → `2`, 2.5 → `2.5`, 2.33 → `2.3`, as today): `{days, plural, one{one every day} other{one every {days} days}}`.
- Machine text in a migrated file (a currency code default `'EUR'`, a `ValueKey` string, a route) goes into `tool/l10n/allowlist.txt` with a comment, never stays as an unexplained hit.
- `context.l10n` / `context.formats` are read in `build` or in a callback before any `await`, never in `initState`, a field initialiser or a `static`.
- A file leaves `tool/l10n/unmigrated.txt` in the task that drains it; the check reports a listed file with no hits as a bug.

## Review Focus

1. A widget test that pumps a migrated widget without the localization delegates fails with a null-check in `AppLocalizations.of`; every such test must move onto the `test/helpers/localized_app.dart` helpers in the task that migrates the widget, not be deleted or skipped. → each task's "Run the widget tests of the migrated files" step.
2. A text built where no `BuildContext` is (a `static final DateFormat`, a field initialiser, `initState`) either throws or silently stays English. → Task 1's format rule makes every `DateFormat(` / `NumberFormat…(` in views and components a hit, so a `static final` format cannot survive the drain; Review Focus line for every task's reviewer.
3. Counts of 0, 1 and 2 in English: "1 day remaining", "2 days remaining", "1 period file could not be read", "about one every 1 day". → plural tests in Tasks 3 and 4.
4. A month or date in another locale comes out in the wrong grammatical form or order (`мая 26` for a month on its own). → Task 1 `AppFormats` tests in `ru`, `de`, `cs`.
5. `stats_series.dart` (logic) must not keep an English label the Stats view shows. → Task 6 test that `StatsLine` / `StatsSubject.all` expose no English, and a widget test that the legend still reads "Spent" / "Earned" / "All (spent & earned)".

---

### Task 1: Tooling: `context.l10n`, `AppFormats`, test helpers, a tighter scan

**Files:**
- Create: `lib/l10n/l10n.dart`, `lib/l10n/formats.dart`
- Modify: `tool/l10n/src/hardcoded.dart`, `tool/l10n/allowlist.txt` (if the tighter scan flags machine text outside `unmigrated.txt`)
- Modify: `test/helpers/localized_app.dart`
- Test: `test/app_formats_test.dart`, `test/l10n_check_test.dart`

**Interfaces:**
- Produces: `lib/l10n/l10n.dart` exports `app_localizations.dart` and `formats.dart`, and declares `extension L10nContext on BuildContext { AppLocalizations get l10n; AppFormats get formats; }` (`formats` = `AppFormats(AppLocalizations.of(this).localeName)`).
- Produces: `class AppFormats` (pure `intl`, no Flutter import) in `lib/l10n/formats.dart`, constructed `AppFormats(String locale)`:

  | Member | Returns | `en` (must equal today's English) | Other locales |
  |---|---|---|---|
  | `currency(String code, {int? decimalDigits})` | `NumberFormat` | `NumberFormat.simpleCurrency(locale:, name: code, decimalDigits:)` | same |
  | `wholeNumber()` | `NumberFormat` | `NumberFormat.decimalPatternDigits(locale:, decimalDigits: 0)` | same |
  | `monthDay()` | `DateFormat` | `DateFormat.MMMd` → `May 26` | same skeleton |
  | `dayMonth()` | `DateFormat` | `DateFormat('d MMM', 'en')` → `26 Dec` | `DateFormat.MMMd` |
  | `monthYear()` | `DateFormat` | `DateFormat.yMMM` → `May 2026` | same skeleton |
  | `monthShortYear()` | `DateFormat` | `DateFormat('LLL yy')` → `May 26` | same pattern (standalone month) |
  | `fullDate()` | `DateFormat` | `DateFormat.yMMMd` → `Dec 26, 2026` | same skeleton |
  | `dateTime()` | `DateFormat` | `DateFormat('MMMM d, h:mm a', 'en')` → `December 26, 3:45 PM` | `DateFormat.MMMMd(locale).add_jm()` |
  | `standaloneShortMonths()` | `List<String>` (12) | `Jan` … `Dec` | `DateFormat.MMM(locale).dateSymbols.STANDALONESHORTMONTHS` |

  "English" is `locale == 'en'` or starting with `en_`.
- Produces: `List<InlineSpan> styledMessage(String text, Map<String, InlineSpan> parts)` in `lib/src/components/styled_message.dart`: splits a translated `text` at each key of `parts` (private-use markers such as `'\u{E000}'`, `'\u{E001}'` passed as the message's placeholder values) and returns plain `TextSpan`s between them with each marker replaced by its part, in the order the text has them. A marker the text lacks is dropped; text with no markers is one plain span.
- Produces: `Widget localizedApp(Widget home, {Locale locale, ThemeData? theme})` and `Widget localizedRouterApp(RouterConfig<Object> router, {Locale locale, ThemeData? theme})` in `test/helpers/localized_app.dart`.
- Produces: the scan flags (as hard-coded hits, so an `unmigrated.txt` file still only counts them):
  - a string literal holding a word given to the named arguments `text:`, `label:`, `title:`, `subtitle:` (adds to `_textArguments`);
  - a bare word right after `??` (`x ?? 'none'`);
  - a bare word returned inside a switch statement's body (`case A: return 'spent';`);
  - in `lib/src/views/` and `lib/src/components/` only, every construction of `DateFormat(…)`, `DateFormat.<name>(…)`, `NumberFormat(…)`, `NumberFormat.<name>(…)` outside comments, reported with the literal `DateFormat(` / `NumberFormat.simpleCurrency(` (the call as written up to its `(`). A type annotation (`NumberFormat format`) is not a hit.

- [ ] **Step 1: Write the failing tests.** `test/app_formats_test.dart` (`setUpAll`: `initializeDateFormatting()` from `package:intl/date_symbol_data_local.dart`), on `DateTime(2026, 5, 26, 15, 45)` and `DateTime(2026, 12, 26, 15, 45)`; `\u00a0` is a no-break space, `\u202f` a narrow one:
  - `en`: `currency('EUR').format(1234.5) == '€1,234.50'`, `currency('CZK', decimalDigits: 0).format(1234.5) == 'Kč1,235'`, `wholeNumber().format(12345) == '12,345'`, `monthDay` May → `'May 26'`, `dayMonth` Dec → `'26 Dec'`, `monthYear` May → `'May 2026'`, `monthShortYear` May → `'May 26'`, `fullDate` Dec → `'Dec 26, 2026'`, `dateTime` Dec → `'December 26, 3:45 PM'`, `standaloneShortMonths()[4] == 'May'`.
  - `ru`: `currency('EUR').format(1234.5) == '1\u00a0234,50\u00a0€'`, `monthDay` May → `'26 мая'`, `dayMonth` Dec → `'26 дек.'`, `monthShortYear` May → `'май 26'` (standalone, not `мая`), `dateTime` Dec → `'26 декабря 15:45'`, `standaloneShortMonths()[4] == 'май'`.
  - `de`: `currency('EUR').format(1234.5) == '1.234,50\u00a0€'`, `monthDay` May → `'26. Mai'`. `cs`: `monthYear` May → `'květen 2026'`.
  - `test/styled_message_test.dart`: `styledMessage('Spent \u{E000} of \u{E001}', {'\u{E000}': a, '\u{E001}': b})` → `[TextSpan('Spent '), a, TextSpan(' of '), b]`; the same parts on `'\u{E001} – \u{E000}'` → `[b, TextSpan(' – '), a]`; `'plain'` → `[TextSpan('plain')]`; a part whose marker is absent is not in the result.
  - `test/l10n_check_test.dart`, `scanSource` cases: hits for `TextSpan(text: 'paid')`, `Tab(text: 'spent')`, `Semantics(label: 'chart')`, `_Header(title: 'vault')`, `x ?? 'none'`, `switch (k) { case A: return 'spent'; }`; no hit for `ValueKey('chart')`, `return 'id';` outside a switch, `x?.y ?? 0`; for path `lib/src/views/a.dart`: hits for `DateFormat('MMM d').format(d)` (literal `DateFormat(`), `DateFormat.yMMMd().format(d)` (`DateFormat.yMMMd(`), `NumberFormat.simpleCurrency(name: c)`; no hit for `NumberFormat format,` or `/// a DateFormat('x') call`; the same `DateFormat('MMM d')` under `lib/src/logic/a.dart` is no hit.
- [ ] **Step 2: Run them** — `flutter test test/app_formats_test.dart test/l10n_check_test.dart` — FAIL.
- [ ] **Step 3: Implement** `lib/l10n/formats.dart`, `lib/l10n/l10n.dart`, the helpers, and the scan changes. In the lexer, `??` becomes its own token so the literal after it is a `branch`; `return` directly inside a `switchBody` brace marks the next literal a `branch`.
- [ ] **Step 4: Run** the two test files — PASS. Then `dart run tool/l10n/check.dart`: hits the tighter scan finds in files **outside** `unmigrated.txt` are fixed here: UI text moves into `app_en.arb` (with `@key`), machine text into `allowlist.txt` with a comment. The hit count of unmigrated files may rise; note the new total in the report.
- [ ] **Step 5: Verify** per Global Constraints; commit `feat: locale-aware formats, l10n context helpers and a tighter text scan`.

### Task 2: Shell and Settings

**Files:**
- Modify: `lib/src/views/app_shell.dart`, `lib/src/views/settings_view.dart`, `lib/l10n/app_en.arb` (+ generated), `tool/l10n/unmigrated.txt`, `tool/l10n/allowlist.txt`
- Test: the existing tests pumping these widgets (`test/app_shell_*_test.dart`, settings tests; find them with `grep -l "AppShell\|SettingsView" test`)

**Interfaces:**
- Consumes: `context.l10n`, `context.formats` (Task 1); `monthShortYear()` replaces `DateFormat('MMM yy')` in the sidebar's period label.

- [ ] **Step 1: Run** `dart run tool/l10n/check.dart` and list this task's hits per file.
- [ ] **Step 2: Move every hit into `app_en.arb`** following Global Constraints. `'Error opening vault: $e'` becomes `settingsVaultOpenError` with a `detail` placeholder (the error's text stays as given; PR 2b types it). `'FlatPlan'` (brand) and the attribution `Budget icons created by Freepik - Flaticon` go to the allowlist with a comment: brand names and a licence credit stay as written. `'$kind vault'` becomes a message with a `kind` placeholder holding the vault kind's display label.
- [ ] **Step 3: Move the tests that pump these widgets** onto `localizedApp` / `localizedRouterApp` (keeping their theme), without changing an expected string.
- [ ] **Step 4: Remove both files from `unmigrated.txt`;** the check exits 0 with no hits in them.
- [ ] **Step 5: Verify** per Global Constraints; commit `refactor: move shell and settings texts into app_en.arb`.

### Task 3: Dashboard

**Files:**
- Modify: `lib/src/views/dashboard_view.dart`, `lib/src/components/category_tile.dart`, `lib/src/components/period_load_warning.dart`, `lib/src/components/tag_chip.dart`, `lib/src/components/top_tags_card.dart`, `lib/l10n/app_en.arb` (+ generated), `tool/l10n/unmigrated.txt`
- Test: existing dashboard / tile / load-warning / tags tests; `test/dashboard_plurals_test.dart` (create)

**Interfaces:**
- Consumes: `context.l10n`, `context.formats` (`currency`, `monthDay`, `dateTime`, `wholeNumber`).

- [ ] **Step 1: Write the failing plural tests** in `test/dashboard_plurals_test.dart` (pump `DashboardView` the way `test/dashboard_historical_pace_test.dart` does, on `localizedApp`): a period with 1 day left shows `1 day remaining`, with 2 days `2 days remaining`; a 1-day period shows `1 day`; the category hint with `everyDays == 1` reads `about one every 1 day`. And in `test/period_load_warning_test.dart`: 1 unreadable file → `1 period file could not be read`, 2 → `2 period files could not be read` (the latter already holds today; keep it).
- [ ] **Step 2: Run them** — the `1 day` cases FAIL (today's English says `1 days`).
- [ ] **Step 3: Move every hit of the five files into `app_en.arb`.** The greeting (`Good Morning` / `Afternoon` / `Evening`) is three keys picked in code by hour, the subtitle one message with `greeting` and `date` placeholders. `period_load_warning`'s `period file` / `period files` + count becomes one plural message. The pace hints in `dashboard_view` (`usually …, about one every N days`, `averaging …/day — heading … over` / `— within budget`, `averaged …/day of …/day planned`) become whole-sentence messages, one per combination the code shows. `top_tags_card`'s `label('period')` / `label('total')` calls are user text too (the scan cannot see them): extract them. The tooltip strings stay word-for-word.
- [ ] **Step 4: Replace every `DateFormat` / `NumberFormat` construction** in these files with `context.formats` (`'MMM d'` → `monthDay()`, `'MMMM d, h:mm a'` → `dateTime()`, `NumberFormat.simpleCurrency(…)` → `currency(…)`, `decimalPatternDigits(decimalDigits: 0)` → `wholeNumber()`), passing formatters down as today.
- [ ] **Step 5: Run the widget tests of the migrated files**, moving their harnesses onto the helpers; the plural tests PASS; no other expected string changed.
- [ ] **Step 6: Remove the five files from `unmigrated.txt`.** Verify per Global Constraints; commit `refactor: move dashboard texts into app_en.arb`.

### Task 4: Category screen

**Files:**
- Modify: `lib/src/views/category_detail_view.dart`, `lib/src/components/category_budget_scale.dart`, `lib/src/components/planned_payment_dialog.dart`, `lib/l10n/app_en.arb` (+ generated), `tool/l10n/unmigrated.txt`
- Test: existing `test/category_detail_*_test.dart`, `test/category_budget_scale_test.dart`, `test/planned_payment_dialog_test.dart`

**Interfaces:**
- Consumes: `context.l10n`, `context.formats`. `category_budget_scale.dart`'s `_Money` takes the locale (`AppFormats.currency` with `decimalDigits: 0` and `2`) instead of building formats without one.

- [ ] **Step 1: Write the failing tests** in `test/category_budget_scale_test.dart`: the cadence reads `one every day` for 1.0, `one every 2 days` for 2.0, `one every 2.5 days` for 2.5 (today's English, now through the plural message). `Based on your last N periods.` is a plural on `periodsUsed`, which is never below `minBasketHistoryPeriods` (2): test it with 2 and 3, and keep a `one` branch anyway (`{count} period`) because translations need it.
- [ ] **Step 2: Move every hit of the three files into `app_en.arb`;** styled sentences (`At last period's pace, …`, `Spent … over the limit`, `Small purchases took up to …% …`) go through `styledMessage`; replace every format construction with `context.formats`; keep the figures and their order exactly in English.
- [ ] **Step 3: Run the widget tests of the migrated files** on the helpers; all English expectations pass unchanged (plural fixes listed).
- [ ] **Step 4: Remove the three files from `unmigrated.txt`.** Verify per Global Constraints; commit `refactor: move category screen texts into app_en.arb`.

### Task 5: Editors and dialogs

**Files:**
- Modify: `lib/src/views/category_editor_view.dart`, `lib/src/components/category_dialog.dart`, `lib/src/components/period_dialogs.dart`, `lib/src/components/planned_expense_dialog.dart`, `lib/l10n/app_en.arb` (+ generated), `tool/l10n/unmigrated.txt`, `tool/l10n/allowlist.txt`
- Test: existing `test/category_dialog_*_test.dart`, `test/edit_period_dialog_test.dart`, `test/app_shell_new_period_test.dart`, planned-expense tests; `test/planned_expense_due_label_test.dart` (create)

**Interfaces:**
- Consumes: `context.l10n`, `context.formats` (`fullDate`, `standaloneShortMonths`).

- [ ] **Step 1: Write the failing test** `test/planned_expense_due_label_test.dart` for the due-date label the dialog shows (call the function through a widget on `localizedApp`, or make it take `AppLocalizations` + `AppFormats` and test it directly): day-of-month 1 → `1st of month`, 2 → `2nd of month`, 3 → `3rd of month`, 11 → `11th of month`, 12 → `12th of month`, 13 → `13th of month`, 21 → `21st of month`, 22 → `22nd of month`, 23 → `23rd of month`, 31 → `31st of month`; an exact date 2026-05-26 → `26 May 2026`.
- [ ] **Step 2: Run it** — FAIL (the function needs the translations).
- [ ] **Step 3: Move every hit of the four files into `app_en.arb`.** `_ordinal` and `_monthName` go: the ordinal is the plural pattern in Global Constraints, the month name comes from `standaloneShortMonths()`, and the exact-date label is one message with `day`, `month`, `year` placeholders so a language can reorder them. `_quotedNames` (`"A", "B" and "C"`) becomes a message for the last join (`{rest} and {last}`) so the conjunction is translatable. The currency default `'EUR'` goes to the allowlist (a currency code). `Period "{name}" created!` and its siblings keep the user's period name as a placeholder.
- [ ] **Step 4: Run the widget tests of the migrated files** on the helpers; the due-label test PASSES; no expected string changed.
- [ ] **Step 5: Remove the four files from `unmigrated.txt`.** Verify per Global Constraints; commit `refactor: move editor and dialog texts into app_en.arb`.

### Task 6: Stats

**Files:**
- Modify: `lib/src/views/stats_view.dart`, `lib/src/components/stats_line_chart.dart`, `lib/src/logic/stats_series.dart`, `lib/l10n/app_en.arb` (+ generated), `tool/l10n/unmigrated.txt`
- Test: `test/stats_series_test.dart` (or the existing logic test), `test/stats_view_test.dart`, `test/stats_line_chart_test.dart`, `test/stats_left_axis_test.dart`

**Interfaces:**
- Produces: `StatsLine` loses `label`; `StatsSubject.all` carries no English (`label` is `''` for it; categories and tags keep the user's name). The view side gets `String statsLineLabel(AppLocalizations l10n, StatsLine line)` (`spent` → `statsLineSpent` "Spent", `earned` → `statsLineEarned` "Earned", `value` → `line.subject.label`) and the picker's `All (spent & earned)` as `statsSubjectAll`. `stats_line_chart.dart` receives labels from its caller or calls `statsLineLabel` itself; it does not import logic English.

- [ ] **Step 1: Write the failing tests**: in the logic test, `grep`-style: `StatsSubject.all.label` is `''`, and `StatsLine` has no `label` (a compile-level change; the test asserts the role instead). In `test/stats_view_test.dart`, the legend still reads `Spent` and `Earned` for All and the picker `All (spent & earned)`.
- [ ] **Step 2: Run them** — FAIL.
- [ ] **Step 3: Implement** the logic change and `statsLineLabel`; move every hit of the three files into `app_en.arb`; `'\nlimit  ${…}'` in the chart tooltip becomes a message with an `amount` placeholder (the leading newline stays in code). Formats: `_monthFormat` (`static final`, `'MMM yyyy'`) → `monthYear()` read in build, `_dayFormat` (`'d MMM'`) → `dayMonth()`, `'MMM yy'` → `monthShortYear()`, currency and whole numbers through `context.formats`.
- [ ] **Step 4: Run** the stats tests on the helpers — PASS, English unchanged.
- [ ] **Step 5: Remove the three files from `unmigrated.txt`.** Verify per Global Constraints; commit `refactor: move stats texts into app_en.arb and out of the stats logic`.

### Task 7: Docs and changelog

**Files:**
- Modify: `AGENTS.md`, `doc/02_architecture.md` (where it lists `lib/l10n/`), `CHANGELOG.md`, `lib/l10n/GLOSSARY.md` (only if a new domain term appeared)

- [ ] **Step 1: AGENTS.md**: under Key Architecture → `lib/l10n/`, add `l10n.dart` (`context.l10n`, `context.formats`) and `formats.dart` (`AppFormats`, every date and amount on screen goes through it; the scan flags a `DateFormat` / `NumberFormat` built in a view or component). Under Current Progress, state that the budget screens are extracted and the vault and sync texts (PR 2b) and the period files (PR 2c) remain.
- [ ] **Step 2: `doc/02_architecture.md`**: the same two files in its `lib/l10n/` description.
- [ ] **Step 3: CHANGELOG.md** under `## [Unreleased]`: `### Fixed`: one line per English plural fixed in Tasks 3–5 in the file's user voice (e.g. "The dashboard says "1 day remaining" instead of "1 days remaining"."); `### Changed`: "Dates and amounts on the budget screens are formatted for the language chosen in Settings → Language; English reads as before."
- [ ] **Step 4: Verify** per Global Constraints; commit `docs: note the extracted budget screens and the format helpers`.
