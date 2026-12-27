# Stage 1: Storage Structure & Models

## Overview
The app stores everything as **YAML files** inside a **vault**: a named folder of period files. A vault is a local folder (the default one lives in the application support directory; the user can also pick any folder) or a remote location: a folder in a GitLab, Gitea, Forgejo or GitHub repository, a folder (key prefix) of an S3-compatible bucket, or a folder on a WebDAV server (Nextcloud, ownCloud, a NAS) today, which the app mirrors locally and syncs. To prevent merge conflicts and line drift in Git, all YAML keys must be sorted alphabetically when saved. The exception is the list of fact expenses which must preserve chronological order (implemented via an incrementing order number or timestamp for each expense record). Every tracking period (e.g., a month) is represented by a single YAML file.

## File Types
1. **Period Data File** (`YYYY-MM-<slug>.yaml`, e.g. `2026-09-september.yaml`): Contains all data (categories, planned, and factual expenses) for a specific period. The slug is derived from the period name (`asciiSlug`) and holds only `a-z`, `0-9` and `_`: Latin letters lose their diacritics ("Září" → `zari`), and Russian, Ukrainian and Georgian ones are spelled in Latin ("Декабрь 2026" → `2026-12-dekabr_2026.yaml`). A name with no letter or digit the app can spell (Hindi, Arabic) gets the period's id instead. A new period never takes a name another period's file already holds, nor the name of a file that fails to load (kept for the user to repair): it gets the next numbered name instead, e.g. `2026-09-september-2.yaml`. A period keeps its file name when renamed or moved.
2. **Template File** (`<slug>.yaml` with `template` in the name): A base structure without factual expenses, used to quickly instantiate a new period. Numbered the same way when the name is taken (`template-2.yaml`).
3. **Stats Snapshot** (`current_stats.md`): A derived Markdown summary of the current period for AI insights, plus the categories beyond their limits in each of the three previous periods; regenerated on every change and never read back.
4. **Conflict Side File** (`<name>.conflict-<yyyy-MM-dd-HHmm>.yaml`, `-2`, `-3`, … appended when that name is taken): holds the losing version when a period file was changed in two places at once. The sync engine writes one when a remote vault and the local mirror both changed the same file; the repository writes one when a save meets a file changed since the version the edit was made from (newest `last_modified` wins), when the file cannot be read, or when it keeps changing under the save. A side file never replaces another file.
5. **Copies of a period**: any period file holding a period id another file also holds, such as a conflict side file or a sync client's copy (`… (conflicted copy …).yaml`, `….sync-conflict-….yaml`, `… (1).yaml`, `…-<computer>.yaml`). The period loads from its **main file**, the one with the shortest name (then the first in code-unit order), since every sync client names its copy by adding to the original name; the others are listed as copies (`PeriodCopy`) and announced on the dashboard and in Settings. A lone side file loads as the period. FlatPlan never deletes, renames or merges a copy.
6. **Temporary File** (`.flatplan-<stamp><noise>~<target>.tmp`): every write goes to one in the vault folder first and is renamed over its target, so a sync client never sees half a file. Never listed or loaded. One a crash left behind is acted on once it is a minute old: it finishes an empty target, is removed when a period file already holds its content, and otherwise becomes a conflict side file, so the version it may hold is kept.
7. **Vault Marker**: a hidden file in the remote folder that says the folder is still this vault: `.flatplan-vault` in S3 vaults (an object holding a random 32-hex-digit id and a newline, written when the vault is created; its id and ETag are kept in the vault's settings) and `.flatplan-vault-<16 hex>` in WebDAV vaults. A sync that finds the marker missing (or, in S3, holding another id) stops instead of reading the folder as empty or as this vault. It is never mirrored, since names starting with a dot are not synced, and its name never ends in `.yaml`, so it is never a period, a copy or a change.

## Vault Files Outside the Vault
- `<app support>/vaults.json`: the vault registry (every known vault and the last selected one). Written atomically; a corrupt copy is moved to `vaults.json.broken-<stamp>` and a fresh registry is created.
- `<app support>/vaults/<vaultId>/`: a remote vault's private area holding `files/` (the mirror) and `sync.json` (the sync journal: remote versions per file, dirty names, timestamps). Local vaults created without picking a folder also live under `files/` here.
- `<app support>/vaults/<vaultId>/folder.json` and `unsaved-<key>.json` (`VaultNotes`), for every vault: whether a user-picked folder has ever held period files (so an empty mount point reads as "unavailable", not "empty"), and each edit that may not have reached the vault yet, with the name and hash of the file version it was made from. The next repository of the vault saves those edits and removes their files.
- Secrets (tokens, keys) never enter any of these files; they belong in the platform keychain (`VaultSecrets`).

## Data Models

### 1. Period
The root model representing a specific tracking timeframe.
- `id` (String): Unique identifier (e.g., UUID or "YYYY-MM").
- `name` (String): Display name (e.g., "January 2024"). Can be overridden by the user.
- `startDate` (DateTime): The exact day the period starts.
- `endDate` (DateTime): The exact day the period ends (computed based on the next period start if it exists, or as the same day in the next month, e.g., if period starts on 7th May, the last day is 6th June).
- `baseCurrency` (String): Currency code (e.g., "USD", "EUR").
- `lastModified` (DateTime): Last modification timestamp to track resume point.
- `categories` (List<Category>): All categories defined in this period.

### 2. Category
A grouping for expenses with budget limits and tracking behavior.
- `id` (String): Unique identifier.
- `name` (String): Display name.
- `description` (String?): A short description to indicate what payments could be tagged for this category.
- `isMandatory` (bool): If true, belongs to mandatory budget scope, otherwise optional/free budget.
- `limit` (double?): The overall budget limit for the category.
- `isDailyAllowance` (bool): If true, enables a daily allowance counter based on remaining limit and days left. Ignored on an income category, which older versions could save with it: read `CategoryBudget.hasDailyAllowance`, not the flag.
- `plannedExpenses` (List<PlannedExpense>): Upcoming or recurring planned expenses.
- `factExpenses` (List<FactExpense>): Actual spending records.

### 3. PlannedExpense
An expense that is expected/scheduled but hasn't necessarily occurred yet.
- `id` (String): Unique identifier.
- `description` (String): Must present a description (not just sum).
- `amount` (double): The scheduled value.
- `dueDate` (DueDate): When it should be paid. Can be:
  - Exact Date (e.g., 2024-01-15)
  - Day of Month (e.g., 15th of every month)
- `isCompleted` (bool): True if checked off (completed factually). Checking off records what was actually paid as a linked `FactExpense`; `amount` stays the plan.

### 4. FactExpense
An actual tracking entry of spent money.
- `id` (String): Unique identifier.
- `amount` (double): The exact amount spent.
- `description` (String?): Optional comment or exact merchant.
- `timestamp` (DateTime): Keeps the exact order of the tracked expenses.
- `linkedPlannedExpenseId` (String?): Set on the fact created by checking off a planned expense; holds the amount actually paid, which may differ from the plan. Removing either side unchecks or removes the other.

## Storage Operations
All reads and writes go through `VaultWorkspace` (`lib/src/storage/vault_workspace.dart`), a flat list/read/write/delete interface over the selected vault. Domain code never touches paths.
- **Load Period**: List the workspace, parse each sorted YAML into the `Period` Dart model, and report unreadable files instead of dropping them.
- **Save Period**: Serialize the `Period` Dart model into YAML, sort the keys, and write through the workspace. For a remote vault the write also marks the file dirty in `sync.json` before the bytes land.
- **Create Next Period**: Use the current period or a template. 
  - Keep `categories`.
  - Keep `plannedExpenses` (reset `isCompleted` flag).
  - Clear `factExpenses` (drop all facts, no exceptions).
