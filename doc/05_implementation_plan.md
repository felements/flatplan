# Stage 5: Implementation Plan (AI Prompts)

This document breaks down the development phases. When feeding this to an AI assistant, provide the previous specification files (`01_storage_models.md` through `04_core_logic_stats.md`) as context, then instruct the AI to execute these phases one by one.

## Phase 1: Setup & Storage Models
1. **Init**: Create a new Flutter desktop project. Add dependencies: `hooks_riverpod`, `go_router`, `freezed`, `yaml`, `path_provider`.
2. **Models Directory (`lib/src/models/`)**: Implement the data classes (`Period`, `Category`, `PlannedExpense`, `FactExpense`) using `freezed` or standard Dart data classes with JSON/YAML serialization.
3. **Storage Directory (`lib/src/storage/`)**: Create a `PeriodRepository` that can read/write these models to `.yaml` files through a `VaultWorkspace` over the selected vault. Sort dictionary keys alphabetically before saving.

## Phase 2: Core Logic & State Management
1. **Logic Directory (`lib/src/logic/`)**: Implement the rollover logic functions (create next period from current period/template, filtering `isOneTime` items, resetting `isCompleted`).
2. **Providers Directory (`lib/src/providers/`)**:
   - Create `currentPeriodNotifier` to hold the active period and handle mutations (add/remove expenses).
   - Add a debouncer to auto-save to the `PeriodRepository` locally on state mutation.
   - Create `periodStatsProvider` to compute totals, remaining budgets, and heat indicators as defined in `04_core_logic_stats.md`.

## Phase 3: Routing & Basic Navigation
1. **Router (`lib/src/routing/`)**: Set up `go_router` with routes for `/` (DashboardView), `/category/:id` (CategoryDetailView), and `/settings` (SettingsView).
2. **Shell**: Create a basic desktop layout frame (e.g., standard explicit sidebar or top app bar) hosting a `RouterOutlet`.

## Phase 4: UI Development (Dashboard & Categories)
1. **Views Directory (`lib/src/views/`)**: Build `DashboardView`. Hook it up to the stats provider to render the Summary Cards. Render the two lists of Categories (Mandatory and Optional) with heat indicator progress bars. 
2. **Build `CategoryDetailView`**: 
   - Render the Planned expenses list with checkboxes.
   - Render the Fact expenses list.
   - Create an input row/FAB to quickly add a new `FactExpense`. 
   - Ensure checking a planned expense correctly mutations the state (e.g., creates a linked fact expense).

## Phase 5: Polish & Template Management
1. **Settings / Initialization View**: Build the screen to define the `template.yaml` and generate new months.
2. **Polish**: Add empty states, error handling for corrupted YAML files, and configure window sizing for Desktop targets (`window_manager` or `desktop_window` package). Ensure the UI is clean to match a modern desktop experience.

## Phase 6: Vaults & Storage Abstraction (completed)
Named vaults with a sidebar switcher and a manage screen, the `VaultWorkspace` abstraction under the repository, the vault registry with migration from the single-folder setting, and the provider-independent sync engine (`lib/src/sync/`). Designed and executed from `docs/superpowers/specs/2026-09-16-vaults-and-storage-abstraction-design.md` and its plan.

## Phase 7: Remote providers and mobile

### 7.1 GitLab vault provider (completed)
The first remote provider: a folder in a GitLab repository, on gitlab.com or self-hosted, through the REST API with a personal access token (fine-grained or legacy). Brought the keychain-backed secrets and the pull/write lock with it. Designed and executed from `docs/superpowers/specs/2026-09-16-gitlab-vault-provider-design.md` and its plan.

### 7.2 Gitea / Forgejo vault provider (completed)
The second remote provider: a folder in a Gitea or Forgejo repository, on a public server or an intranet one, through the REST API with an access token that needs only `write:repository`. One provider (kind `gitea`) serves both servers; GitLab and Gitea share the git-host plumbing in `lib/src/sync/git_host/` (the pinned client has since moved to `lib/src/sync/http/`). Brought `tool/integration/run.sh`, a Docker harness that runs the providers against real Gitea, Forgejo and (on request) GitLab servers; the oldest verified servers are Gitea and Forgejo 1.20.6. Designed and executed from `docs/superpowers/specs/2026-12-09-gitea-forgejo-vault-provider-design.md` and its plan.

### 7.3 GitHub vault provider (completed)
The third remote provider: a folder in a repository on github.com, through the REST API with a fine-grained personal access token that needs only Contents: Read and write. GitHub's contents API commits one file at a time, so a push builds a tree, a commit and moves the branch with `force: false`: still one commit per push, and a branch that moved in between ends in a retry, never a lost change. The connect form opens GitHub's token page with the name, expiry and permission filled in, and the vault list warns before the token expires (the notice, `tokenExpiryNotice` in `lib/src/views/vault_kinds.dart`, is now shared with GitLab; `lib/src/sync/git_host/token_expiry.dart` holds the helpers that parse and format the stored date). github.com has a public certificate, so there is no pin. Brought an opt-in `github` target for `tool/integration/run.sh` that runs the provider against real github.com with the developer's own tokens. Designed and executed from `docs/superpowers/specs/2026-12-11-github-vault-provider-design.md` and its plan.

### 7.4 S3-compatible vault provider (completed)
A remote provider for a folder (key prefix) of a bucket on AWS S3, Cloudflare R2, Backblaze B2 or a self-hosted S3-compatible server, in pure Dart with its own Signature Version 4 signer and no SDK. The user types the bucket; a key limited to that bucket is enough, and FlatPlan never lists all buckets. ETags are the versions. A batch is not atomic, so the store re-lists before writing and sends conditional writes where the server honours them, which the connect form's write probe measures (and which catches a read-only key before anything is created); on a server that ignores conditions the vault list says that simultaneous edits on two devices are not caught. A `.flatplan-vault` marker with a random id makes a deleted or replaced folder an error, never an empty vault. Brought the opt-in `seaweedfs` and `garage` targets (`s3` for both) for `tool/integration/run.sh`. AWS, R2 and B2 are untested: they need real accounts. Designed and executed from `docs/superpowers/specs/2026-12-24-s3-vault-provider-design.md` and its plan.

### 7.5 WebDAV vault provider (completed)
The fifth remote provider, and the second that writes file by file, after S3: a folder on Nextcloud or another WebDAV server, signed in with a user name and an app password over Basic authentication, in pure Dart over `http` (no platform channel). The ETag is a file's version; every write carries `If-Match` or `If-None-Match: *`, a batch whose listing is stale sends nothing, and a weak tag is listed again after a short wait. Every listing must hold the vault's hidden marker file, so an empty or unmounted folder is an error rather than an empty vault; the connect wizard probes the server's preconditions before it makes or adopts the marker, and offers to create a missing folder. Only visible `.yaml` and `.md` files are synced. Brought `restartSyncFromScratch` (`lib/src/sync/sync_reset.dart`, used when a vault takes a folder whose marker is gone), `SyncScheduler.whenIdle` and `RetiringSchedulers` (removing a vault, resetting its journal and opening it again wait for every sync the vault still runs, also after a switch, so a mirror is never deleted under a push), and opt-in `nextcloud` and `apache` targets (`webdav` for both) for `tool/integration/run.sh`. Synology DSM and other servers are untested. Designed and executed from `docs/superpowers/specs/2026-12-24-webdav-vault-provider-design.md` and its plan.

### 7.6 Bounded answers and shared remote code (completed)
Every provider reads a server's answer up to a limit, through one function (`boundedExchange` in `lib/src/sync/http/`); the limits and their reasons are in the design. S3 and WebDAV share what was the same in both: that exchange, the check for stale versions (all five stores), and how their connect forms run an action (`ConnectActions`). What differs on purpose stays apart: the markers, the probes, how a version becomes trusted, the order of a batch. Designed and executed from `docs/superpowers/specs/2026-12-25-shared-remote-code-design.md` and its plan.

### Candidates (not started)
1. **Android target and responsive shell**: the 220 px sidebar becomes a drawer or bottom navigation on narrow widths.
2. **Per-file conflict chooser** ("keep mine / take theirs") on top of the newest-wins policy.
3. **Android user-picked folders** through the Storage Access Framework.
4. **OAuth sign-in for gitlab.com**, where one registered application serves everyone.
