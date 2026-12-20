# i18n Foundation Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Put the translation machinery in place (gen-l10n, a persisted Language setting with its Settings picker, the check script, the `l10n-sync` skill and its glossary) without yet moving the app's existing strings.

**Architecture:** ARB files in `lib/l10n/` generate `AppLocalizations` (committed). A `LocaleSettingsService` stores the chosen tag in `shared_preferences`; a Riverpod notifier feeds `MaterialApp.router.locale`. Each ARB carries its own endonym in a `languageName` key, so the picker needs no separate map. `tool/l10n/check.dart` is plain Dart (no Flutter import) so the skill, a test and a human run the same checks.

**Tech Stack:** Flutter 3.50 `gen-l10n`, `intl` 0.20, `material_ui` 1.14 (its own `GlobalMaterialLocalizations`), Riverpod 3 with `riverpod_generator`, `shared_preferences`.

**Spec:** `docs/superpowers/specs/2026-12-18-internationalization-design.md` (PR 1, "Foundation"). Handoff doc: https://claude.ai/artifact/S7cxZEdEZSd9qx8vzSEX5K.

## Global Constraints

- Branch `feat/i18n-foundation` (exists, holds the spec). Conventional-commit messages ending with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- `flutter analyze` clean and the full `flutter test` green after every task.
- Do not commit the unrelated `pubspec.lock` upgrade that predates this branch unless `flutter pub get` for this work rewrites the file anyway; if it does, commit the lock as `flutter pub get` leaves it.
- Only `en` ships in this PR. No other ARB file is created here.
- Material, Widgets and Cupertino delegates come from `package:material_ui` (`GlobalMaterialLocalizations.delegates`), **not** from `flutter_localizations`'s material delegate: the app's widgets look up `material_ui`'s `MaterialLocalizations` type, and `flutter_localizations` registers a different type.
- `Intl.defaultLocale` is never assigned (the AI stats markdown must keep English number formats).
- Storage key: `app_locale`. Absent = "System".
- New UI follows `doc/08_design_guidelines.md` (16 px card radius, 12 px inputs, Outfit, gold/teal/coral).

## Review Focus

1. A stored tag that is not shipped (e.g. `ru` before `app_ru.arb` exists, or garbage like `xx-YY`) must read back as "System", not crash or pin an unsupported locale. → Task 2 test `unknown stored tag reads as system`.
2. The OS language is unsupported (e.g. `fr_FR`) with "System" selected: the app must resolve to English, not to the first OS locale. → Task 2 test `system locale falls back to English`.
3. Switching back to "System" must remove the key, not store an empty string that later parses as a locale. → Task 2 test `choosing system clears the stored tag`.
4. An ICU plural in a translation that is missing a category its language needs for whole numbers (`few` in `cs`) must fail the check; one that has an extra category must not. → Task 4 tests.
5. A translation that renames or drops a placeholder (`{path}` → `{cesta}`) must fail the check even when nested inside a plural branch. → Task 4 test.

---

### Task 1: gen-l10n wiring and the test helper

**Files:**
- Modify: `pubspec.yaml` (add `flutter_localizations: {sdk: flutter}`; `flutter: generate: true` if gen-l10n in 3.50 requires it for `flutter pub get` to regenerate)
- Create: `l10n.yaml`, `lib/l10n/app_en.arb`, generated `lib/l10n/app_localizations*.dart`
- Modify: `lib/main.dart`
- Create: `test/helpers/localized_app.dart`, `test/l10n_wiring_test.dart`

**Interfaces:**
- Produces: `import 'package:flatplan/l10n/app_localizations.dart';` → `AppLocalizations.of(context)`, `AppLocalizations.delegate`, `AppLocalizations.supportedLocales`, `lookupAppLocalizations(Locale)`.
- Produces: `const appLocalizationsDelegates` (in `lib/l10n/delegates.dart`): `[AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates]` (material_ui's).
- Produces: `Widget localizedApp(Widget home, {Locale locale = const Locale('en')})` in `test/helpers/localized_app.dart`: a `MaterialApp` with `appLocalizationsDelegates`, `AppLocalizations.supportedLocales` and `locale`, `home: home`. PR 2 moves every widget test onto it.

- [ ] **Step 1: Write the failing test** `test/l10n_wiring_test.dart`:
  - `testWidgets('English strings resolve through AppLocalizations')`: pump `localizedApp(Builder(builder: (c) => Text(AppLocalizations.of(c).languageName)))`, expect `find.text('English')`.
  - `testWidgets('material_ui localizations are registered')`: same app, expect `MaterialLocalizations.of(context)` (material_ui's) to not throw and `okButtonLabel == 'OK'`.
- [ ] **Step 2: Run it** — `flutter test test/l10n_wiring_test.dart` — FAIL (no `AppLocalizations`).
- [ ] **Step 3: Configure gen-l10n.** `l10n.yaml`: `arb-dir: lib/l10n`, `template-arb-file: app_en.arb`, `output-dir: lib/l10n`, `output-localization-file: app_localizations.dart`, `output-class: AppLocalizations`, `nullable-getter: false`, `untranslated-messages-file: build/l10n_untranslated.json`. `app_en.arb` starts with `"@@locale": "en"` and the PR 1 keys, each with an `@key` description:
  - `languageName`: `English` — "This language's own name, shown in the Language picker. Translate as the language calls itself (Русский, Čeština)."
  - `settingsLanguageTitle`: `Language`
  - `settingsLanguageSystem`: `System ({language})` — placeholder `language` (String): the endonym of the language the system setting currently resolves to.
  - `settingsLanguageHint`: `FlatPlan follows your system language unless you pick one here.`
- [ ] **Step 4: Create `lib/l10n/delegates.dart`** with `appLocalizationsDelegates` as above, and wire `MyApp` in `lib/main.dart`: `localizationsDelegates: appLocalizationsDelegates`, `supportedLocales: AppLocalizations.supportedLocales`, `locale:` left null for now (Task 2 fills it). Run `flutter gen-l10n`; commit the generated files.
- [ ] **Step 5: Run** `flutter test test/l10n_wiring_test.dart` — PASS; `flutter analyze` — clean (if the generated file trips a lint the project enables, exclude `lib/l10n/app_localizations*.dart` in `analysis_options.yaml` the way generated `*.g.dart` are handled, or not at all if they are not excluded).
- [ ] **Step 6: Run the full suite** `flutter test` — green.
- [ ] **Step 7: Commit** `feat: generate app translations with gen-l10n`.

### Task 2: The persisted language setting

**Files:**
- Create: `lib/src/storage/locale_settings_service.dart`, `lib/src/providers/locale_setting_provider.dart` (+ generated `.g.dart`)
- Modify: `lib/main.dart`
- Test: `test/locale_settings_service_test.dart`, `test/locale_setting_provider_test.dart`

**Interfaces:**
- Consumes: `AppLocalizations.supportedLocales` (Task 1).
- Produces: `class LocaleSettingsService { LocaleSettingsService({List<Locale>? supported}); Future<Locale?> read(); Future<void> write(Locale? locale); }` — `read()` returns null for absent, unparsable or unsupported tags; `write(null)` removes `app_locale`. Tags are stored with `Locale.toLanguageTag()` (`pt-BR`) and parsed back accordingly; supported-match compares language and country.
- Produces: `@riverpod class LocaleSetting` → `localeSettingProvider` (`AsyncValue<Locale?>`), method `Future<void> select(Locale? locale)`. Follows `AiStatsSettings` (`lib/src/providers/ai_stats_settings_provider.dart`).
- Produces: `Locale resolveAppLocale(List<Locale>? system, Iterable<Locale> supported)` in `lib/l10n/delegates.dart`: first system locale whose language (and country, when the supported entry has one) is supported, else `Locale('en')`. Used as `localeListResolutionCallback` and by the Settings picker to name what "System" means today.

- [ ] **Step 1: Write the failing tests.**
  - Service (`SharedPreferences.setMockInitialValues({})` in `setUp`): `defaults to system when nothing is stored` (`read()` → null); `stores and reads back a supported locale` (with `supported: [Locale('en'), Locale('ru')]`, `write(Locale('ru'))` → `read()` == `Locale('ru')`); `unknown stored tag reads as system` (`setMockInitialValues({'app_locale': 'xx-YY'})` → null, and `'ru'` with `supported: [Locale('en')]` → null); `choosing system clears the stored tag` (`write(ru)`, `write(null)` → prefs has no `app_locale`); `pt-BR round-trips` (supported `[Locale('pt','BR')]`).
  - Resolution: `system locale falls back to English` (`resolveAppLocale([Locale('fr','FR')], [Locale('en')])` == `Locale('en')`); `picks the first supported system locale` (`[fr_FR, ru_RU]` with supported `[en, ru]` → `Locale('ru')`); `null system list resolves to English`.
  - Provider (a `ProviderContainer`): `select persists and updates state` (`select(Locale('en'))` → state `AsyncData(Locale('en'))`, a fresh service reads `en`).
- [ ] **Step 2: Run** — FAIL (types missing).
- [ ] **Step 3: Implement** the service, the provider (run `dart run build_runner build --delete-conflicting-outputs`) and `resolveAppLocale`.
- [ ] **Step 4: Wire `MyApp`**: `locale: ref.watch(localeSettingProvider).value`, `localeListResolutionCallback: (system, supported) => resolveAppLocale(system, supported)`.
- [ ] **Step 5: Run** the new tests, then `flutter analyze` and the full `flutter test` — green.
- [ ] **Step 6: Commit** `feat: remember the chosen app language`.

### Task 3: The Language section in Settings

**Files:**
- Modify: `lib/src/views/settings_view.dart` (new section after the Vault card, before "AI Insights Data")
- Create: `lib/src/components/language_picker.dart`
- Test: `test/language_picker_test.dart`

**Interfaces:**
- Consumes: `localeSettingProvider`, `resolveAppLocale`, `lookupAppLocalizations`, `localizedApp` (test).
- Produces: `class LanguagePicker extends ConsumerWidget` — a `DropdownButtonFormField<Locale?>` (12 px radius, design guidelines) whose items are: null → `settingsLanguageSystem(language: <endonym of resolveAppLocale(platform locales, supported)>)`, then every `AppLocalizations.supportedLocales` entry labelled `lookupAppLocalizations(locale).languageName`, English first, the rest sorted by endonym. Selecting calls `select`.

- [ ] **Step 1: Write the failing widget tests** (in `ProviderScope` + `localizedApp`, prefs mocked):
  - `shows System selected by default` — the field shows `System (English)`.
  - `lists English by its own name` — open the dropdown, expect `English` among items.
  - `picking English stores it` — tap `English`, pump, expect `SharedPreferences` `app_locale` == `en`.
  - `picking System again clears it` — starting from stored `en`, pick the System item, expect no `app_locale`.
- [ ] **Step 2: Run** — FAIL.
- [ ] **Step 3: Implement `LanguagePicker`** and the Settings section: `_SectionHeader(icon: Icons.translate_rounded, title: l10n.settingsLanguageTitle)`, then the same card container the Vault section uses, holding the picker and `settingsLanguageHint` beneath it in the Vault card's hint style. Only this section's texts use `AppLocalizations` in this PR.
- [ ] **Step 4: Run** the tests, `flutter analyze`, full `flutter test` — green. Any existing test that pumps `SettingsView` without localization delegates now fails: move it onto `localizedApp`.
- [ ] **Step 5: Commit** `feat: pick the app language in Settings`.

### Task 4: The check script

**Files:**
- Create: `tool/l10n/check.dart` (CLI), `tool/l10n/src/arb.dart`, `tool/l10n/src/icu.dart`, `tool/l10n/src/hardcoded.dart`, `tool/l10n/src/report.dart`
- Create: `tool/l10n/allowlist.txt`, `tool/l10n/unmigrated.txt`, `lib/l10n/translation_state.json` (`{}`)
- Test: `test/l10n_check_test.dart` (imports `../tool/l10n/...` relatively, as `test/patch_version_test.dart` imports `../ci/patch_version.dart`)

**Interfaces:**
- Produces (CLI, run from the repo root):
  - `dart run tool/l10n/check.dart` — full report; exit 1 on any **bug**, else 0.
  - `dart run tool/l10n/check.dart --json` — the same report as JSON on stdout: `{"locales": {"<loc>": {"missing": [...], "stale": [...], "orphaned": [...], "placeholderMismatch": [...], "pluralGaps": [{"key":..., "missing":[...]}], "noLanguageName": bool}}, "hardcoded": [{"file":..., "line":..., "literal":...}]}`. The skill reads this.
  - `dart run tool/l10n/check.dart --record <locale>` — writes, for every key present in `app_<locale>.arb`, the hash of the current English text into `lib/l10n/translation_state.json`; prints the count.
- Produces (library): `CheckReport runChecks(Directory repoRoot)`; `Set<String> placeholdersOf(String icuMessage)`; `Map<String, Set<String>> pluralCategoriesOf(String icuMessage)` (selector → categories present); `const requiredPluralCategories` = `{'ru','uk','pl'}` → `{one, few, many, other}`, `{'cs','sk'}` → `{one, few, other}`, every other locale → `{one, other}` (these are the categories reachable by whole numbers; `cs`/`sk` `many` is for fractions only); `List<HardcodedHit> scanHardcoded(Directory repoRoot)`.
- **Bugs** (exit 1): placeholder mismatch; plural gap; orphaned key; missing or untranslated `languageName` (equal to `English` in a non-`en` locale); a hard-coded hit in a file not listed in `unmigrated.txt`; a key in `app_en.arb` without an `@key` description.
- **Work queue** (exit 0, reported): missing, stale.
- Stale: the SHA-256 (first 12 hex chars) of the English message differs from `translation_state.json[locale][key]`, or the key is translated but has no record.
- Hard-coded scan: Dart files under `lib/src/{views,components,providers,sync,storage,logic}` except `*.g.dart`, `*.freezed.dart` and `lib/src/logic/period_stats_markdown.dart`. A hit is a single- or double-quoted literal (interpolations included) whose text, with `${…}`/`$name` removed, contains a word of 2+ letters and either a space or a leading capital letter; ignored: `import`/`export`/`part` lines, `@`-annotations, lines calling `log(`, map keys followed by `:` in JSON-shaped code are **not** ignored by rule (use the allowlist). `allowlist.txt`: one `path:literal` or `path:*` per line, `#` comments. `unmigrated.txt`: one path per line, the files PR 2 still has to migrate; generated by running the scan once now.

- [ ] **Step 1: Write the failing tests** against fixture ARB maps (no file I/O except one end-to-end test on a temp dir):
  - `placeholdersOf('Folder {path} on {host}')` == `{'path','host'}`; nested: `placeholdersOf('{count, plural, one{{count} file in {path}} other{{count} files in {path}}}')` == `{'count','path'}`.
  - `pluralCategoriesOf('{n, plural, one{a} few{b} other{c}}')` == `{'n': {'one','few','other'}}`; `=0{…}` is reported as `=0` and never satisfies a category.
  - `cs translation without few is a plural gap`; `cs translation with one/few/many/other has no gap`; `ru translation without many is a plural gap`; `de translation with only other is a plural gap (one missing)`.
  - `renamed placeholder in a plural branch is a mismatch` (`{path}` → `{cesta}` inside `few{}`).
  - `missing and stale keys are reported, not bugs`: temp repo with `app_en.arb` {a, b}, `app_ru.arb` {a}, state for `ru.a` = hash of an older English text → `missing: [b]`, `stale: [a]`, exit code 0.
  - `orphaned key is a bug`; `untranslated languageName is a bug`; `English key without description is a bug`.
  - Hard-coded: `"Text('Sync failed')" is a hit`; `"log('x happened')" is not`; `"import 'package:a/b.dart';" is not`; `a file listed in unmigrated.txt is reported but not a bug`; `an allowlisted literal is not reported`.
- [ ] **Step 2: Run** `flutter test test/l10n_check_test.dart` — FAIL.
- [ ] **Step 3: Implement** the library and the CLI. The ICU reader only needs: plain text, `{name}` arguments, `{name, plural|select, case{message}...}` with nested messages, and `'`-quoting per ICU (gen-l10n default `use-escaping: false` means quotes are literal — match that: treat `'` as text).
- [ ] **Step 4: Generate the baseline**: run the scan, write every file with hits to `unmigrated.txt` (sorted), seed `allowlist.txt` only with entries in files that are **not** expected to change in PR 2 (e.g. HTTP headers in `*_api.dart` if those files have no other hits). Run `dart run tool/l10n/check.dart` — exit 0.
- [ ] **Step 5: Add** `testWidgets`-free test `repository passes the structural checks` in `test/l10n_check_test.dart`: `runChecks(Directory.current)` has no bugs.
- [ ] **Step 6: Run** the full `flutter test` and `flutter analyze` — green.
- [ ] **Step 7: Commit** `feat: check translations for gaps, drift and hard-coded strings`.

### Task 5: The `l10n-sync` skill, the glossary and the docs

**Files:**
- Create: `.claude/skills/l10n-sync/SKILL.md`
- Create: `lib/l10n/GLOSSARY.md`
- Modify: `AGENTS.md` (Current Progress, Architecture, Delivery Workflow), `doc/02_architecture.md` if it lists `lib/` folders, `CHANGELOG.md`
- Test: none (docs); the skill is exercised for real in PR 4.

**Interfaces:**
- Consumes: the check CLI and its JSON (Task 4), `--record`.

- [ ] **Step 1: Write `GLOSSARY.md`.** A table per concept, one column per locale: `en`, `ru`, `uk`, `cs`, `sk`, `pl`, `it`, `de`, `ka`, `es`, `pt_BR`, `tr`. Rows (English as the app says it today): Period, Next period, Category, Mandatory, Optional, Limit, Budget, Spent, Remaining, Over budget, Income, Planned payment, Payment, Due date, Overdue, Daily allowance, Safe per shop, Template, Base currency, Tag, Vault, Sync / Synced, Offline, Token, Repository, Branch, Folder, Conflict copy, Dashboard, Stats, Settings. Then a "Form of address" table copied from the spec (ru вы, uk ви, cs/sk vy, pl ty, de du, it tu, ka თქვენ; impersonal first), and "Style rules": keep placeholders and ICU syntax untouched; brand names (FlatPlan, GitHub, GitLab, Gitea, Forgejo) never translated; no exclamation marks; sentence case where the language uses it. The second-wave columns may be filled now. The author reviews this file in the PR.
- [ ] **Step 2: Write the skill** with superpowers:writing-skills. Frontmatter `name: l10n-sync`, a description that triggers on "sync translations", "translate new strings", "доперевод", "add a language". Body: the loop from the spec's "The `l10n-sync` skill" section, concretely:
  1. Branch `fix/l10n-sync-<YYYY-MM-DD>` from `main` (or stay on the current branch when the user says so).
  2. `dart run tool/l10n/check.dart --json`; stop and report if it lists bugs other than hard-coded hits.
  3. Hard-coded hits outside `unmigrated.txt`: move each literal into `app_en.arb` (key prefixed by screen/feature, `@key` description saying where it shows and what each placeholder holds), replace the literal with `AppLocalizations.of(context).<key>` (or the typed-value renderer when the text is born outside a view), allowlist only machine text.
  4. Per locale, translate `missing` + `stale` keys from the English text, the `@key` description and `GLOSSARY.md`; keep every placeholder name; give every plural the categories `requiredPluralCategories` lists for that locale; remove orphaned keys; then `--record <locale>`.
  5. `add <locale>`: create `app_<locale>.arb` with `@@locale` and a translated `languageName`, add a glossary column, note in the PR whether Outfit and the bundled companion fonts cover its script.
  6. `flutter gen-l10n`, `flutter analyze`, full `flutter test`, `dart run tool/l10n/check.dart` exit 0.
  7. CHANGELOG `### Fixed` line ("Translations caught up for …"), commit `fix: catch up translations`, push, `gh pr create`.
  Also a red-flags table: never translate a placeholder name, never shorten a translation to fit a layout (fix the layout), never `--record` a locale whose keys were not reviewed in this run.
- [ ] **Step 3: Update `AGENTS.md`**: Current Progress (i18n foundation in, link to the spec); Key Architecture gains `lib/l10n/` (ARB, generated `AppLocalizations`, `delegates.dart`, `GLOSSARY.md`, `translation_state.json`) and `tool/l10n/`; Delivery Workflow gains "**A new or changed UI text goes into `lib/l10n/app_en.arb` in the same PR** (a string literal in `lib/src` fails `flutter test`); translations are caught up by the `l10n-sync` skill."
- [ ] **Step 4: CHANGELOG** under `## [Unreleased]` → `### Added`: "A Language setting in Settings (System or a chosen language), remembered between launches. English is the only language so far; translations follow."
- [ ] **Step 5: Run** `flutter analyze`, full `flutter test`, `dart run tool/l10n/check.dart` — clean / green / exit 0.
- [ ] **Step 6: Commit** `docs: add the l10n-sync skill, glossary and translation rules`.
