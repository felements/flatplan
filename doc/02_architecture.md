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
   - `VaultResolver` turns a `Vault` into an `OpenVault`: a `VaultWorkspace` to write through, plus, for remote vaults, a `SyncScheduler` around the `SyncEngine`. Platform quirks (macOS security-scoped bookmarks, missing folders, unknown provider kinds, missing secrets) live here and surface as a `VaultAccessProblem` (`vault_access_problem.dart`) in `accessError` (the repository provider turns it into `VaultUnavailable`).
   - `SyncEngine` moves files between the local mirror and a `RemoteStore` (list tree with versions, read, write a batch). Conflicts resolve newest `last_modified` wins with the loser kept as a side file; interrupted pushes heal on the next run. A failed round is a `SyncProblem` (`sync_problem.dart`: unreachable, token or certificate rejected, repository renamed, push refused, and so on); the providers throw them, `SyncFailure` carries them, and `sync.json` keeps the last one as `last_problem` (an older `last_error` string still loads, as an untranslated detail).
2. **Repository Layer**:
   - `PeriodRepository`: Reads/Writes the period YAML files through a `VaultWorkspace`. `loadAll()` returns the periods that loaded plus the files that failed, each with a `PeriodLoadProblem` (`period_load_problem.dart`: not valid YAML, a missing or invalid field, and so on); `savePeriod(Period)` keeps a period's existing file name.
3. **Provider / Notifier Layer**:
   - `vaultsProvider`: the registry notifier (`select`, `add`, `updateVault`, `remove`). `openVaultProvider` resolves the selected vault and flushes the outgoing remote vault when the selection changes. `periodRepositoryProvider` is async and errors with `VaultUnavailable` when the vault cannot be opened, so nothing ever writes into a placeholder folder. The three connect-wizard controllers (`GitLabConnectController`, `GiteaConnectController`, `GitHubConnectController`) share the state in `remote_connect.dart` and report what stops them as a `ConnectProblem` (`connect_problem.dart`); so does the S3 form's `S3ConnectController` (`s3_connect_controller.dart`), which checks the fields, lists the folder, reads its marker and runs the write probe before Create. `vaultsProvider` names the first vault of a fresh install in the app language.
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
- The S3 provider (`lib/src/sync/s3/`, `s3` kind) syncs a folder (key prefix) of a bucket on any S3-compatible server, in pure Dart: `sigv4.dart` signs every request with AWS Signature Version 4 (checked against AWS's published examples), `s3_api.dart` speaks the REST API and maps every refusal to a typed `SyncProblem`, and `S3RemoteStore` uses ETags as versions, compared only for equality. A listing follows every page or fails; a missing bucket, a refused key or a failed page is never an empty folder. There is no atomic batch: before a batch the store lists the folder again and sends nothing if a version moved, then writes with `If-Match` / `If-None-Match` where the server honours them (the connect form's write probe, `s3_probe.dart`, measures that once, and the findings live in the vault's settings). On a server that ignores them, a write that lands between that listing and its own PUT can be overwritten: the documented gap, which the vault list names. A `.flatplan-vault` marker object (`s3_marker.dart`) holds the vault's random id, so a deleted or replaced folder stops sync instead of reading as empty. Self-signed servers use the shared pinned client.
- Files inside a vault: `YYYY-MM-<slug>.yaml` tracking files, an optional template file, `current_stats.md`, and any `.conflict-` side files (see `01_storage_models.md`).
- Local vaults are re-read whenever a save invalidates the period providers; there is no directory watcher, so files changed underneath by git pull show up on the next launch or vault switch.
- Remote vaults pull when opened and push 15 s after the last edit, when the app goes to the background, on "Sync now", and before switching vaults. The journal in `sync.json` keeps every pending change across restarts.

## Localization
- UI text lives in `lib/l10n/app_en.arb` (the template, every key described) and one `app_<locale>.arb` per language; `flutter gen-l10n` generates `AppLocalizations` into the same folder. A language is added by adding its ARB file, which carries its own name in `languageName` for the Settings picker.
- Views read texts through `context.l10n` and dates and amounts through `context.formats` (`AppFormats` in `lib/l10n/formats.dart`), so both follow the chosen language; `Intl.defaultLocale` is never set, which keeps the AI stats file in English formats. A sentence whose values carry their own style goes through `styledMessage`, so a translation may reorder them.
- `MyApp` passes `appLocalizationsDelegates`, `AppLocalizations.supportedLocales`, the chosen `locale` (null for System) and `resolveAppLocale` as the `localeListResolutionCallback`. `LocaleSettingsService` stores the choice as a plain language tag under `app_locale` (no `Locale`, no translations in storage); `localeSettingProvider` turns it into a `Locale` from `AppLocalizations.supportedLocales` and exposes it, and `main` reads it before the first frame. System falls back to English when the OS language is not shipped.
- Sync, storage and logic code stay free of widgets and of the translations: they report what happened as typed values, and the views turn those into text (approach A of the design, `docs/superpowers/specs/2026-12-18-internationalization-design.md`). The check script fails on an import of `lib/l10n` there. The typed values are `SyncProblem` (what a sync provider reports), `VaultAccessProblem` (why a vault cannot be opened), `PeriodLoadProblem` (why a period file cannot be read) and `ConnectProblem` (why a connect wizard cannot go on); a server's own message, a socket or TLS message, the YAML parser's message, a path or a `Location` URL travels in them untranslated, as a `detail` or a named field, and the sentence puts it in. The renderers are in `lib/src/components/`: `sync_texts.dart` (`syncProblemText`, `syncStatusText`), `vault_texts.dart` (`vaultAccessProblemText`), `connect_texts.dart` (`connectProblemText`, `folderCheckText`), `period_texts.dart` (`periodLoadProblemText`) and `error_texts.dart` (`errorText`, which names any error a view shows).
- Only English ships so far; every UI text follows the rules above.
- `tool/l10n/check.dart` reports missing, stale and broken translations and hard-coded UI strings anywhere in `lib/` (a test runs it); the `l10n-sync` skill (`.claude/skills/l10n-sync/`) catches translations up using `lib/l10n/GLOSSARY.md`.
