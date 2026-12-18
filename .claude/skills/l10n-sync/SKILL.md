---
name: l10n-sync
description: Use when FlatPlan's translations need to catch up with its English UI text, or a language is to be added, e.g. "sync translations", "translate new strings", "catch up translations", "add a language", "add <locale>", "доперевод", "синк переводов", "добавь язык", or when tool/l10n/check.dart reports missing or stale keys or hard-coded strings.
---

# l10n-sync: catch FlatPlan's translations up

## Overview

UI text lives in `lib/l10n/app_en.arb` (the template) and one
`lib/l10n/app_<locale>.arb` per language. `tool/l10n/check.dart` reports what
is missing, stale or broken. `lib/l10n/GLOSSARY.md` fixes the words and the
form of address. One run of this skill turns one check report into a
translated, verified PR.

**Core rule:** a key counts as translated only when you translated it in this
run from today's English text and its locale's check has no bug. Only then
`--record` that locale.

Design: `docs/superpowers/specs/2026-12-18-internationalization-design.md`.

## Files

| File | What it holds | Written by |
|------|---------------|------------|
| `lib/l10n/app_en.arb` | English messages; every key has an `@key` with a `description` and its `placeholders` | you (step 3) |
| `lib/l10n/app_<locale>.arb` | `@@locale`, `languageName` (the endonym the Settings picker shows), messages only | you (steps 4–5) |
| `lib/l10n/app_localizations*.dart` | generated, committed | `flutter gen-l10n` only |
| `lib/l10n/GLOSSARY.md` | terms per language, form of address, style rules | you, reviewed by the author in the PR |
| `lib/l10n/translation_state.json` | locale → key → hash of the English each translation was made from | `--record` only |
| `tool/l10n/allowlist.txt` | machine text the hard-coded scan ignores | you, machine text only |
| `tool/l10n/unmigrated.txt` | files whose text is not extracted yet | only ever shrinks |

## The loop

### 1. Branch

```bash
git switch main && git pull && git switch -c fix/l10n-sync-$(date +%F)
```

Stay on the current branch when the user says so.

### 2. Read the check

Run from the repository root:

```bash
dart run tool/l10n/check.dart --json | jq '{bugs, template, locales, unmigratedWithoutHits,
  hardcoded: [.hardcoded[] | select(.unmigrated | not)]}'
```

The filter drops hits in files `unmigrated.txt` lists: they are not bugs and not
this skill's work. Exit 2 means a usage error or the wrong directory.

| Report entry | Action |
|--------------|--------|
| `locales.<loc>.missing`, `.stale` | the work queue: step 4 |
| `hardcoded` (after the filter) | step 3 |
| `locales.<loc>.orphaned` | delete those keys in step 4 |
| `unmigratedWithoutHits` | delete those lines from `unmigrated.txt` |
| any other bug: `template.noDescription`, `.malformed`, `.pluralGaps`; a locale's `placeholderMismatch`, `pluralGaps`, `noLanguageName` | **stop and report to the user.** `flutter test` fails on these, so `main` should never hold them; find out how one got in before translating on top of it |

### 3. Extract hard-coded text

For each remaining `hardcoded` hit:

- **Text a user reads** becomes a key in `app_en.arb`:
  - camelCase, prefixed by screen or feature: `dashboardOverBudgetTitle`,
    `vaultFormTokenHint`, `syncStatusOffline`;
  - `@key` `description`: where it shows and what it means; each placeholder
    gets a `type` and a `description` of what it holds, with an example;
  - counts as ICU plurals (`{count, plural, one{1 payment} other{{count} payments}}`,
    `count` typed `int`), never `count == 1 ? … : …` in Dart; choices by
    type as ICU `select`;
  - amounts and dates formatted in Dart with
    `AppLocalizations.of(context).localeName` and passed in as `String`
    placeholders.
- **In a view or component**, replace the literal with
  `AppLocalizations.of(context).<key>`.
- **Born outside a view** (`sync/`, `storage/`, `providers/`, `logic/`): those
  layers never import Flutter or `AppLocalizations`. Report a typed value (an
  enum, a sealed class, a typed exception with its arguments) and add its case
  to the view-side renderer that turns it into text.
- **Machine text** (codes, formats, protocol strings, a bare brand name,
  `StateError` / `ArgumentError` programming errors) goes into
  `tool/l10n/allowlist.txt` as `path:literal`, under a `#` comment saying why.
- **English by design, never extracted:** the AI stats file
  (`lib/src/logic/period_stats_markdown.dart`), commit messages and token names
  created on a provider, log lines, user data.

Run `flutter gen-l10n` before step 4. In a checkout without a `build/` folder
it exits 1, unable to write `build/l10n_untranslated.json`: `mkdir -p build`
first.

### 4. Translate each locale

For every locale in `locales`:

1. Read its column in `GLOSSARY.md`, its form of address and the style rules.
2. Translate each `missing` and `stale` key from the English text and its
   `@key` description. A stale key's English changed: compare the old
   translation with today's English and rewrite it to match.
3. Write `"key": "message"` pairs only, in the template's key order; the `@key`
   metadata stays in `app_en.arb`.
4. Keep every placeholder name exactly, inside plural branches too.
5. Give every plural the categories its language needs (the check's
   `requiredPluralCategories`, `tool/l10n/src/arb.dart`):

   | Language | Categories |
   |----------|------------|
   | `ru`, `uk`, `pl` | one, few, many, other |
   | `cs`, `sk` | one, few, other |
   | every other | one, other |

   `=0` next to them is fine. Never `=1` together with `one`: gen-l10n keeps
   only one of them, and Russian 21 then gets the wrong form.
6. Delete the `orphaned` keys.
7. If the glossary changed a term since the last run, search this locale's ARB
   for the old word and re-translate those keys as well. The check cannot see
   them: their English did not change.
8. Run `dart run tool/l10n/check.dart`: no bug for this locale and nothing
   `missing`. Then `dart run tool/l10n/check.dart --record <locale>`, which
   empties its `stale`.

### 5. Add a language (`add <locale>`)

1. Create `lib/l10n/app_<locale>.arb` (`app_pt_BR.arb` for `pt_BR`) with
   `"@@locale": "<locale>"` and `languageName` set to the language's own name,
   as a language list shows it: Русский, Čeština, ქართული, Português (Brasil).
   The picker and `AppLocalizations.supportedLocales` pick it up; no Dart
   change.
2. Check that `kMaterialSupportedLanguages` (package `material_ui`) has the
   language code, so Material's own texts are translated too. If not, stop and
   report.
3. If the language needs plural categories the table in step 4 lacks (`ja`:
   other only; `ar`: zero, one, two, few, many, other), stop: the check has to
   learn them first.
4. Add the locale's column to every glossary table and its row to "Form of
   address" (the form local consumer finance apps use). Ask for the author's
   review of both in the PR.
5. Translate every key (step 4).
6. Fonts: Outfit covers Latin, including Czech, Slovak, Polish, German,
   Italian, Spanish, Portuguese and Turkish; it has no Cyrillic and no
   Georgian. Look at what is bundled (`fonts:` in `pubspec.yaml`,
   `fontFamilyFallback` in `lib/src/app_theme.dart`) and say in the PR whether
   the new language's script is covered.

### 6. Verify

```bash
mkdir -p build && flutter gen-l10n
flutter analyze                    # no issues
flutter test                       # all green
dart run tool/l10n/check.dart      # exit 0; every locale 0 missing, 0 stale
```

After adding a language or translating whole screens, look at those screens in
that language in the running app for overflow, and fix overflow in the layout.

### 7. Land

- `CHANGELOG.md`, under `## [Unreleased]` → `### Fixed`: "Translations caught
  up for Czech, German and Russian: …" (what now shows translated). A new
  language goes under `### Added`.
- Commit `fix: catch up translations` (a new language: `feat: translate the app
  into <Language>`).
- `git push -u origin HEAD`, then `gh pr create --base main`. In the body, give
  per locale the number of keys translated, the strings extracted, any glossary
  change for the author to review, and for a new script the font note.

## Red flags

| Thought | Reality |
|---------|---------|
| "The placeholder reads better translated (`{cesta}`)" | Placeholder names are code. Keep them exactly. |
| "Too long for the button or the sidebar, I'll shorten it" | Keep the right translation and fix the layout (wrapping, `Flexible`, an ellipsis with a tooltip). |
| "`--record` every locale so the report comes back clean" | Record only a locale whose keys you translated and reviewed in this run, after its check is bug-free. `--record` also records keys that still have bugs, which hides them. |
| "Copy the English in for now, so `missing` goes away" | Leave it missing: English shows at runtime and the next run finds it. A copied text gets recorded as translated and never comes back. |
| "List the file in `unmigrated.txt` to make the check pass" | Extract the text (step 3), or allowlist it if it is machine text. |
| "Edit `translation_state.json` or `app_localizations*.dart` by hand" | `--record` and `flutter gen-l10n` write them. |
| "`=1{…}` reads nicer than `one{…}`" | Use `one`. With both, Russian and Ukrainian 21 break. |
| "Translate GitHub's menu path or the permission names" | Text quoted from a provider's page stays English, as the provider shows it. |
| "A synonym reads less repetitive" | Use the glossary term, inflected as the sentence needs. |
