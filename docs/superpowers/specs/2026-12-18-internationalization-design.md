# Internationalization: the app in the viewer's language

**Date:** 2026-12-18
**Status:** Approved

## Intent

FlatPlan is about to be promoted through YouTube videos aimed at audiences
outside the English-speaking world. Today every label, hint and error is an
English string literal in the code, so a viewer who installs the app after a
Russian, Czech or Georgian video meets an English-only interface.

This work moves every user-facing text into translation resources, lets the
user pick the language in Settings (remembered between launches), ships a
first wave of translations, and adds a project skill that is run from time to
time to find new or changed English texts and bring every language up to date.

## Languages

| Wave | Locales | Notes |
|------|---------|-------|
| Source | `en` | The template; every other file is translated from it. |
| First | `ru`, `uk`, `cs`, `sk`, `pl`, `it`, `de`, `ka` | Czech and Slovak are separate languages, both required. Georgian is a small audience, but one the author cares about personally. |
| Second | `es`, `pt`, `tr` | Latin script, covered by Outfit; translation only. Lands after the first wave, through the skill. `pt` is Brazilian Portuguese: gen-l10n refuses a regional ARB (`app_pt_BR.arb`) without a base one (`app_pt.arb`), so the Brazilian wording ships as `pt` and serves Portugal too. |
| Backlog | `ja`, `hi`, `ar` | Not in this round; each gets its own issue (see Backlog). |

Chinese is deliberately left out: YouTube is blocked in mainland China, so the
promotion channel does not reach that audience.

## Goals, non-goals, anti-goals

Goals:

- Every text a user can read in the app comes from the translation resources:
  screens, dialogs, tooltips, snackbars, the connect wizards, sync status,
  vault access problems and the error messages the sync providers raise.
- Settings has a **Language** section: "System" plus every shipped language,
  each written in its own language (English, Русский, Українська, Čeština,
  Slovenčina, Polski, Italiano, Deutsch, ქართული). The choice applies at once,
  without a restart, and survives a restart.
- "System" (the default) follows the operating system's language; an OS
  language FlatPlan does not ship falls back to English.
- Plurals are correct in every shipped language ("1 день / 2 дня / 5 дней",
  "1 den / 2 dny / 5 dní").
- Dates, month names and amounts follow the chosen language ("Dec 26" →
  "дек. 26", "1 234,50 €").
- A repeatable skill finds what is missing or stale in each language and
  translates it with a fixed per-language glossary, so terms stay the same
  from run to run.

Non-goals:

- The AI stats file (`period_stats_markdown.dart`) stays English. A model reads
  it, not a person.
- User data is not translated: category names, payment notes, tags, vault names
  the user typed.
- Text that leaves the app for machines stays English: commit messages pushed
  to GitLab / Gitea / GitHub ("FlatPlan sync"), token descriptions created on
  the user's behalf, log lines, `StateError` / `ArgumentError` messages that
  only signal programming errors.
- Text a server returns (a GitHub or GitLab error message, an OS exception
  message) cannot be translated; it is shown as an untranslated detail after a
  translated lead-in.
- Right-to-left layout, CJK and Devanagari fonts: backlog.
- The store listings and README are not translated in this round.

Anti-goals:

- A screen that mixes languages because a string was missed. The check script
  (below) exists so a missed string is found, not shipped.
- English concatenation surviving into translations ("$n days remaining",
  `count == 1 ? 'file' : 'files'`). Every count goes through an ICU plural.
- A message shown in the old language after the user switched (the reason
  approach B below was rejected).
- Sync, storage and logic code depending on Flutter or on the translations.
  They stay testable as plain Dart, as today.
- A translation that silently drops or renames a placeholder, so a figure or a
  name vanishes from the sentence.

## Approaches

Three ways of handling the texts that are produced outside the views (sync
status, vault access problems, connect-wizard errors, provider exceptions):

- **A. Typed values, translated at the edge (chosen).** Sync, storage and
  provider code report *what* happened as data (an enum, a sealed class or a
  typed exception with its arguments: host, path, branch, version, server
  detail). The view turns that into text with `AppLocalizations`. Many of the
  types already exist (`SyncState`, `FolderCheckKind`, `RemoteAuthRejected`,
  `RemoteUnreachable`); the rest are added. Costs the largest refactor (about
  ten types) and the test churn on string expectations; in return a language
  switch re-renders everything at once and the lower layers stay Flutter-free.
- **B. Translations injected into providers.** Connect controllers,
  `VaultResolver` and `SyncStatus` would receive `AppLocalizations` and keep
  building finished strings. Smallest diff, but a message already stored
  (`accessError`, `connectError`, `lastError`) keeps the old language after a
  switch, and the sync and storage layers start depending on UI translations.
- **C. Screens only; errors stay English.** Fastest, but a non-English user
  meets English exactly where it hurts most: the vault connect wizard and the
  sync errors.

The author chose **A**.

The translation mechanism itself is Flutter's standard `gen-l10n` (ARB files,
generated `AppLocalizations`, `flutter_localizations` for Material's own
texts). It handles ICU plurals and selects, needs no third-party package, and
ARB is understood by every translation tool should a human translator join
later. Alternatives (`slang`, `easy_localization`) bring nothing this project
needs.

## Design

### Resources

- `l10n.yaml` at the project root; ARB files in `lib/l10n/`
  (`app_en.arb` is the template, `app_<locale>.arb` per language). The
  generated `AppLocalizations` sources are written into `lib/l10n/` and
  committed, like the project's `*.g.dart` and `*.freezed.dart` files.
- Keys are camelCase and grouped by screen or feature through a prefix
  (`settingsLanguageTitle`, `vaultFormTokenHint`, `syncStatusOffline`), so a
  translator sees the context. Every template entry carries an `@key`
  description saying where the text appears and what each placeholder holds.
- Counts use ICU plurals; choices that depend on a type use ICU `select`.
- A text missing from a translation falls back to English at runtime (gen-l10n's
  behaviour). Every push to `main` is a public release, so between two runs of
  the skill a new English text ships untranslated inside a translated screen.
  The author accepts that: the skill is run periodically, and a PR that adds an
  English string is not blocked on its translations.
- What is **not** accepted is a text that never reaches the resources: a
  user-facing string literal left in code fails `flutter test` (see the check
  script). AGENTS.md gains the rule: a new or changed UI text goes into
  `app_en.arb` in the same PR; translations are caught up by `l10n-sync`.

### The language setting

- `LocaleSettingsService` (in `lib/src/storage/`, next to
  `AiStatsSettingsService`) stores the chosen language tag in
  `shared_preferences` under `app_locale`; absent means "System".
- A Riverpod notifier (`localeSettingProvider`, in `lib/src/providers/`) exposes
  the stored choice and a setter, following `AiStatsSettings`.
- `MyApp` passes `locale:` (null for System), `supportedLocales:` and the
  localization delegates (`AppLocalizations`, Material, Widgets, Cupertino) to
  `MaterialApp.router`. The app builds on the `material_ui` package, which
  ships its own `GlobalMaterialLocalizations`; the Material delegates come
  from there (the builder checks which delegates `material_ui` exports and
  whether `flutter_localizations` is still needed for Widgets / Cupertino).
- A stored tag FlatPlan no longer ships is treated as "System".
- The language list in Settings is built from `AppLocalizations.supportedLocales`
  plus a map of endonyms, so a new ARB file shows up in the picker once its
  endonym is added; the check script reports a supported locale without one.
- The Settings page gets a **Language** section after the Vault section, styled
  like the other sections (`_SectionHeader` + card), holding one dropdown.

### Dates and numbers

`DateFormat` and `NumberFormat` calls in views and components take the active
locale explicitly (`AppLocalizations.of(context).localeName`). `Intl.defaultLocale`
is **not** changed: it would silently switch the number format of the AI stats
file (`period_stats_markdown.dart`), which must stay English. Formats that are
file names or machine stamps (`conflict_policy.dart`,
`vault_registry_service.dart`, the period file names) stay locale-independent.

### Period file names

`PeriodRepository._newFilename` keeps only `[a-z0-9]` from the period name, so
the names a translated hint invites degrade: "Декабрь 2026" →
`2026-12-2026.yaml`, "Září" → `2026-09-z.yaml`, "დეკემბერი" → the period id.
The connect wizard shows these names so the user can confirm a folder, and a
period keeps the file name it was first saved under, so the damage is
permanent for early users.

New files get an ASCII slug through transliteration: Latin letters with
diacritics are folded (`ř` → `r`, `ł` → `l`, `ß` → `ss`), Cyrillic (Russian
and Ukrainian letters) and Georgian (Mkhedruli) are transliterated with fixed
tables ("Декабрь 2026" → `2026-12-dekabr_2026.yaml`, "Září" →
`2026-09-zari.yaml`). The output stays `[a-z0-9_]`, so no sync provider,
file system or Unicode-normalisation question changes. Existing files are not
renamed. Scripts with no table (backlog languages) keep today's fallback to
the period id.

### Texts produced outside the views (approach A)

The inventory, by where the English text is born today:

| Where | Today | Becomes |
|-------|-------|---------|
| `sync/sync_status.dart` | `describe(now)` returns English; `lastError` is a `String` | `describe` moves to the view side (an extension or function taking `AppLocalizations`); `lastError` carries the typed failure, not its English text |
| `sync/remote_store.dart`, provider `*_api.dart` and `*_remote_store.dart` | `RemoteUnreachable('Could not reach $host: …')`, `RemoteAuthRejected('GitHub rejected the token…')`, repository / branch missing, push refused, rate limited, unexpected answer, redirect, listed only in part | Exceptions carry structured fields (provider, host, branch, repository, server detail, a reason kind); the view maps each to a translated sentence and appends the untranslated server detail |
| `sync/sync_engine.dart` | "The remote kept changing during sync" | A typed failure |
| `sync/sync_journal.dart` | `last_error` persisted in `sync.json` as an English string | The typed failure gets a stored form (a kind plus its arguments); an old English string read from an existing journal is shown as untranslated detail |
| `storage/vault_resolver.dart` | `accessError` strings (unsupported kind, missing secret, missing folder, could not open) | A sealed `VaultAccessProblem` with its arguments; `OpenVault.accessError` becomes that type; `VaultUnavailable` carries it |
| `providers/remote_connect.dart` | `FolderCheck.describe()` | Translated on the view side; `FolderCheck.error` keeps a typed reason plus optional server detail |
| `providers/*_connect_controller.dart` | `connectError` strings (no address, no token, token rejected, no push, archived, read-only token, classic token, redirect, version too old, no API, unreachable, unexpected) | A sealed `ConnectProblem` per wizard (or one shared), rendered by the form |
| `logic/stats_series.dart` | Subject label "All", line roles "Spent" / "Earned" | The logic exposes the subject / role; the Stats view names it |
| `storage/vault_registry_service.dart` | Default vault name "My budget" | Created in the language active at first launch (the caller passes the name); an existing vault keeps the name it has, since a vault name is user data |

The table is the builder's starting inventory, not a closed list: the check
script's hard-coded-string scan is the authority on what is left.

### The check script

`tool/l10n/check.dart`, run as `dart run tool/l10n/check.dart`, with no
network and no AI. It reports, per locale:

- **missing**: keys in `app_en.arb` absent from the locale;
- **stale**: keys whose English text changed since the translation was made.
  A sidecar file (`lib/l10n/translation_state.json`: locale → key → hash of the
  English text it was translated from) records this, because gen-l10n does not
  track it; the skill updates the sidecar after translating;
- **orphaned**: keys in the locale that the template no longer has;
- **placeholder mismatch**: a translation whose placeholders differ from the
  English ones;
- **plural forms**: an ICU plural missing a category the locale needs (`few` /
  `many` for `ru`, `uk`, `pl`, `cs`, `sk`);
- **no endonym**: a supported locale with no entry in the picker's endonym map;
- **hard-coded strings**: string literals anywhere under `lib/` (generated
  code and the AI stats file left out) that look like user-facing English and
  are not in an allowlist (keys, formats, asset names, log lines). A
  heuristic; the allowlist lives next to the script.

It exits non-zero when it finds placeholder mismatches, plural-form gaps,
orphaned keys, a missing endonym or a hard-coded string (these are bugs), and
zero with a report when only missing / stale translations are found (these
are the skill's work queue). A test runs it so `flutter test` fails on the bug
classes, which is what makes extraction part of every PR.

### The `l10n-sync` skill

`.claude/skills/l10n-sync/SKILL.md`, a project skill run from time to time
(by hand, or scheduled later). Its loop:

1. Run the check script.
2. Extract any hard-coded strings it found into `app_en.arb` (with
   descriptions), replacing the literals in code.
3. For every locale, translate the missing and stale keys, using the glossary
   and the style rules, keeping placeholders and ICU syntax intact; remove
   orphaned keys; update `translation_state.json`.
4. Run `flutter gen-l10n`, `flutter analyze`, the full `flutter test`.
5. Add a language when asked (`add <locale>`): new ARB, glossary column,
   endonym, a font-coverage note if the script is not Latin or Cyrillic.
6. Land the result like any other change: a `fix/l10n-sync-<date>` branch, a
   CHANGELOG line, a PR.

The glossary (`lib/l10n/GLOSSARY.md`) fixes each domain term per language
(Period, Category, Vault, Planned expense, Payment, Daily allowance,
Mandatory / Optional, Limit, Remaining, Rollover, Sync, Token, …; terms from
`doc/07_domain_glossary.md`) and each language's form of address. The glossary
lands in PR 1, so the author reviews the terms before any translation is
generated from them.

Form of address, confirmed by the author: impersonal wording wherever a button
or label allows it ("Сохранить", "Uložit"); where the user must be addressed:

| Locale | Form |
|--------|------|
| `ru` | вы (lower case) |
| `uk` | ви |
| `cs`, `sk` | vy |
| `pl` | ty |
| `de` | du |
| `it` | tu |
| `ka` | თქვენ |

Second-wave languages get theirs from the same rule (the form local consumer
finance apps use) when they are added.

### Fonts

Outfit covers the Latin languages of both waves (Czech, Slovak, Polish,
German, Italian, Spanish, Portuguese, Turkish all checked against its
character map) but has **no Cyrillic and no Georgian**. Without a companion
font, `ru` and `uk` render in whatever the OS falls back to, and `ka` may not
render at all on a system without a Georgian font.

The companion fonts are chosen **with the author**: two or three OFL
candidates per script (Cyrillic, Georgian) are shown side by side with
Outfit, in real FlatPlan text, and the author picks. The choice is bundled as
assets and wired through `fontFamilyFallback` in `app_theme.dart`, so Outfit
keeps drawing Latin and the companion draws only what Outfit lacks.
`doc/08_design_guidelines.md` is updated with the pairing. This is its own
deliverable; the rest of the work does not wait for it. The candidates are
shown early, so that if the author has picked by then, the fonts land before
the first wave of translations; if not, the first wave ships on the system
fallback and the fonts follow.

**Picked (2026-12-20): Google Sans for both scripts.** Of the candidates
(Cyrillic: Google Sans, SN Pro, Commissioner; Georgian: Google Sans, Noto Sans
Georgian, FiraGO) it has the shapes closest to Outfit's, covers both scripts
and ₽ ₴ ₾ ₺, and is the closest Georgian in height (2–5 % above Outfit). It is
bundled cut down to Cyrillic, Georgian, the combining accents and those
signs, weights 400–700, with Outfit's line metrics
(`tool/fonts/build_companion.sh`); `doc/08_design_guidelines.md` records the
pairing.

### Layout

German and Georgian run long. Every screen and dialog is checked in `de` and
`ka` for overflow (the 220 px sidebar, buttons, chips, the budget scale, dialog
titles) at two window sizes: 1280×720 (the Linux runner's default) and
900×700, using the running-app check (isolated vault, screenshots). In scope
is any overflow that the translation introduces, i.e. one English does not
have at the same size; overflows English already has there are filed as a
separate issue, not fixed here. Overflow is fixed in layout (wrapping,
`Flexible`, ellipsis with a tooltip), never by shortening a translation into
something wrong.

### Tests

- Unit: the setting service (store, clear, unknown tag → System); the locale
  resolution (stored → OS → English); the file-name transliteration (Russian,
  Ukrainian, Czech, Slovak, Polish, German, Georgian samples, mixed scripts,
  a name with nothing transliterable).
- Widget: picking a language in Settings changes visible text at once and
  survives a rebuild of the app with the same preferences.
- Existing widget tests: a shared helper wraps the tested widget in a
  `MaterialApp` with the localization delegates and English, so their English
  expectations keep passing unchanged.
- The view-side renderers of the typed failures get tests that every variant
  produces a non-empty text in every shipped locale, and that placeholders
  (host, path, branch, version) appear in it.
- The structural check runs as a test (above).

### Delivery

The work is tracked in a handoff doc (FlatPlan internationalization —
handoff, https://claude.ai/artifact/S7cxZEdEZSd9qx8vzSEX5K): decisions, a PR
tracker and how to resume. It lands in GitHub PRs in this order, each
reviewed by a Fable subagent before it is opened:

1. **Foundation**: gen-l10n set-up, language setting with persistence, the
   Settings picker, the test helper, the check script, the `l10n-sync` skill,
   the glossary, AGENTS.md and CHANGELOG.
2. **Extraction**: every view and component string, the typed failures of
   approach A, plurals, locale-aware dates and numbers, the transliterated
   period file names. English only; the English UI is unchanged.
3. **Fonts**: the Cyrillic and Georgian companions the author picks (before
   or after the first wave, whichever is ready first; see Fonts).
4. **First wave**: `ru`, `uk`, `cs`, `sk`, `pl`, `it`, `de`, `ka`, produced by
   running the skill (its first real run), plus the overflow check in `de` and
   `ka`.
5. **Second wave**: `es`, `pt` (Brazilian Portuguese, shipped as `pt`; see Languages), `tr`, through the skill.

### Backlog (issues only, not built now)

- `ja`: a CJK font is several megabytes per weight (or relies on system fonts);
  a strong budgeting tradition (kakeibo) is a ready hook for a video.
- `hi`: India is YouTube's largest market, but finance content there is mostly
  English or Hinglish, so a Hindi UI reaches fewer people than the numbers
  suggest; needs a Devanagari font with complex shaping.
- `ar`: right-to-left; every `EdgeInsets`, alignment, icon direction and the
  charts must be mirrored. A layout project, not a translation.

## Left to the builder

- Exact key names and how the ARB entries are grouped, within the prefix rule.
- Exact shapes of the typed failures (one shared `ConnectProblem` or one per
  provider; extension methods or free functions for rendering), as long as the
  lower layers carry no English sentence the UI shows.
- The hard-coded-string heuristic and its allowlist.
- Ordering of languages in the picker (proposed: System, English, then the
  others alphabetically by endonym).
