# Stage 2: Architecture & State Management

## App Architecture Overview
The app will use a **Feature-first** (layer-by-feature) architecture to maintain high cohesion. The features align with the core entities:
1. `period_management` (Handling period lifecycle: create, load, list files)
2. `budget_dashboard` (Viewing the current period totals)
3. `category_details` (Managing planned and factual expenses inside a category)
4. `settings` (Managing default preferences and templates)

## Tech Stack & Libraries
- **Framework**: Flutter (Desktop today: Windows, macOS, Linux. Android and iOS are the next target, which is why every dependency on the storage path must work on mobile).
- **State Management**: `hooks_riverpod` or `riverpod` (v3 with code generators and riverpod_annotation) using Notifiers for predictable state mutations and easy testability.
- **Routing**: `go_router` for declarative navigation between dashboard, category details, and period creation screens.
- **Storage / File I/O**:
  - `path_provider`: resolves the application support directory, which holds `vaults.json` and each vault's app-private area. Domain code never touches paths; it writes through `VaultWorkspace`.
  - `yaml` (parsing) and `json2yaml` (or equivalent writer) to serialize models.
  - *Note*: Ensure the YAML writer sorts keys alphabetically.
- **Modelling**: `freezed` or `json_serializable` to generate `fromJson` / `toJson`.
- **Localization**: Flutter's `gen-l10n` (ARB files in `lib/l10n/`, a generated `AppLocalizations`); Material's own texts come from `material_ui`'s `GlobalMaterialLocalizations`; `intl` formats dates and numbers for the active language.

## State Management Flow
1. **Vault Layer** (`lib/src/storage/`, `lib/src/sync/`):
   - `VaultRegistryService` reads and writes `vaults.json` and migrates the pre-vault folder setting into the first vault.
   - `VaultResolver` turns a `Vault` into an `OpenVault`: a `VaultWorkspace` to write through, plus, for remote vaults, a `SyncScheduler` around the `SyncEngine`. Platform quirks (macOS security-scoped bookmarks, missing folders, unknown provider kinds, missing secrets) live here and surface as an `accessError`.
   - `SyncEngine` moves files between the local mirror and a `RemoteStore` (list tree with versions, read, write a batch). Conflicts resolve newest `last_modified` wins with the loser kept as a side file; interrupted pushes heal on the next run.
2. **Repository Layer**:
   - `PeriodRepository`: Reads/Writes the period YAML files through a `VaultWorkspace`. `loadAll()` returns the periods that loaded plus the files that failed; `savePeriod(Period)` keeps a period's existing file name.
3. **Provider / Notifier Layer**:
   - `vaultsProvider`: the registry notifier (`select`, `add`, `updateVault`, `remove`). `openVaultProvider` resolves the selected vault and flushes the outgoing remote vault when the selection changes. `periodRepositoryProvider` is async and errors with `VaultUnavailable` when the vault cannot be opened, so nothing ever writes into a placeholder folder.
   - `allPeriodsProvider` / `periodLoadFailuresProvider`: the loaded periods and the unreadable files.
   - `currentPeriodNotifier`: The active loaded `Period`. It exposes methods like:
     - `addFactExpense(categoryId, expense)`
     - `removeFactExpense(categoryId, expenseId)`
     - `togglePlannedExpense(categoryId, expenseId)`
     - `updateCategoryLimit(categoryId, newLimit)`
   - *Side-effect*: Every time the `currentPeriodNotifier` mutates the state, it debounces for 500 ms and calls `PeriodRepository.savePeriod(state)` on the repository captured at edit time, so a vault switch inside the window cannot write into the wrong vault.
4. **Computed Providers**:
   - `periodStatsProvider`: Listens to `currentPeriodNotifier` and calculates the totals (Planned to Facts, Remaining limits, Heat indicators). Keeps complex math out of the UI.

## File System Strategy
- User keeps one or more **vaults**. A local vault is a folder (which they can independently initialize as a git repository). A remote vault is mirrored locally and synced by the engine in `lib/src/sync/`. The GitLab provider (`lib/src/sync/gitlab/`), the Gitea / Forgejo provider (`lib/src/sync/gitea/`, one `gitea` kind for both servers) and the GitHub provider (`lib/src/sync/github/`, `github` kind, github.com only) push every batch as one commit and use git blob ids as file versions; GitHub builds that commit from git objects (tree, commit, then the branch moved without force) because its contents API commits one file at a time. What they share sits in `lib/src/sync/git_host/`: the blob id function, the token-expiry helpers, and the pinned-certificate HTTP client that the self-hosted-capable GitLab and Gitea providers use (github.com has a public certificate, so GitHub has no pin).
- Files inside a vault: `YYYY-MM-<slug>.yaml` tracking files, an optional template file, `current_stats.md`, and any `.conflict-` side files (see `01_storage_models.md`).
- Local vaults are re-read whenever a save invalidates the period providers; there is no directory watcher, so files changed underneath by git pull show up on the next launch or vault switch.
- Remote vaults pull when opened and push 15 s after the last edit, when the app goes to the background, on "Sync now", and before switching vaults. The journal in `sync.json` keeps every pending change across restarts.

## Localization
- UI text lives in `lib/l10n/app_en.arb` (the template, every key described) and one `app_<locale>.arb` per language; `flutter gen-l10n` generates `AppLocalizations` into the same folder. A language is added by adding its ARB file, which carries its own name in `languageName` for the Settings picker.
- Views read texts through `context.l10n` and dates and amounts through `context.formats` (`AppFormats` in `lib/l10n/formats.dart`), so both follow the chosen language; `Intl.defaultLocale` is never set, which keeps the AI stats file in English formats. A sentence whose values carry their own style goes through `styledMessage`, so a translation may reorder them.
- `MyApp` passes `appLocalizationsDelegates`, `AppLocalizations.supportedLocales`, the chosen `locale` (null for System) and `resolveAppLocale` as the `localeListResolutionCallback`. `LocaleSettingsService` stores the choice as a plain language tag under `app_locale` (no `Locale`, no translations in storage); `localeSettingProvider` turns it into a `Locale` from `AppLocalizations.supportedLocales` and exposes it, and `main` reads it before the first frame. System falls back to English when the OS language is not shipped.
- `Intl.defaultLocale` is never set, so the AI stats file keeps English number formats; a view passes the active locale to `DateFormat` / `NumberFormat` explicitly.
- Sync, storage and logic code stay free of widgets and of the translations: they report what happened as typed values, and the views turn those into text. The check script fails on an import of `lib/l10n` there.
- Only English ships so far. The budget screens already follow the rules above; the vault and sync texts and the period files are still English literals, and the next extraction PRs move them (`tool/l10n/unmigrated.txt` lists the files left).
- `tool/l10n/check.dart` reports missing, stale and broken translations and hard-coded UI strings anywhere in `lib/` (a test runs it); the `l10n-sync` skill (`.claude/skills/l10n-sync/`) catches translations up using `lib/l10n/GLOSSARY.md`.
