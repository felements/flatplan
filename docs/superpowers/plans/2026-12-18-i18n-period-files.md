# i18n Extraction, part 3 (period files) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Report an unreadable period file as a typed problem the Settings list names in the app language, give new period files readable ASCII names in every planned alphabet, and end the extraction: no file is left unmigrated, and the list that tracked them goes.

**Architecture:** A sealed `PeriodLoadProblem` in `storage/` replaces the English `PeriodLoadFailure.message`, and `periodLoadProblemText` in `components/` renders it (the spec's approach A). `asciiSlug`, a pure function in `storage/`, turns a period name into the slug `PeriodRepository` puts in a new file's name. `tool/l10n/unmigrated.txt` and the code that reads it are deleted once nothing is listed.

**Tech Stack:** Flutter 3.50 `gen-l10n`, `json_serializable` (`checked`), `yaml`.

**Spec:** `docs/superpowers/specs/2026-12-18-internationalization-design.md` (PR 2, "Extraction"; sections "Period file names" and "Texts produced outside the views (approach A)"). Handoff doc: https://claude.ai/artifact/S7cxZEdEZSd9qx8vzSEX5K.

**Where this sits:** PR **2c**, the last of the three extraction PRs. 2a (#45) and 2b (#46) are merged, so this one branches from `main`.

## Global Constraints

- Branch `feat/i18n-period-files`. Conventional commits ending with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- After every task: `flutter gen-l10n` leaves no diff, `flutter analyze` is clean, `dart run tool/l10n/check.dart` exits 0, the full `flutter test` is green.
- Only `en` ships; no other ARB file is created. `storage/` never imports `lib/l10n`.
- Existing files are never renamed. The slug stays `[a-z0-9_]`. A name with nothing to transliterate keeps today's fallback, the period id.
- The YAML parser's, Dart's and the file system's own words travel as a `detail`, untranslated.
- English texts already on screen keep their wording: `line 4, column 2: …`, `top level is not a mapping`. The one change is a file with a missing or wrong field, which now names the field.
- Run `dart format` only on new files; the touched files are not formatted as a whole.

## Review Focus

- A name in decomposed Unicode (macOS, some keyboards: `r` + U+030C, `и` + U+0306) gets the same slug as its composed form, not a slug broken by `_`. (Task 1)
- A Georgian name typed with Caps Lock (Mtavruli capitals, which Dart's `toLowerCase` leaves alone) gets the same slug as in small letters. (Task 1)
- Two names that only differ in letters that fold together (`Září`, `Zari`) in the same month get two files. (Task 1)
- A period saved before this change under a degraded name (`2026-12-2026.yaml`) keeps that file when saved again. (Task 1)
- A wrong field inside a category, not at the top of the file, is still named. (Task 2)

---

### Task 1: Readable file names in every planned alphabet

**Files:**
- Create: `lib/src/storage/file_slug.dart`
- Modify: `lib/src/storage/period_repository.dart` (`_newFilename`)
- Test: `test/storage/file_slug_test.dart`, `test/storage_test.dart`

**Interfaces:**
- Produces: `String asciiSlug(String name)`: lower-case `[a-z0-9_]`, no leading, trailing or doubled `_`; empty when `name` has no letter or digit it knows.

- [ ] **Step 1: Write the failing tests** in `test/storage/file_slug_test.dart`, one table of name → slug:

| Name | Slug |
|---|---|
| `October 2025 Budget!` | `october_2025_budget` |
| `  --March--  ` | `march` |
| `Декабрь 2026` | `dekabr_2026` |
| `Щучий ёж, объём` | `shchuchiy_yozh_obyom` |
| `Грудень 2026` | `gruden_2026` |
| `Їжак, Євген, ґанок, січень` | `yizhak_yevgen_ganok_sichen` |
| `Září`, `Příliš žluťoučký kůň` | `zari`, `prilis_zlutoucky_kun` |
| `Máj, ľad, vŕba, stĺp, kôň` | `maj_lad_vrba_stlp_kon` |
| `Październik`, `Żółć, łąka, źrebię` | `pazdziernik`, `zolc_laka_zrebie` |
| `März`, `Straße`, `STRAẞE` | `marz`, `strasse`, `strasse` |
| `Perché, città` | `perche_citta` |
| `Año, março, coração` | `ano_marco_coracao` |
| `Şubat, Ağustos, ılık, İstanbul` | `subat_agustos_ilik_istanbul` |
| `დეკემბერი 2026` | `dekemberi_2026` |
| `ჭაღი, ყვავი, ძმა, წყალი, ჯიხვი, ჟოლო` | `chaghi_qvavi_dzma_tsqali_jikhvi_zholo` |
| `Dovolená / Отпуск / შვებულება` | `dovolena_otpusk_shvebuleba` |
| `12月`, `दिसंबर`, `!!! --- ***`, `` | `12`, ``, ``, `` |

  Plus two tests: `Září` and `май` decomposed (`Za\u0301r\u030Ci\u0301`, `маи\u0306`) give `zari` and `may`, as composed; `ᲓᲔᲙᲔᲛᲑᲔᲠᲘ` gives `dekemberi`.

  In `test/storage_test.dart`: a period `Декабрь 2026` starting 2026-12-01 is saved as `2026-12-dekabr_2026.yaml`; `Září` and `Zari` starting 2026-09-01 as `2026-09-zari.yaml` and `2026-09-zari-2.yaml`; a period held in `2026-12-2026.yaml`, loaded and saved again, stays there; a name in an alphabet without a table (`दिसंबर`) falls back to the period id.

- [ ] **Step 2: Run them.** `flutter test test/storage/file_slug_test.dart test/storage_test.dart`. Expected: the slug file does not compile; with a stub, the new names fail.

- [ ] **Step 3: Implement `asciiSlug`** in `lib/src/storage/file_slug.dart`: shift Mtavruli (U+1C90–U+1CBF) to Mkhedruli (−0xBC0), `toLowerCase()`, drop combining marks (U+0300–U+036F), map each letter through one `Map<String, String>`, then today's two replacements. The decomposed `й` and `ї` must not lose their mark first: `и` + U+0306 → `й`, `і` + U+0308 → `ї`, `е` + U+0308 → `ё`.
  - Russian and Ukrainian share one table: `г g, ґ g, е e, є ye, ё yo, ж zh, и i, і i, ї yi, й y, х kh, ц ts, ч ch, ш sh, щ shch, ы y, э e, ю yu, я ya`; `ъ` and `ь` are dropped; the rest letter for letter.
  - Georgian: the 33 letters by the national system without its apostrophes (`ჟ zh, ღ gh, ყ q, შ sh, ჩ ch, ც ts, ძ dz, წ ts, ჭ ch, ხ kh, ჯ j`).
  - Latin: every lower-case letter with a diacritic in Latin-1 and Latin Extended-A folds to its base; `ß ss, æ ae, œ oe, ø o, ł l, đ d, ð d, þ th, ı i`; also `ș s, ț t`.
  - `_newFilename` calls `asciiSlug(period.name)` in place of its own replacements; the id fallback and the template rule stay.

- [ ] **Step 4: Run the tests.** Same command. Expected: PASS.
- [ ] **Step 5: Docs.** `doc/01_storage_models.md`, Period Data File: say what the slug does with Latin diacritics, Cyrillic and Georgian, and the id fallback. CHANGELOG, Fixed.
- [ ] **Step 6: Commit** `fix: give new period files readable names in Cyrillic, Georgian and accented Latin`.

### Task 2: A period file that cannot be read, as a typed problem

**Files:**
- Create: `lib/src/storage/period_load_problem.dart`, `lib/src/components/period_texts.dart`
- Modify: `build.yaml` (`checked: true`) and the regenerated `lib/src/models/*.g.dart`, `lib/src/storage/period_repository.dart`, `lib/src/components/period_load_warning.dart`, `lib/l10n/app_en.arb`
- Test: `test/storage_test.dart`, `test/period_texts_test.dart` (new), `test/period_load_warning_test.dart`

**Interfaces:**
- Produces, in `period_load_problem.dart`, with value equality and a debug `toString`:
  - `sealed class PeriodLoadProblem`
  - `PeriodYamlInvalid({required int line, required int column, required String detail})`, 1-based
  - `PeriodNotAMapping()`
  - `PeriodFieldMissing(String field)`: the field is absent or null
  - `PeriodFieldInvalid(String field, {required String detail})`
  - `PeriodUnreadable({required String detail})`: anything else, such as a file-system error
- `PeriodLoadFailure({fileName, location, problem})`; `message` goes.
- `String periodLoadProblemText(AppLocalizations l10n, PeriodLoadProblem problem)`.

**Why `checked`:** `_describeLoadError` has a branch for `CheckedFromJsonException`, which names the field, but the generated code never throws it because `checked` is off. A file without a `name` shows "type 'Null' is not a subtype of type 'String' in type cast".

- [ ] **Step 1: Write the failing tests.** `test/storage_test.dart`, `loadAll` reports:
  - `foo: [1, 2` → `PeriodYamlInvalid(line: 1, column: 11, detail: "While parsing a flow sequence, expected ',' or ']'.")`
  - a list → `PeriodNotAMapping()`
  - no `name` → `PeriodFieldMissing('name')`; `name:` (null) → the same
  - `start_date: not-a-date` → `PeriodFieldInvalid('start_date', …)` with a detail containing `Invalid date format`
  - `name: 2026` → `PeriodFieldInvalid('name', …)`
  - a category without a `name` → `PeriodFieldMissing('name')`; a category with `limit: much` → `PeriodFieldInvalid('limit', …)` (use the model's real key)
  - a workspace whose read throws `FileSystemException` → `PeriodUnreadable` with the exception's text

  `test/period_texts_test.dart`, in English:
  - `line 4, column 2: bad indentation`
  - `top level is not a mapping`
  - `missing field "name"`
  - `invalid field "start_date": Invalid date format`
  - `PeriodUnreadable` shows its detail

  `test/period_load_warning_test.dart`: `_failure` takes a problem; the same expected texts.

- [ ] **Step 2: Run them.** Expected: they do not compile (no `PeriodLoadProblem`).
- [ ] **Step 3: Implement.** Turn `checked` on and run `dart run build_runner build`; keep only the changes under `lib/src/models/`. Keys, each described: `periodLoadYamlInvalid(line, column, detail)` (both numbers as `int`), `periodLoadNotAMapping`, `periodLoadFieldMissing(field)`, `periodLoadFieldInvalid(field, detail)`. A `CheckedFromJsonException` with a key is `PeriodFieldMissing` when its `map[key]` is null, else `PeriodFieldInvalid`; without a key it is `PeriodUnreadable`. The list renders `periodLoadProblemText(context.l10n, failure.problem)`. The developer log prints the problem's debug form.
- [ ] **Step 4: Run the tests**, then the full suite. Expected: PASS. `check.dart` now fails on purpose: `unmigrated.txt lists lib/src/storage/period_repository.dart, which has no hard-coded text left`. Drop the line in this commit.
- [ ] **Step 5: CHANGELOG**, Fixed: a period file with a missing or wrong field names the field.
- [ ] **Step 6: Commit** `refactor: report an unreadable period file as a typed problem`.

### Task 3: End the extraction

**Files:**
- Delete: `tool/l10n/unmigrated.txt`
- Modify: `tool/l10n/check.dart`, `tool/l10n/src/report.dart`, `tool/l10n/src/hardcoded.dart` (`parsePathList`), `tool/l10n/allowlist.txt` (header), `test/l10n_check_test.dart`, `.claude/skills/l10n-sync/SKILL.md`, `AGENTS.md`, `doc/02_architecture.md`

**Why delete it:** the list excused files the extraction had not reached. With none left it could only let new hard-coded text through.

- [ ] **Step 1: Write the failing test** in `test/l10n_check_test.dart`: in a repository whose `tool/l10n/unmigrated.txt` names a file with a hard-coded text, `runChecks` still counts the hit as a bug (exit 1). Change the JSON test to expect no `unmigrated` and no `unmigratedWithoutHits`.
- [ ] **Step 2: Run it.** Expected: FAIL (exit 0).
- [ ] **Step 3: Remove** `unmigratedPath`, `CheckReport.unmigrated`, `unmigratedHits`, `unmigratedWithoutHits`, `hardcodedBugs` (every hit is one), `parsePathList`, the JSON fields and their tests. The summary line becomes `Hard-coded strings: 0 bugs`. In the skill: the Files row, the `jq` filter, the report row and the red flag go.
- [ ] **Step 4: Docs.** `AGENTS.md`: rewrite the i18n bullet of Current Progress to what is true now (texts in the ARB, typed problems named by the views, only English ships, what comes next); add `period_load_problem.dart`, `file_slug.dart` and `period_texts.dart` to Key Architecture; drop the `unmigrated.txt` mentions. `doc/02_architecture.md`: `PeriodLoadProblem` in the typed values and the repository layer; the "Only English ships" bullet.
- [ ] **Step 5: Run everything** in Global Constraints. Expected: all green, `OK: no bugs.`
- [ ] **Step 6: Commit** `chore: end the text extraction, drop the list of unmigrated files`.
