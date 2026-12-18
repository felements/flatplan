# i18n Extraction, part 2 (vaults and sync) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make the sync, storage and connect-wizard layers report typed problems instead of English sentences (the spec's approach A), name those problems in the views through `app_en.arb`, and move every text of the vault screens into `app_en.arb`, so that only `period_repository.dart` (PR 2c) is left in `tool/l10n/unmigrated.txt`.

**Architecture:** A sealed `SyncProblem` (thrown by the providers, carried by `SyncFailure` / `SyncStatus`, stored in `sync.json`), a sealed `VaultAccessProblem` (from `VaultResolver`), and a sealed `ConnectProblem` (from the three connect controllers) replace every English string the lower layers build. Server and OS text stays as untranslated `detail`. Renderers on the view side (`sync_texts.dart`, `vault_texts.dart`, `connect_texts.dart`) turn each problem into one translated sentence. No translation ships. The English UI stays the same except for the fixes this plan lists.

**Tech Stack:** Flutter 3.50 `gen-l10n`, `intl` 0.20, `material_ui` 1.14, Riverpod 3.

**Spec:** `docs/superpowers/specs/2026-12-18-internationalization-design.md` (PR 2, "Extraction"; section "Texts produced outside the views (approach A)"). Handoff doc: https://claude.ai/artifact/S7cxZEdEZSd9qx8vzSEX5K.

**Where this sits:** this is PR **2b** of three stacked PRs:
- 2a: budget screens, PR #45, on `feat/i18n-extract-screens`.
- 2b: this plan, on branch `feat/i18n-extract-vaults`, stacked on 2a.
- 2c: period files.

Not in scope:
- `lib/src/storage/period_repository.dart`, which is PR 2c.
- The `StateError`s the provider registrations throw when a token is missing from secure storage (`gitea_provider.dart`, `github_provider.dart`, `gitlab_provider.dart`). These are defensive paths behind the resolver's own missing-secret check, and the scan does not flag them.

## Global Constraints

- **Branch and commits.** Work on branch `feat/i18n-extract-vaults`, which already exists on top of `feat/i18n-extract-screens`. Use conventional-commit messages ending with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. An implementer on another model writes its own model name.
- **Checks after every task:**
  - `flutter gen-l10n` leaves no diff.
  - `flutter analyze` is clean. This covers `test/integration/`, which must still compile.
  - `dart run tool/l10n/check.dart` exits 0.
  - The full `flutter test` is green.
- **What not to touch.** Only `en` ships, and no other ARB file is created. `Intl.defaultLocale` is never assigned. Run `dart format` only on the files you changed.
- **Lower layers build no sentences.** Nothing in `lib/src/sync/`, `lib/src/storage/` or `lib/src/providers/` builds a sentence a user reads; they carry typed values, and the views render them.
  - `sync/` and `storage/` never import `lib/l10n`; the check enforces this.
  - A `providers/` file may import `lib/l10n` only to look up the default vault name (Task 5).
  - A problem's `toString()` (if it has one) is a debug form that is never shown. Its literal goes in `tool/l10n/allowlist.txt` with the comment `debug form, never shown`.
- **Server and OS text is carried, not translated.** This covers a server's error message, a TLS or socket message, a `Location` URL and a server version. Each travels as a `detail` (or a named field), untranslated. The view puts it in the translated sentence where today's English has it.
- **English stays as it is.** No existing expected English string is edited away. Where a test asserted a lower layer's English (`e.message`, `e.toString()`, `state.connectError`), it now renders the typed value with the English renderer and expects the **same** string: `expect(syncProblemText(enL10n, e), '<unchanged>')`. `enL10n` comes from Task 1's test helper. The only English changes allowed are these, and each one gets a test and a line in the task report:
  1. "The remote kept changing during sync; will retry later." loses its "Bad state: " prefix.
  2. A wizard that cannot reach the server shows the problem's own sentence ("Could not reach git.example.org: Connection refused"). Before, it showed:
     - Gitea and GitLab repeated the server: "Could not reach https://git.example.org. Could not reach git.example.org: …".
     - GitHub dropped the reason: "Could not reach GitHub.".
  3. Token expiry dates in the vault list use `context.formats.fullDate()` ("Token expired on Sep 1, 2026") instead of ISO `2026-09-01`.
  4. Settings shows the vault kind's label ("GitLab vault") instead of its id ("gitlab vault").
  5. A local folder whose access was refused reads 'FlatPlan could not open "/x": access was denied. Choose the folder again in the vault settings.' Before, it read '… ("/x" (FileSystemException: Access to the folder was denied)) …'.
  6. The unreachable "The vault could not be opened." fallback becomes "This vault could not be opened.".

  Any other English change is a ruling in the task report, never a silent edit.
- **Keys** are camelCase with the area's prefix:
  - `sync…`: sync problems and the status line.
  - `vaultAccess…`: access problems.
  - `vaults…`: the default vault name and the last vault.
  - `vaultBanner…`, `vaultRemove…`, `vaultSwitcher…`, `vaultList…`, `vaultForm…`, `vaultKind…`.
  - `connect…`: wizard problems and the folder check.
  - `remoteForm…`: texts shared by the three remote forms and `remote_vault_form_parts.dart`.
  - `gitlabForm…`, `giteaForm…`, `githubForm…`, `wizard…`.
  - `common…` only for a word with the same meaning on several screens. Reuse the `commonCancel`, `commonSave`, `commonAdd` and `commonLoadError` keys that already exist.

  Every key has an `@key` with a `description` saying where it appears. Each placeholder gets an `example`.
- **Texts that differ by provider.** A message whose English differs by provider is one ICU `select` on a `provider` placeholder. The case keys are `RemoteProvider.name`: `gitlab`, `github`, and `other`. `other` is Gitea / Forgejo, which the texts call "the server", and gen-l10n requires an `other` case. The description tells translators that `other` means Gitea / Forgejo.
- **Brand and machine text stays English**, goes in `allowlist.txt` with a comment, and is never moved into the ARB:
  - Brand names: "GitLab", "GitHub", "Gitea / Forgejo", and the `Forgejo $v` / `Gitea $v` server labels.
  - Commit messages: "FlatPlan sync", "FlatPlan write check".
  - The strings matched against server text: "sha does not match", "protected", and the like.
  - HTTP headers, token-form `name` / `description`, and `log()` / `FormatException` texts.
- **Rules carried over from 2a:**
  - A whole sentence is one message. A separator between independent items (`' · '`, `' … '`) may stay in code.
  - Every count is an ICU plural with `one` and `other`, never `=1` next to `one`. The count placeholder appears in every branch that shows a number.
  - Dates and amounts go through `context.formats` and reach a message as `String`. Counts reach it as `int`.
  - `context.l10n` is read in `build` or in a callback before any `await`.
  - A file leaves `unmigrated.txt` in the task that drains it.
- **Integration tests.** The integration tests (`test/integration/`, tagged `integration`) are updated like unit tests (same English, through the renderer). They must compile; running them against real servers is the controller's job at the end.

## Review Focus

1. **A `sync.json` written by today's release must still load.** Its `last_error` holds an English string; it must load without a full rescan and show the string as untranslated detail. A journal from a newer build, with an unknown `last_problem.kind`, must also load without a rescan. → Task 1's journal tests.
2. **Each problem's attention level must survive the retyping.**
   - A rejected token, a rejected certificate, and a renamed, missing, replaced or archived repository still raise the dashboard bar and "Needs attention".
   - An unreachable server still shows "Offline", not "Sync failed".
   - A refused push stays a plain "Sync failed".

   → Task 1's `SyncFailure` table test; the store tests of Tasks 2–4.
3. **The server's own words must still reach the user.** These include the push-refused reason, GitLab's "Token is expired", the TLS or socket message and the redirect target. A rewrite that drops `detail` loses the one clue the user has. → The renderer tests assert each placeholder value appears in the text, in every shipped locale (Tasks 1, 5, 6).
4. **A raw exception must still show something.** This covers a `FileSystemException` in the mirror or a `TypeError` in a provider. The line reads "Sync failed: …" with the exception's text, never an empty line or "Instance of '…'". → Task 1's test.
5. **The wizard flows that catch by type or status must keep working.**
   - The certificate-trust flow (a `CertificateRejected` caught by the Gitea and GitLab controllers opens the trust dialog).
   - The 404 → "Folder not found" / "New repository" folder checks, now that `*ApiException` becomes `RemoteRequestFailed`.

   → The existing controller and form tests stay green with unchanged English (Tasks 2–4, 6).

---

### Task 1: Sync problems: the types, the journal, the status line

**Files:**
- Create:
  - `lib/src/sync/sync_problem.dart`
  - `lib/src/components/sync_texts.dart`
  - `test/sync/sync_problem_test.dart`
  - `test/sync_texts_test.dart`
- Modify:
  - Sync layer: `lib/src/sync/remote_store.dart`, `sync_engine.dart`, `sync_journal.dart`, `sync_status.dart`, `sync_scheduler.dart`.
  - Provider APIs: the `RemoteUnreachable` / `RemoteAuthRejected` throw sites in `lib/src/sync/{gitlab,gitea,github}/*_api.dart`. Change only these sites; the rest of each file waits for Tasks 2–4.
  - Views and components: `lib/src/components/vault_switcher.dart`; `lib/src/views/vault_list_view.dart` and `dashboard_view.dart` (their calls of `describe` / `lastError` only).
  - l10n files: `lib/l10n/app_en.arb` (+ generated), `tool/l10n/unmigrated.txt`, `tool/l10n/allowlist.txt`.
  - Test helper: `test/helpers/localized_app.dart`.
- Test: the files above, plus the existing tests that touch these types. Find them with `grep -rln "RemoteUnreachable\|RemoteAuthRejected\|lastError\|SyncFailure\|describe(" test`.

**Interfaces:**
- Produces, in `lib/src/sync/sync_problem.dart`:
  - `remote_store.dart` does `export 'sync_problem.dart';` so existing imports keep working.
  - `enum RemoteProvider { gitlab, gitea, github }`. The names equal the vault kind ids.
  - `enum UnreachableReason { tls, timeout, network, busy, rateLimited }`.
  - `enum RepositoryChange { renamed, moved, missing, replaced }`.
  - `abstract interface class RemoteNeedsAttention implements Exception {}`, moved here unchanged.
  - The sealed type:
    ```dart
    sealed class SyncProblem implements Exception {
      const SyncProblem();
      bool get needsAttention => this is RemoteNeedsAttention;
      Map<String, Object?> toJson();
      static SyncProblem? fromJson(Object? json);
      static SyncProblem of(Object error);
    }
    ```
  - `toJson()` gives `{"kind": <kind>, …fields}`. Field names are snake_case, and enums are written by `.name`.
  - `fromJson`:
    - `null` → `null`.
    - A `String` (a journal from today's release) → `UnknownSyncProblem(detail: thatString)`.
    - A map with an unknown or malformed `kind` → `UnknownSyncProblem(detail: null)`. It never throws.
  - `of`: a `SyncProblem` → itself; anything else → `UnknownSyncProblem(detail: error.toString())`.

  Every variant is a `final class … extends SyncProblem` with a `const` constructor and named parameters (the constructors below show the field names and their nullability). The variants that implement `RemoteNeedsAttention` are marked:

  | Variant | kind | English (`syncProblemText`, `en`; **must equal today's text**) |
  |---|---|---|
  | `RemoteUnreachable({reason, host, int? status, int? seconds, String? detail})` | `unreachable` | tls: `Secure connection to {host} failed: {detail}` · timeout: `{host} did not answer within {seconds} s.` · network: `Could not reach {host}: {detail}` · busy: `{host} answered {status}; will retry later.` · rateLimited: `GitHub asked FlatPlan to slow down; will retry later.` |
  | `RemoteAuthRejected({provider, String? reason})` · attention | `auth_rejected` | `{GitLab / GitHub / The server} rejected the token. Replace it in the vault settings.`; with a reason: `GitLab rejected the token: {reason}. Replace it in the vault settings.` |
  | `CertificateRejected({host, subject, fingerprint})` · attention | `certificate_rejected` | `The certificate of {host} is not trusted or has changed. Trust it in the vault settings.` |
  | `RemoteRequestFailed({provider, required int status, String? detail})` | `request_failed` | `{detail}`; without a detail: `HTTP {status}` |
  | `RemoteUnexpectedAnswer({provider, detail})` | `unexpected_answer` | `Unexpected answer from {GitLab / GitHub / the server}: {detail}` |
  | `RemoteBlobIdMissing({path})` | `blob_id_missing` | `GitLab did not return a blob id for {path}` |
  | `RemoteRedirected({provider, status, String? location})` | `redirected` | `{GitHub / The server} redirects to {location}.`; without a location: `{GitHub / The server} answered HTTP {status} without saying where to.` |
  | `RemoteRepositoryChanged({provider, change, repository, String? newName})` · attention | `repository_changed` | renamed: `{repository} was renamed to {newName}. Create a new vault for it.` · moved: `{repository} has moved. Create a new vault for it.` · missing: `Repository {repository} was not found. It may have been renamed or deleted.` (github: `…was not found, or the token cannot see it. It may have been renamed or deleted.`) · replaced: `{repository} is no longer the repository this vault was created with. Create a new vault.` |
  | `RemoteRepositoryArchived({repository})` · attention | `repository_archived` | `{repository} is archived on GitHub, so nothing can be pushed to it.` |
  | `RemoteBranchMissing({branch, repository})` | `branch_missing` | `Branch '{branch}' was not found in {repository}.` |
  | `RemoteNotAFolder({path})` | `not_a_folder` | `'{path}' is a file, not a folder.` |
  | `RemotePartialListing({folder})` | `partial_listing` | `GitHub listed '{folder}' only in part, so FlatPlan will not sync it.` |
  | `RemotePushRefused({provider, branch, detail})` | `push_refused` | gitlab: `GitLab refused the push to '{branch}': {detail}. Use another branch or a token with the Maintainer role.` · github: `GitHub refused the push to '{branch}': {detail}. Check that the token has Contents: Read and write and the branch is not protected.` · other: `The server refused the push to '{branch}': {detail}. Check that the token has write:repository and the branch is not protected.` |
  | `SyncKeptChanging()` | `kept_changing` | `The remote kept changing during sync; will retry later.` (fix 1) |
  | `UnknownSyncProblem({String? detail})` | `unknown` | `{detail}`; without a detail: `Something went wrong.` (new) |

  Each sentence is one message (or one `select`) in `app_en.arb`.
- Produces:
  - `SyncFailure({required SyncProblem problem, required bool isOffline})` with `bool get needsAttention => problem.needsAttention`. `message` goes.
  - `SyncFailure.from(Object error)` sets `problem: SyncProblem.of(error)` and computes `isOffline` as today: `RemoteUnreachable`, `SocketException`, `TimeoutException` or `HttpException`.
  - `SyncEngine` throws `const SyncKeptChanging()` where it threw the `StateError`.
- Produces: `SyncJournal.lastProblem` (`SyncProblem?`), renamed from `lastError`.
  - It is written as `last_problem`. `last_error` is no longer written.
  - On load, `last_problem` is read first; when it is absent, `last_error` is read through `SyncProblem.fromJson`.
  - `SyncScheduler` and `SyncStatus` carry `lastProblem` in place of `lastError`.
  - `SyncStatus.describe` goes.
- Produces, in `lib/src/components/sync_texts.dart`:
  - `String syncProblemText(AppLocalizations l10n, SyncProblem problem)`: an exhaustive `switch`.
  - `String syncStatusText(AppLocalizations l10n, SyncStatus status, DateTime now)`, whose English equals today's `describe`:
    - `Syncing…`
    - `Offline`, and `Offline · {pending}`, with `' · '` joined in code.
    - `Sync failed`, and `Sync failed: {problem}`. The plain form is used when `lastProblem` is null, or is an `UnknownSyncProblem` with a null or empty detail.
    - `{count} change(s) pending`, as a plural.
    - `Not synced yet`.
    - The synced lines, each a whole message: `Synced just now`, `Synced {minutes} min ago`, `Synced {hours} h ago` and `Synced {days} d ago`. The last three are plurals whose English branches read the same.
- Produces, in `test/helpers/localized_app.dart`: `final AppLocalizations enL10n = lookupAppLocalizations(const Locale('en'));`.
- **Callers:**
  - `vault_switcher.dart` uses `syncStatusText` and `l10n.vaultSwitcherNeedsAttention` ("Needs attention") and is drained.
  - `vault_list_view.dart` passes `syncStatusText(...)` as its status line.
  - The dashboard's `SyncAttentionBanner(message: …)` gets `syncProblemText(l10n, problem)` when there is a problem and `l10n.dashboardSyncAttention` otherwise.

- [ ] **Step 1: Write the failing tests.**

  `test/sync/sync_problem_test.dart`:
  - One sample of every variant round-trips through `jsonDecode(jsonEncode(p.toJson()))` → `fromJson` with an equal `toJson()`.
  - `needsAttention` is true exactly for `RemoteAuthRejected`, `CertificateRejected`, `RemoteRepositoryChanged` and `RemoteRepositoryArchived`.
  - `fromJson('GitLab rejected the token.')` → `UnknownSyncProblem` with that detail.
  - `fromJson({'kind': 'from_the_future'})` and `fromJson({'kind': 'branch_missing'})` (missing fields) → `UnknownSyncProblem(detail: null)`.
  - `fromJson(null)` → `null`.
  - `SyncProblem.of(const FileSystemException('disk full', '/m/a.yaml'))` → an `UnknownSyncProblem` whose detail contains `disk full`.

  `test/sync/sync_failure_test.dart`:
  - `isOffline` is true for each `UnreachableReason`, for `SocketException` and for `TimeoutException`. It is false for `SyncKeptChanging` and `RemotePushRefused`.
  - `needsAttention` follows the table above.

  `test/sync/sync_journal_test.dart`:
  - A file holding `"last_error": "boom"` loads with `lastProblem` = `UnknownSyncProblem(detail: 'boom')` and `needsFullRescan == false`.
  - A file holding `"last_problem": {"kind": "from_the_future"}` loads with `needsFullRescan == false`.
  - `save` writes `last_problem` and no `last_error` key.

  `test/sync_texts_test.dart`:
  - **Every locale.** For every locale in `AppLocalizations.supportedLocales` and every variant sample (all reasons, changes and providers), `syncProblemText` is non-empty and contains each value its sample carries. Use these sample values: `git.example.org`, `main`, `me/budget`, `2026-05.yaml`, `503`, `30`, `Connection refused`, `https://git.example.org/new/budget`, `me/budget-2`, `Token is expired`.
  - **English.** One `expect` per row and branch of the table, with the exact strings.
  - **Status line.** These lines, exactly:
    - `Syncing…`
    - `Offline`
    - `Offline · 1 change pending`
    - `Offline · 2 changes pending`
    - `Sync failed`
    - `Sync failed: Branch 'main' was not found in me/budget.`
    - `Sync failed: disk full`, for `UnknownSyncProblem(detail: 'disk full')`
    - `1 change pending`
    - `Not synced yet`
    - `Synced just now`, for 30 s
    - `Synced 1 min ago`
    - `Synced 5 min ago`
    - `Synced 3 h ago`
    - `Synced 2 d ago`
- [ ] **Step 2: Run them.** Run `flutter test test/sync/sync_problem_test.dart test/sync/sync_failure_test.dart test/sync/sync_journal_test.dart test/sync_texts_test.dart`. Expected: FAIL to compile.
- [ ] **Step 3: Implement the types, the ARB messages and the renderers.**
  - Move the three classes out of `remote_store.dart` into `sync_problem.dart`.
  - Change the throw sites in the three `*_api.dart` files: rows "TLS", "timeout", "network", "retry later", "rate limited" and "401". GitLab passes the `error_description` reason it parses today.
  - Switch the callers.
  - Move `test/sync/sync_status_test.dart`'s `describe` cases into `test/sync_texts_test.dart`, with the same strings.
  - Update the existing tests: an English assertion renders through `syncProblemText(enL10n, …)` / `syncStatusText(enL10n, …)` and keeps its string.
  - A fixture that built `RemoteAuthRejected('…')` / `SyncStatus(lastError: 'boom')` builds the typed value: `RemoteAuthRejected(provider: …)` / `lastProblem: UnknownSyncProblem(detail: 'boom')`.
- [ ] **Step 4: Run** the tests from Step 1 and the updated ones. Expected: PASS.
- [ ] **Step 5: Drain** `remote_store.dart`, `sync_engine.dart`, `sync_journal.dart`, `sync_status.dart` and `vault_switcher.dart` from `unmigrated.txt`. The `RemoteConflict` debug `toString` and the journal's `FormatException` text go to the allowlist.
- [ ] **Step 6: Verify and commit.** Verify per Global Constraints. Commit `refactor: carry sync failures as typed problems and name them in the view`.

### Task 2: GitLab provider

**Files:**
- Modify:
  - `lib/src/sync/gitlab/gitlab_api.dart` and `gitlab_remote_store.dart`.
  - `lib/src/providers/gitlab_connect_controller.dart`. Change only its `catch` clauses; the texts are Task 6.
  - `tool/l10n/unmigrated.txt` and `allowlist.txt`.
- Test: `test/sync/gitlab/*`, `test/gitlab_connect_controller_test.dart`, `test/integration/*gitlab*`.

**Interfaces:**
- Consumes the Task 1 variants. `GitLabApiException` is deleted, and each GitLab failure maps to a variant:

  | GitLab failure | Becomes |
  |---|---|
  | Unexpected status | `RemoteRequestFailed(provider: gitlab, status, detail)`. `detail` is null where `_messageOf` fell back to `HTTP $status`. |
  | Malformed body | `RemoteUnexpectedAnswer` |
  | No blob id header | `RemoteBlobIdMissing(path)` |
  | Branch not found | `RemoteBranchMissing(branch, repository: settings.projectPath)` |
  | Push refused | `RemotePushRefused(provider: gitlab, branch, detail: <server message>)` |

  Every `on GitLabApiException catch (e) when e.status == …` becomes `on RemoteRequestFailed catch (e) when e.status == …`. Text matching uses `e.detail ?? ''`.

- [ ] **Step 1:** Update the GitLab tests. Each English assertion renders through `syncProblemText(enL10n, …)` with its string unchanged; each type or status assertion uses the new class.
  - Add a store test: a push refused with server message `You are not allowed to push into this branch` yields `RemotePushRefused` whose English is today's sentence, and `SyncFailure.from(it).needsAttention == false`.
  - Add a controller test: a folder lookup answered 404 still yields `FolderCheck.missing()`.
- [ ] **Step 2: Run them.** Run `flutter test test/sync/gitlab test/gitlab_connect_controller_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement** the mapping. The commit message (`FlatPlan sync`) and the server-text matchers go to the allowlist.
- [ ] **Step 4: Run** the tests from Step 2. Expected: PASS.
- [ ] **Step 5: Drain and commit.** Drain `gitlab_api.dart` and `gitlab_remote_store.dart`. Verify per Global Constraints. Commit `refactor: report GitLab sync failures as typed problems`.

### Task 3: Gitea / Forgejo provider

**Files:**
- Modify:
  - `lib/src/sync/gitea/gitea_api.dart` and `gitea_remote_store.dart`.
  - `lib/src/providers/gitea_connect_controller.dart`. Change only its `catch` clauses and the types it reads.
  - `tool/l10n/unmigrated.txt` and `allowlist.txt`.
- Test: `test/sync/gitea/*`, `test/gitea_connect_controller_test.dart`, `test/integration/*gitea*` / `*identity*` / `*store_contract*`.

**Interfaces:**
- `GiteaApiException`, Gitea's `RepositoryMoved` and Gitea's `RepositoryChanged` are deleted. Each Gitea failure maps to a variant:

  | Gitea failure | Becomes |
  |---|---|
  | 3xx | `RemoteRedirected(provider: gitea, status, location)` |
  | Unexpected status | `RemoteRequestFailed(provider: gitea, …)`. Keep the `message: errors[0]` join as `detail`. |
  | Malformed body | `RemoteUnexpectedAnswer` |
  | "is a file" | `RemoteNotAFolder(path)` |
  | Rename, move, 404 and id mismatch | `RemoteRepositoryChanged(provider: gitea, change: renamed / moved / missing / replaced, repository: settings.fullName, newName: …)` |
  | Branch missing | `RemoteBranchMissing` |
  | Push refused | `RemotePushRefused(provider: gitea, …)` |

  Catches by status move to `RemoteRequestFailed`. Catches of a redirect move to `RemoteRedirected`.

- [ ] **Step 1:** Update the Gitea tests the same way as Task 2.
  - Add a store test: a repository that answers 301 to `GET /repos/{owner}/{repo}` and whose new name is found yields `RemoteRepositoryChanged(change: renamed, newName: …)`, whose English is today's, with `needsAttention == true`.
- [ ] **Step 2: Run them.** Run `flutter test test/sync/gitea test/gitea_connect_controller_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement.** The commit and probe messages (`FlatPlan sync`, `FlatPlan write check`) and the server-text matchers go to the allowlist.
- [ ] **Step 4: Run** the tests from Step 2. Expected: PASS.
- [ ] **Step 5: Drain and commit.** Drain `gitea_api.dart` and `gitea_remote_store.dart`. Verify per Global Constraints. Commit `refactor: report Gitea / Forgejo sync failures as typed problems`.

### Task 4: GitHub provider

**Files:**
- Modify:
  - `lib/src/sync/github/github_api.dart` and `github_remote_store.dart`.
  - `lib/src/providers/github_connect_controller.dart`. Change only its `catch` clauses and the types it reads.
  - `tool/l10n/unmigrated.txt` and `allowlist.txt`.
- Test: `test/sync/github/*`, `test/github_connect_controller_test.dart`, `test/integration/*github*`.

**Interfaces:**
- `GitHubApiException` and GitHub's `RepositoryMoved`, `RepositoryChanged` and `RepositoryArchived` are deleted. GitHub uses the same mapping as Task 3 with `provider: github`, plus:

  | GitHub failure | Becomes |
  |---|---|
  | Archived repository | `RemoteRepositoryArchived(repository)` |
  | Listed in part | `RemotePartialListing(folder: <listed>)` |
  | Unsupported content encoding | `RemoteUnexpectedAnswer(provider: github, detail: e.message)` |

  The push-refused `detail` keeps today's normalisation, which drops the reason's trailing `.`.

- [ ] **Step 1:** Update the GitHub tests the same way as Task 2.
  - Add a store test: an archived repository yields `RemoteRepositoryArchived` with today's English and `needsAttention == true`.
  - Add a store test: a truncated listing yields `RemotePartialListing` with today's English.
- [ ] **Step 2: Run them.** Run `flutter test test/sync/github test/github_connect_controller_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement.** The commit message, the headers (`User-Agent: FlatPlan`) and the server-text matchers go to the allowlist.
- [ ] **Step 4: Run** the tests from Step 2. Expected: PASS.
- [ ] **Step 5: Drain and commit.** Drain `github_api.dart` and `github_remote_store.dart`. Verify per Global Constraints. Commit `refactor: report GitHub sync failures as typed problems`.

### Task 5: Vault access, the default vault name, removing a vault

**Files:**
- Create:
  - `lib/src/storage/vault_access_problem.dart`
  - `lib/src/components/vault_texts.dart`
  - `test/vault_texts_test.dart`
- Modify:
  - Storage: `lib/src/storage/vault_resolver.dart`, `vault_registry_service.dart`.
  - Providers: `lib/src/providers/repository_provider.dart`, `open_vault_provider.dart`, `vaults_provider.dart`.
  - Components: `lib/src/components/vault_banners.dart`.
  - Views:
    - `lib/src/views/vault_remove.dart`.
    - `dashboard_view.dart`, `settings_view.dart`, `stats_view.dart`, `category_editor_view.dart` and `category_detail_view.dart`. In these five, change only how an error becomes text.
  - l10n files: `lib/l10n/app_en.arb` (+ generated), `tool/l10n/unmigrated.txt`, `allowlist.txt`.
- Test: `test/storage/*resolver*`, `test/storage/*registry*`, `test/*vaults_provider*`, `test/open_vault_provider_test.dart`, `test/dashboard_vault_state_test.dart`, `test/settings_view_test.dart`, the vault list and form tests (for the remove dialog and the banners).

**Interfaces:**
- Produces: `sealed class VaultAccessProblem` with `final` variants, whose English must equal today's except for fixes 5 and 6:

  | Variant | English |
  |---|---|
  | `VaultKindUnsupported(kind)` | `This vault type is not supported in this version.` |
  | `VaultSecretMissing()` | `Sign in to this vault again in its settings.` |
  | `VaultFolderMissing(path)` | `The folder "{path}" could not be found. Choose it again in the vault settings.` |
  | `VaultFolderDenied(path, {String? detail})` | With a platform `detail` (a bookmark that fails to resolve): `FlatPlan could not open "{path}" ({detail}). Choose the folder again in the vault settings.` For `startAccessing` returning false (fix 5): `FlatPlan could not open "{path}": access was denied. Choose the folder again in the vault settings.` |
  | `VaultOpenFailed({String? detail})` | `This vault could not be opened: {detail}`; without a detail: `This vault could not be opened.` |

  The static `unsupportedKindError` / `missingSecretError` / `missingFolderError` constants go. `OpenVault.accessError` keeps its name and becomes `VaultAccessProblem?`.
- Produces: `VaultUnavailable(VaultAccessProblem problem)`. `repository_provider.dart` uses `open.accessError ?? const VaultOpenFailed()` (fix 6).
- Produces: `class LastVaultNotRemovable implements Exception`, thrown by `Vaults.remove` where the `StateError` was. Its English, `vaultsLastNotRemovable`, is "The last vault cannot be removed." The vault list text and the form tooltip reuse that key in Task 9.
- Produces: `VaultRegistryService.loadOrCreate({required String defaultVaultName})`, which uses the name only when it creates the first vault. `defaultVaultName` the constant goes.
  - `Vaults.build()` passes `lookupAppLocalizations(locale).vaultsDefaultName` ("My budget").
  - `locale` is `await ref.read(localeSettingProvider.future)`, or, when that is null, `resolveAppLocale(PlatformDispatcher.instance.locales, AppLocalizations.supportedLocales)`.
  - The registry never watches the language, so changing it rebuilds nothing.
  - An existing vault keeps its stored name.
- Produces, in `lib/src/components/vault_texts.dart`:
  - `String vaultAccessProblemText(AppLocalizations l10n, VaultAccessProblem problem)`.
  - `String errorText(AppLocalizations l10n, Object error)`:
    - `VaultUnavailable` → its problem's text.
    - `SyncProblem` → `syncProblemText`.
    - `LastVaultNotRemovable` → `vaultsLastNotRemovable`.
    - Anything else → `'$error'`.
  - Every `commonLoadError(detail: '$err')` and `settingsVaultOpenError(detail: '$e')` now passes `errorText(l10n, err)`. So does the remove dialog's failure message.
- The `StateError`s in `open_vault_provider.dart` guard invariants ("No vault is configured.", "superseded"). They go to the allowlist with the comment `invariant guard, never shown`.

- [ ] **Step 1: Write the failing tests.**
  - `test/vault_texts_test.dart`: every variant is non-empty in every supported locale and contains its `path` / `kind` / `detail`; the English table above holds exactly.
  - Resolver tests: they assert the typed problem (`isA<VaultFolderMissing>().having((p) => p.path, …)`), and the English through `vaultAccessProblemText(enL10n, …)` with today's strings.
  - Registry test: `loadOrCreate(defaultVaultName: 'Mein Budget')` on an empty directory creates a vault named `Mein Budget`, and a second `loadOrCreate(defaultVaultName: 'Other')` keeps `Mein Budget`.
  - `vaults_provider_test`: the first vault is still named `My budget`, and removing the last vault throws `LastVaultNotRemovable`.
- [ ] **Step 2: Run them.** Expected: FAIL.
- [ ] **Step 3: Implement.**
  - Drain `vault_banners.dart`: the broken-registry banner, "Dismiss", the pending-changes plural ("1 change is waiting to sync." / "{count} changes are waiting to sync.") and "Open vault settings".
  - Drain `vault_remove.dart`: `Remove "{name}"?`, the body text, `commonCancel`, "Remove", and `Could not remove "{name}": {detail}`.
- [ ] **Step 4: Run** the tests from Step 1 and the existing vault and dashboard tests on the helpers. Expected: PASS, with English unchanged apart from fixes 5 and 6.
- [ ] **Step 5: Drain and commit.** Drain `vault_resolver.dart`, `vault_registry_service.dart`, `repository_provider.dart`, `open_vault_provider.dart`, `vaults_provider.dart`, `vault_banners.dart` and `vault_remove.dart`. Verify per Global Constraints. Commit `refactor: report vault access problems as typed values and name the first vault in the app language`.

### Task 6: Connect wizards: typed problems and folder checks

**Files:**
- Create:
  - `lib/src/providers/connect_problem.dart`
  - `lib/src/components/connect_texts.dart`
  - `test/connect_texts_test.dart`
- Modify:
  - Providers: `lib/src/providers/remote_connect.dart`, and the `gitea_`, `github_` and `gitlab_connect_controller.dart` files.
  - Views and components: the three `*_vault_form.dart` files and `lib/src/components/remote_vault_form_parts.dart`. In these, change only their calls of `describe()` / `connectError` / `listHint`.
  - l10n files: `lib/l10n/app_en.arb` (+ generated), `tool/l10n/unmigrated.txt`, `allowlist.txt`.
- Test: `test/*_connect_controller_test.dart`, `test/remote_connect_test.dart`, `test/*_vault_form_test.dart`, `test/integration/*connect*`.

**Interfaces:**
- Produces: `sealed class ConnectProblem`, shared by the three wizards, with these `final` variants. Their English must equal today's except for fix 2.

  | Variant | English |
  |---|---|
  | `ConnectAddressMissing()` | `Enter the server address first.` |
  | `ConnectTokenMissing()` | `Enter an access token first.` |
  | `ConnectTokenRejected(provider)` | `{The server / GitHub / GitLab} rejected this token. Check it and try again.` |
  | `ConnectCannotPush()` | `You can read this repository but not push to it.` |
  | `ConnectRepositoryArchived()` | `This repository is archived, so nothing can be pushed to it.` |
  | `ConnectTokenReadOnly(provider)` | Today's two texts, as a provider `select` |
  | `ConnectClassicTokenWithoutRepo()` | Today's GitHub text |
  | `ConnectLegacyTokenWithoutApi()` | Today's GitLab text |
  | `ConnectNoGiteaApi(address)` | `No Gitea or Forgejo API found at {address}. Check the address.` |
  | `ConnectServerRedirects(server)` | `The server redirects to {server}. Use that address instead.` |
  | `ConnectServerTooOld(version, minimumMinor)` | `This server runs version {version}; FlatPlan needs Gitea or Forgejo 1.{minimumMinor} or newer.` |
  | `ConnectRemoteFailed(SyncProblem problem)` | `syncProblemText(problem)`. Used for unreachable (fix 2), a replaced or missing repository, a missing branch, a partial listing, and a server's own message. |
  | `ConnectUnexpected(detail)` | `Unexpected error: {detail}` |

  Where a controller built a sentence that duplicates a store's (`… is no longer the repository …`, `Branch '…' was not found …`, GitHub's `Repository … was not found, or the token cannot see it…`), it now builds the Task 1 variant inside `ConnectRemoteFailed`. If a controller's sentence differs from the variant's English, keep today's English with a new `ConnectProblem` variant instead, and note it in the report.

  `connectError` keeps its name and becomes `ConnectProblem?`. GitHub's `listHint` becomes `GitHubListHint?` (`enum GitHubListHint { publicRepository, noPrivateRepositories }`), with today's two texts.
- Produces: `FolderCheck.message` becomes `final SyncProblem? problem`, with the constructor `FolderCheck.error([this.problem])`. `describe()` goes. The `detail` getter stays; its `' … '` joiner is data.
- Produces, in `lib/src/components/connect_texts.dart`:
  - `String connectProblemText(AppLocalizations l10n, ConnectProblem problem)`.
  - `String folderCheckText(AppLocalizations l10n, FolderCheck check)`, whose English equals today's `describe()`:
    - `Checking folder…`
    - The plural `{count} period file(s) found`.
    - The empty, missing and new-repository sentences.
    - For an error, the problem's text, or `Could not read the folder` when there is none.
  - `String gitHubListHintText(AppLocalizations l10n, GitHubListHint hint)`.
- `describeServer` (`Forgejo $v` / `Gitea $v`) stays in the Gitea controller; its two literals go to the allowlist as brand and version.

- [ ] **Step 1: Write the failing tests.**
  - `test/connect_texts_test.dart`: every variant (and every `FolderCheck` kind) is non-empty in every supported locale and contains its placeholders; the English table above holds exactly; the folder check reads `1 period file found` and `2 period files found`.
  - Controller tests: each `connectError` assertion becomes `connectProblemText(enL10n, state.connectError!)` with the same string, except the unreachable ones. Those expect fix 2's text:
    - Gitea / GitLab: `Could not reach git.example.org: Connection refused`, with the host and message the test's fake gives.
    - GitHub: the unreachable sentence for its fake.
  - A Gitea controller test: a `CertificateRejected` from the version probe still sets `pendingCertificate` and no `connectError`.
- [ ] **Step 2: Run them.** Expected: FAIL.
- [ ] **Step 3: Implement.** The forms call the renderers in place of `describe()` and the string fields.
- [ ] **Step 4: Run** the controller and form tests. Expected: PASS, with English unchanged apart from fix 2.
- [ ] **Step 5: Drain and commit.** Drain the three controllers and `remote_connect.dart`. Verify per Global Constraints. Commit `refactor: report connect-wizard problems and folder checks as typed values`.

### Task 7: GitLab vault form and the shared form parts

**Files:**
- Modify:
  - Views and components: `lib/src/views/gitlab_vault_form.dart`, `lib/src/components/remote_vault_form_parts.dart`, `lib/src/components/wizard_steps.dart`.
  - l10n files: `lib/l10n/app_en.arb` (+ generated), `tool/l10n/unmigrated.txt`, `allowlist.txt`.
- Test: `test/gitlab_vault_form_test.dart`, `test/*wizard*`, and the tests that pump the shared parts.

**Interfaces:**
- Consumes `context.l10n`, `connectProblemText` and `folderCheckText`.
- Produces the `remoteForm…` keys for the texts Task 8's forms share with this one. A text is shared when the same English has the same meaning, for example the token field, the branch field, the folder field, Back / Next, "Trust this certificate". The trust dialog becomes whole messages with `host`, `subject` and `fingerprint` placeholders.

- [ ] **Step 1: Run** `dart run tool/l10n/check.dart` and list this task's hits per file.
- [ ] **Step 2: Move every hit into `app_en.arb`** following Global Constraints. `Step $number of $count: $label` becomes `wizardStepOf` with `int` placeholders `number` and `count` and a `String` `label`.
- [ ] **Step 3: Run the form tests** on the helpers. Expected: PASS, with no expected string changed.
- [ ] **Step 4: Drain and commit.** Drain the three files. Verify per Global Constraints. Commit `refactor: move GitLab vault form texts into app_en.arb`.

### Task 8: Gitea / Forgejo and GitHub vault forms

**Files:**
- Modify:
  - Views: `lib/src/views/gitea_vault_form.dart` and `lib/src/views/github_vault_form.dart`.
  - l10n files: `lib/l10n/app_en.arb` (+ generated), `tool/l10n/unmigrated.txt`, `allowlist.txt`.
- Test: `test/gitea_vault_form_test.dart`, `test/github_vault_form_test.dart`.

**Interfaces:**
- Consumes the `remoteForm…` keys from Task 7. Reuse one wherever the English and meaning are the same. A text that only one form has gets `giteaForm…` / `githubForm…`. `Connected to {server}` takes the `describeServer` label as its placeholder.

- [ ] **Step 1: Run** the check and list this task's hits.
- [ ] **Step 2: Move every hit into `app_en.arb`.** Links and URLs (token pages, documentation) go to the allowlist as machine text.
- [ ] **Step 3: Run the two form tests.** Expected: PASS, with no expected string changed.
- [ ] **Step 4: Drain and commit.** Drain both files. Verify per Global Constraints. Commit `refactor: move Gitea / Forgejo and GitHub vault form texts into app_en.arb`.

### Task 9: Vault list, vault form screen, vault kinds, Settings location

**Files:**
- Modify:
  - Views: `lib/src/views/vault_list_view.dart`, `vault_form_view.dart`, `vault_kinds.dart`, `settings_view.dart`.
  - l10n files: `lib/l10n/app_en.arb` (+ generated), `tool/l10n/unmigrated.txt`, `allowlist.txt`.
- Test: `test/*vault_list*`, `test/*vault_form_view*`, `test/settings_view_test.dart`.

**Interfaces:**
- Produces three changes to `VaultKindDescriptor`. The callers pass `context.l10n` / `context.formats`.
  - `label` becomes `String Function(AppLocalizations l10n) label`. The brand labels return their allowlisted literal. "Local folder" is `vaultKindLocal`, and `Unsupported ({kind})` is `vaultKindUnsupported`.
  - `locationLine` becomes `String Function(Vault vault, AppLocalizations l10n)`. The unsupported line reuses `vaultAccessKindUnsupported` from Task 5.
  - `notice` becomes `VaultNotice? Function(Vault vault, DateTime now, AppLocalizations l10n, AppFormats formats)`.
- `tokenExpiryNotice` keeps its thresholds. Its texts are:
  - `Token expired on {date}`.
  - `Token expires today`.
  - `Token expires tomorrow`.
  - The plural `Token expires in {days} days`, which needs a `one` branch for translations, although English never shows 1 here.
  - `Token expires on {date}`.

  `date` is `formats.fullDate().format(day)` (fix 3). `formatTokenDate` stays for the stored `token_expires_at` and the token-form stamp.
- Settings shows `settingsRemoteVaultLocation(kind: vaultKindFor(vault).label(l10n))` (fix 4). The key's description now says the placeholder holds the kind's label.
- The vault list's last-vault text and the form's tooltip use `vaultsLastNotRemovable`.

- [ ] **Step 1: Write the failing tests.**
  - In the vault list test, with `now` = 2026-08-20 and expiry 2026-09-01: `Token expires in 12 days`. With expiry 2026-08-01: `Token expired on Aug 1, 2026` (fix 3). Also check today, tomorrow and +30 days (`Token expires on Sep 19, 2026`).
  - In the settings test, a GitLab vault shows `GitLab vault` (fix 4).
- [ ] **Step 2: Run them.** Expected: FAIL.
- [ ] **Step 3: Move every hit of the four files into `app_en.arb`;** the `VaultNotice` debug `toString` goes to the allowlist.
- [ ] **Step 4: Run** the tests. Expected: PASS, with no other expected string changed.
- [ ] **Step 5: Drain and confirm what is left.** Drain the files. Confirm that `unmigrated.txt` now lists only `lib/src/storage/period_repository.dart`. Verify per Global Constraints. Commit `refactor: move vault list, vault form and vault kind texts into app_en.arb`.

### Task 10: Docs and changelog

**Files:**
- Modify: `AGENTS.md`, `doc/02_architecture.md`, `CHANGELOG.md`, and `lib/l10n/GLOSSARY.md` (only if a new domain term appeared).

- [ ] **Step 1: AGENTS.md.**
  - Under Key Architecture:
    - Add `sync_problem.dart` (`SyncProblem`: what a provider reports, stored in `sync.json` as `last_problem`) to `lib/src/sync/`.
    - Add `vault_access_problem.dart` to `lib/src/storage/`.
    - Add `connect_problem.dart` to `lib/src/providers/`.
    - Add `sync_texts.dart`, `vault_texts.dart` and `connect_texts.dart` (the renderers, `errorText`) to `lib/src/components/`.
  - Under Current Progress: the vault and sync texts are extracted and only the period files (PR 2c) remain.
- [ ] **Step 2: `doc/02_architecture.md`.** Update the same layers where it lists them, and note that the lower layers report typed problems and the views name them.
- [ ] **Step 3: CHANGELOG.md** under `## [Unreleased]`, in the file's user voice.
  - `### Changed`:
    - Token expiry dates in the vault list read like the app's other dates (fix 3).
    - Settings names a remote vault's kind as "GitLab vault" (fix 4).
  - `### Fixed`:
    - A wizard that cannot reach the server names it once and says why (fix 2).
    - A sync that keeps conflicting no longer starts with "Bad state:" (fix 1).
    - A folder whose access was refused says so plainly (fix 5).
- [ ] **Step 4: Verify and commit.** Verify per Global Constraints. Commit `docs: note the typed vault and sync problems`.
