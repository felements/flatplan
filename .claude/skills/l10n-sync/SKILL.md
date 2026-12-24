---
name: l10n-sync
description: Use when FlatPlan's translations need to catch up with its English UI text, or a language is to be added, e.g. "sync translations", "translate new strings", "catch up translations", "add a language", "add <locale>", "доперевод", "доперевести", "синк переводов", "переведи новые строки", "обнови переводы", "добавь язык"; or when tool/l10n/check.dart reports missing or stale keys, hard-coded strings, or an English edit that broke a translation (orphaned key, placeholder mismatch, plural gap).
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
record it with `--record`, which takes exactly those keys (step 4.8).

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

## The loop

### 1. Branch

First make sure nothing is uncommitted, so switching branches takes no one's
work along:

```bash
git status --porcelain
```

If it prints anything, **stop and report to the user**; do not stash, commit
or discard their changes. Otherwise:

```bash
git switch main && git pull && git switch -c fix/l10n-sync-$(date +%F)
```

A run that adds a language is a feature, not a fix: branch
`feat/l10n-<locale>` instead, and step 7 lands it under `### Added` with a
`feat:` commit. Stay on the current branch when the user says so.

### 2. Read the check

Run from the repository root:

```bash
mkdir -p build    # git-ignored; holds this run's report and PR body
dart run tool/l10n/check.dart --json > build/l10n_check.json; echo "exit $?"
jq '{bugs, template, locales, l10nImports, hardcoded}' build/l10n_check.json
```

Exit 0: no bug. Exit 1: bugs, sorted out by the table below. Exit 2: a usage
error, an input file the check cannot read (the one line on stderr names it)
or not the repository root; the file then holds no JSON.

| Report entry | Action |
|--------------|--------|
| `locales.<loc>.missing`, `.stale` | the work queue: step 4 |
| `hardcoded` | step 3 |
| `locales.<loc>.orphaned` | delete those keys in step 4 |
| a locale's `placeholderMismatch` or `pluralGaps` on a key that is also in its `stale` | an English edit broke that translation: handle it as "Changing English text that already has translations" (below) says, then translate the key again in step 4 |
| any other bug: `template.noDescription`, `.malformed`, `.pluralGaps`, `.pluralErrors`; a locale's `placeholderMismatch` or `pluralGaps` on a key not in its `stale`, `empty`, `pluralErrors`, `noLanguageName`; `l10nImports` | **stop and report to the user.** `flutter test` fails on these, so `main` should never hold them; find out how one got in before translating on top of it |

### 3. Extract hard-coded text

For each remaining `hardcoded` hit:

- **Text a user reads** becomes a key in `app_en.arb`:
  - camelCase, prefixed by screen or feature: `dashboardOverBudgetTitle`,
    `vaultFormTokenHint`, `syncStatusOffline`;
  - `@key` `description`: where it shows and what it means; each placeholder
    gets a `type` and a `description` of what it holds, with an example;
  - counts as ICU plurals (`{count, plural, one{{count} payment} other{{count} payments}}`,
    `count` typed `int`), never `count == 1 ? … : …` in Dart; choices by
    type as ICU `select`;
  - amounts and dates formatted in Dart with `context.formats`
    (`AppFormats`) and passed in as `String` placeholders.
- **In a view or component**, replace the literal with `context.l10n.<key>`.
- **Born outside a view** (`sync/`, `storage/`, `providers/`, `logic/`): those
  layers never build UI text, so no `AppLocalizations` and no widgets there.
  Report a typed value (an enum, a sealed class, a typed exception with its
  arguments) and add its case to the view-side renderer that turns it into
  text (`lib/src/components/`: `sync_texts.dart`, `vault_texts.dart`,
  `connect_texts.dart`, `period_texts.dart`, `error_texts.dart`).
- **Machine text** (codes, formats, protocol strings, a bare brand name,
  `StateError` / `ArgumentError` programming errors) goes into
  `tool/l10n/allowlist.txt` as `path:literal`, under a `#` comment saying why.
- **English by design, never extracted:** the AI stats file
  (`lib/src/logic/period_stats_markdown.dart`), commit messages and token names
  created on a provider, log lines, user data.

Then run `flutter gen-l10n` and re-run step 2's check: the new keys now show
as `missing` in every locale.

### 4. Translate each locale

For every locale whose report, from the check re-run after step 3, has
`missing`, `stale` or `orphaned` keys:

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
   only one of them, and Russian 21 then gets the wrong form. In `ru`, `uk`
   and `pt` the `one` branch must show the count (`one{{count} файл}`, never
   `one{1 файл}` or `one{один файл}`): there `one` also covers 21, 31, 101
   (`pt`: 0). The check reports both as `pluralErrors`.
6. Delete the `orphaned` keys.
7. If the glossary changed a term since the last run, search this locale's ARB
   for the old word and re-translate those keys as well. The check cannot see
   them: their English did not change.
8. Run `dart run tool/l10n/check.dart`: no bug for this locale and nothing
   `missing`. Then record what you translated; `--record` refuses (exit 1) a
   locale with bugs:
   - `dart run tool/l10n/check.dart --record <locale> <key>…` with every
     `stale` key whose English changed and that you re-translated in this run
     (skip it when there were none);
   - then `dart run tool/l10n/check.dart --record <locale>`, which records the
     keys never recorded (the ones that were `missing`). It refuses and lists
     the keys while a key whose English changed is still unnamed: re-translate
     those, name them, run it again.

   Its `stale` is then empty. `--record <locale> --all` records every key of
   the locale; use it only when you translated or reviewed every key in this
   run, never to quiet the report.

### 5. Add a language (`add <locale>`)

1. Create `lib/l10n/app_<locale>.arb` with `"@@locale": "<locale>"` and
   `languageName` set to the language's own name, as a language list shows
   it: Русский, Čeština, ქართული. The picker and
   `AppLocalizations.supportedLocales` pick it up; no Dart change. Use the
   bare language code: gen-l10n refuses a regional file (`app_pt_BR.arb`)
   without the base one (`app_pt.arb`), so Brazilian Portuguese ships as
   `pt`, in Brazilian wording, named Português (Brasil).

   Re-run step 2's check now: the new locale shows every key but
   `languageName` as `missing`, `languageName` as `stale`, and no bug.
2. Check that `kMaterialSupportedLanguages` (package `material_ui`) has the
   language code, so Material's own texts are translated too. If not, stop and
   report.
3. If the language needs plural categories the table in step 4 lacks (`ja`:
   other only; `ar`: zero, one, two, few, many, other), stop: the check has to
   learn them first.
4. Add the locale's column to every glossary table and its row to "Form of
   address" (the form local consumer finance apps use). Ask for the author's
   review of both in the PR.
5. Translate every key (step 4), working from the check re-run in step 1.
6. Fonts: Outfit covers Latin, including Czech, Slovak, Polish, German,
   Italian, Spanish, Portuguese and Turkish. Google Sans, the companion after
   it in the theme's fallback (`lib/src/app_fonts.dart`), covers Cyrillic,
   Georgian, the combining accents and ₽ ₴ ₾ ₺ №. A language in another script (Greek, Armenian,
   Hebrew, …) needs its range added to `UNICODES` in
   `tool/fonts/build_companion.sh`, a rebuild, and its letters in the
   coverage test in `test/app_fonts_test.dart`; without that its text shows in
   whatever font the system has. Say in the PR which font draws the new
   language's script.

### 6. Verify

```bash
flutter gen-l10n
flutter analyze                    # no issues
flutter test                       # all green
dart run tool/l10n/check.dart      # exit 0; every locale 0 missing, 0 stale
```

`flutter test` includes `test/translated_layout_test.dart`, which walks every
screen and dialog in every shipped language at 1280×720 and 900×700 with the
real fonts. It fails on an overflow, a text cut short with no tooltip that
shows it whole, a field that scrolls its text out of sight, and a word broken
across two lines. Fix what it finds in the layout (Red flags, below), never by
shortening the translation. A screen or dialog it does not visit yet gets a
stop in its `_stops` list.

After adding a language or translating whole screens, also look at them:

```bash
FLATPLAN_LAYOUT_SHOTS=build/shots flutter test test/translated_layout_test.dart --plain-name "<locale> at"
```

writes a PNG per stop. A layout that fits can still read badly: a row of
cards out of line, a label far from its field.

### 7. Land

- `CHANGELOG.md`, under `## [Unreleased]`: `### Fixed` "Translations caught
  up for Czech, German and Russian: …" (what now shows translated); a new
  language goes under `### Added` (see step 1).
- `AGENTS.md`: a new language joins the list in the Internationalization line
  under "Current Progress".
- Commit `fix: catch up translations`; a new language:
  `feat: translate the app into <Language>`.
- Write the PR body to `build/l10n_pr_body.md`: per locale the number of keys
  translated, the strings extracted, any glossary change for the author to
  review, and for a new script the font note. Then:

  ```bash
  git push -u origin HEAD
  gh pr create --base main --title "fix: catch up translations" --body-file build/l10n_pr_body.md
  ```

  The title is the commit headline.

## Changing English text that already has translations

This applies to every PR that edits `app_en.arb`, a feature PR as much as step 3
here. Once a key has translations, some English edits turn `flutter test` red:

| English edit | The check reports | In the same PR |
|--------------|-------------------|----------------|
| wording only | `stale` (not a bug) | nothing; the next run re-translates it |
| key removed or renamed | `orphaned` (bug) | delete the old key from every `app_<locale>.arb` |
| placeholder added, dropped or renamed; a select case added, dropped or renamed | `placeholderMismatch` (bug) | delete the key from every `app_<locale>.arb`, or update every translation properly |
| text turned into a plural, or a plural added | `pluralGaps` (bug) | the same |

A removed key simply goes. A renamed key's new name, and a key deleted from
the translations because its placeholders, select cases or plural changed,
come back as `missing`, and the next `l10n-sync` run translates them.

## Red flags

| Thought | Reality |
|---------|---------|
| "The placeholder reads better translated (`{cesta}`)" | Placeholder names are code. Keep them exactly. |
| "Too long for the button or the sidebar, I'll shorten it" | Keep the right translation and fix the layout (wrapping, `Flexible`, an ellipsis with a tooltip). |
| "`--record --all` every locale so the report comes back clean", or "name every stale key so `--record` stops refusing" | Name only keys you re-translated in this run. A recorded key never shows as stale again, so recording a translation nobody updated hides it for good. |
| "Copy the English in for now, so `missing` goes away" (or so an orphaned or mismatched key passes) | Leave it missing, or delete the broken key: English shows at runtime and the next run finds it. A copied text gets recorded as translated and never comes back. |
| "Allowlist the text to make the check pass" | Extract it (step 3). `allowlist.txt` is for machine text a user never reads as a sentence. |
| "Edit `translation_state.json` or `app_localizations*.dart` by hand" | `--record` and `flutter gen-l10n` write them. |
| "`=1{…}` reads nicer than `one{…}`" | Use `one`. With both, Russian and Ukrainian 21 break. |
| "Translate GitHub's menu path or the permission names" | Text quoted from a provider's page stays English, as the provider shows it. |
| "A synonym reads less repetitive" | Use the glossary term, inflected as the sentence needs. |
