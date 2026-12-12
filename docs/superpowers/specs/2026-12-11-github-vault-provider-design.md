# GitHub vault provider

Date: 2026-12-11
Status: implemented (Phase 7.3)

## Summary

The third remote vault provider. A vault can live in a folder of a
repository on github.com, reached through the REST API with a personal
access token.

It follows the Gitea / Forgejo provider
(`2026-12-09-gitea-forgejo-vault-provider-design.md`): a separate provider
over the shared plumbing in `lib/src/sync/git_host/`, with git blob SHAs as
versions and the repository identified by `owner/repo` plus its numeric id.
Three things differ, all forced by GitHub:

- **Writes go through git objects.** GitHub's contents API makes one commit
  per file. A push therefore builds a tree on top of the branch head,
  commits it, and moves the branch only if the head has not moved since it
  was read. One push is still one commit.
- **The branch head is the lock.** The blob SHAs are still compared before
  sending, as on Gitea. On top of that, GitHub refuses to move the branch
  when someone else pushed in between, so the race between reading and
  writing ends in `RemoteConflict`, never in a lost change.
- **An empty repository needs a different first commit.** The git objects
  API refuses an empty repository. The first file of the first push goes
  through the contents API, which creates the branch; the rest of that
  batch follows as git objects.

github.com is the only host. There is no server field and no certificate
pin: github.com has a public certificate and the system trust store is
used.

## Why

The audience is the same as for the other providers: regular people
keeping a home budget, not companies. Many of them already have a GitHub
account, and a private repository there costs nothing. GitHub Enterprise is
out of scope: it is a company product.

## Goals

- A "GitHub" vault kind with the same guarantees as GitLab and Gitea:
  - one commit per push (the first push into an empty repository is the
    one exception, section 3)
  - stale writes rejected, never silently overwritten
  - an ambiguous "not found" never empties the mirror
- Token setup a home user can manage: a button opens GitHub's token form
  with the name, expiry and permission already filled in.
- The token's expiry shown in the vault list, as for GitLab.
- Unit tests with fakes, as for Gitea.
- An opt-in integration target that runs the provider against real
  github.com, locally, through the existing `tool/integration/run.sh`.

## Non-goals

- GitHub Enterprise Server, or any host other than github.com.
- OAuth, the device flow, or a GitHub App. A token works the same on
  desktop and phone and needs no application registered by the project.
- Certificate pinning. github.com's certificate is publicly trusted.
- Running the GitHub integration target in CI.
- Any change to how GitLab and Gitea vaults behave.
- A shared "git host" layer that rewrites the existing providers. Only
  code that is already provider-neutral is reused or moved.

## Anti-goals

These would make the work a failure even if it technically ran:

- Following a redirect. A renamed repository answers 301 or 307; following
  it would read a renamed repository silently.
- Moving the branch with `force: true`. That is the one call that could
  drop another device's commit.
- Reading a 404 or 409 as "empty" before ruling out a missing repository
  or branch. The engine deletes mirror files it no longer sees.
- Accepting a truncated tree listing. Files missing from a listing would be
  deleted from the mirror.
- Making a commit when nothing changed.
- Asking for more than the Contents permission (Metadata read-only is added
  by GitHub on its own). A token that leaks must not reach issues, settings
  or other repositories.

## Decisions

| Question | Decision | Who / why |
|---|---|---|
| Which hosts? | **github.com only.** | The user: home users, not companies. |
| How does a push write several files? | **Git objects:** a tree with `base_tree` set to the head commit, a commit with that head as its parent, then the branch moved with `force: false`. | The user picked this over GraphQL `createCommitOnBranch`: one REST style for reads and writes, the same error mapping and mock tests as Gitea. |
| Code structure? | **A separate provider over shared plumbing,** as Gitea. | My call: the two working providers stay as tested. |
| Authentication? | **Personal access token.** The form recommends a fine-grained token for one repository with Contents: Read and write. A classic token with the `repo` scope also works and is not advertised. | My call. A fine-grained token is the narrowest thing GitHub offers; refusing classic tokens would gain nothing. |
| How does the user get a token? | **A "Create a token on GitHub" button** that opens `github.com/settings/personal-access-tokens/new` with name, description, expiry and `contents=write` filled in. The user picks the repository (a link cannot) and presses Generate. | My call. GitHub documents these form parameters; there is no API that issues personal tokens. |
| Token expiry? | **Pre-filled as 366 days**, the longest fixed term. The user may pick "No expiration" in the form. The vault list warns 14 days ahead, as for GitLab. | My call; please check. A year between renewals, with a warning, keeps a leaked token from living forever. |
| How does the store list a folder? | **`GET git/trees/<head>:<folder>`**, the folder at the exact commit the push will build on. | Verified: no 1000-entry cap (the contents API has one), a `truncated` flag, 404 for a missing folder. |
| How is the repository identified? | **`owner/repo` for requests, plus the numeric `repo_id` checked on every pull.** Redirects are never followed. | Same rule as Gitea. Verified: a renamed repository's old path answers 301 (GET) or 307 (POST, PATCH). |
| What can be edited after creation? | **Name and token.** Repository, branch and folder are fixed. | Same rule as GitLab and Gitea: the mirror and journal belong to one remote location. |
| Which repositories does the picker list? | **The private repositories the token was given (`GET /user/repos?visibility=private`), filtered as the user types; a pasted `owner/repo` resolves directly, which is also the way to a public one.** | My call after the probes. Without the filter, a token limited to one repository also lists every public repository of the account, all marked `push: true`. A budget belongs in a private repository. |
| How does the form know the token may write? | **It creates an unreferenced, empty blob** (`POST git/blobs`): 201 means yes, 403 means read-only. | Verified. `permissions.push` reports the account, so a read-only token looks writable there. The blob makes no commit and moves no branch. |
| How are the integration tests run? | **`tool/integration/run.sh github`, opt-in**, against the repository `felements/flatplan-sync-probe` with tokens from `~/.config/flatplan/integration-github.env`. | The user approved the repository. The file sits outside the repository so a token can never be committed. |

## Approaches considered

1. **Git objects over REST (chosen).** A push is `POST git/trees`,
   `POST git/commits`, `PATCH git/refs/heads/<branch>`, after the
   listing. Same API style as everything else the provider calls.
2. **GraphQL `createCommitOnBranch`.** One write request with an
   `expectedHeadOid`, and commits show GitHub's "Verified" badge. Rejected:
   a second API style next to REST for every read, errors that arrive as
   HTTP 200 with an `errors` list, and the badge means nothing for a home
   budget. It also refuses an empty repository, so it saves no special case.

Also dropped:

- The contents API alone: one commit per file, so a push could stop
  halfway, and an unchanged batch would still be several requests.
- Speaking the git protocol: there is no solid git library for Dart.
- A shared git-host layer for all three providers: see the Gitea spec's
  approach 2. Nothing here changes that trade-off.

## 1. Shared code

Reused as is: `gitBlobSha` (`sync/git_host/git_blob.dart`), `ConnectStep`,
`FolderCheck` and `FolderCheck.fromFileNames`
(`providers/remote_connect.dart`), and the form parts in
`components/remote_vault_form_parts.dart`. The pinned client is not used.

One move, so GitHub and GitLab show the same expiry warning: the body of
`_gitLabNotice` in `views/vault_kinds.dart`, together with
`GitLabSettings.parseExpiry` and `formatDate`, becomes a provider-neutral
`tokenExpiryNotice(Object? storedValue, DateTime now)` (proposed home:
`sync/git_host/token_expiry.dart`). `GitLabSettings` keeps its two static
methods as thin forwards or its callers change imports; GitLab's notices
must read exactly as today, and the existing tests prove it.

## 2. Vault location and secrets

A GitHub vault is `VaultLocation.remote(kind: 'github', settings: {...},
secretNames: ['token'])`. Settings keys, all non-secret:

| key | example | notes |
|---|---|---|
| `owner` | `alice` | user or organisation |
| `repo` | `budget` | |
| `repo_id` | `1493140421` | numeric id, recorded at creation and checked on every pull |
| `branch` | `main` | |
| `folder` | `budget` | no leading or trailing slash; empty means the repository root |
| `token_expires_at` | `2027-12-12` | date the token expires, from the response header at connect time; absent when the token has no expiry |

There is no `base_url`: the API root `https://api.github.com` is a constant
in `GitHubApi`, overridable only in tests.

`GitHubSettings` (`sync/github/github_settings.dart`) is the typed view:
`fromSettings`, `toSettings`, `copyWith(tokenExpiresAt)`, `fullName`,
`pathOf(name)`, `locationLine` and `normalizeFolder` (Gitea's rule,
copied).

The location line is `GitHub · owner/repo/folder`, with the folder part
omitted when empty.

Secrets reuse `SecureVaultSecrets` unchanged: token first, registry entry
second.

## 3. `GitHubApi`

A thin typed client in `sync/github/github_api.dart`. Every request goes to
`https://api.github.com` and sends:

- `Authorization: Bearer <token>`
- `Accept: application/vnd.github+json`
- `X-GitHub-Api-Version: 2022-11-28`
- `User-Agent: FlatPlan` (GitHub refuses requests without one)

with one 30-second deadline for the whole exchange and
`followRedirects = false`.

| method | request | notes |
|---|---|---|
| `listRepos()` | `GET /user/repos?visibility=private&per_page=100&sort=pushed` | Follows `Link: rel="next"` up to 10 pages. Keeps `archived == false`. Without `visibility=private`, a fine-grained token limited to one repository also gets every public repository of the account (verified: 25 entries, all with `push: true`); with it, exactly the private repositories the token was given. A classic `repo` token gets every private repository the account can reach. `permissions.push` reflects the account, not the token, so it is kept for display only (section 5). |
| `repo(owner, repo)` | `GET /repos/{owner}/{repo}` | uses `id`, `name`, `full_name`, `default_branch`, `archived`, `permissions.push` |
| `repoById(id)` | `GET /repositories/{id}` | only to name the new path in the "renamed" error |
| `branches(owner, repo)` | `GET /repos/{owner}/{repo}/branches?per_page=100` | follows `Link` like `listRepos`; an empty repository answers `[]` |
| `head(owner, repo, branch)` | `GET /repos/{owner}/{repo}/git/ref/heads/{branch}` | returns `object.sha`. **409** (`Git Repository is empty.`) returns null. 404 means the branch is missing. |
| `folderTree(owner, repo, commit, folder)` | `GET /repos/{owner}/{repo}/git/trees/{commit}:{folder}`, or `.../git/trees/{commit}` for the root | entries `{path, mode, type, sha}` plus `truncated`. 404: the folder is missing. 422: the path is a file. |
| `readFile(owner, repo, ref, path)` | `GET /repos/{owner}/{repo}/contents/{path}?ref=` | `content` is base64 with line breaks (strip whitespace); `sha` is the blob SHA. When `encoding` is `none` (a file over 1 MB), read `GET .../git/blobs/{sha}` instead. |
| `createTree(owner, repo, baseCommit, entries)` | `POST /repos/{owner}/{repo}/git/trees` `{base_tree, tree}` | `base_tree` takes the head **commit** SHA (verified), which saves reading the commit. A put is `{path, mode: "100644", type: "blob", content}`; a delete is the same with `sha: null` and no content. Returns the tree SHA. |
| `createCommit(owner, repo, message, tree, parent)` | `POST /repos/{owner}/{repo}/git/commits` | returns the commit SHA |
| `moveBranch(owner, repo, branch, commit)` | `PATCH /repos/{owner}/{repo}/git/refs/heads/{branch}` `{sha, force: false}` | `force` is always sent and always false |
| `createFile(owner, repo, branch, path, message, content)` | `PUT /repos/{owner}/{repo}/contents/{path}` `{message, content, branch}` | used only for the first file in an empty repository; returns the commit SHA |
| `probeWriteAccess(owner, repo)` | `POST /repos/{owner}/{repo}/git/blobs` `{content: "", encoding: "utf-8"}` | Makes no commit and moves no branch: the blob is unreferenced and invisible. 201 is `granted`; 403 (`Resource not accessible by personal access token`) is `denied`; anything else, including 409 on an empty repository, is `unknown`. |

Path segments are percent-encoded one at a time with literal slashes, as
in `GiteaApi`. In `{commit}:{folder}` the folder is encoded the same way.

The response headers of every successful call are checked for
`GitHub-Authentication-Token-Expiration`; the latest value is exposed as
`tokenExpiresAt` for the connect flow. The value is a UTC timestamp,
`2027-01-09 23:00:00 UTC` (verified). It is parsed as UTC and stored as the
**local** calendar date, so a token the user set to expire on 10 January in
Prague is stored as `2027-01-10`, the date the GitHub form showed. A token
without expiry sends no header, and `token_expires_at` stays absent.

Response mapping:

| response | exception |
|---|---|
| socket error, handshake failure, timeout, 502, 503, 504 | `RemoteUnreachable` |
| 429, or 403 with `X-RateLimit-Remaining: 0`, or 403 whose message mentions a rate limit | `RemoteUnreachable("GitHub asked FlatPlan to slow down; will retry later.")` |
| any 3xx | `RepositoryMoved(location)`, a `GitHubApiException` subtype |
| 401 | `RemoteAuthRejected("GitHub rejected the token. Replace it in the vault settings.")` |
| other non-2xx | `GitHubApiException(status, message)` |
| 2xx with a body that does not parse | `GitHubApiException("Unexpected answer from GitHub")`, never a raw `FormatException` or `TypeError` |

`message` is the JSON `message` field, falling back to `HTTP <status>`.

## 4. `GitHubRemoteStore`

`sync/github/github_remote_store.dart`, implementing `RemoteStore`. Names
are file names directly inside the vault folder.

### Snapshot

`listTree()` returns the files of a snapshot; `writeBatch` uses the whole
snapshot, which also carries the head commit:

1. **Identity check.** `api.repo(owner, repo)`, exactly as the Gitea store:
   - `RepositoryMoved` gives "owner/repo was renamed to <new>. Create a new
     vault for it." (via `repoById`), or "owner/repo has moved" when that
     lookup fails.
   - 404 gives "Repository owner/repo was not found, or the token cannot
     see it. It may have been renamed or deleted." GitHub answers 404 both
     for a missing repository and for one outside the token's access.
   - A different `id` gives "owner/repo is no longer the repository this
     vault was created with. Create a new vault."
   - These are `RemoteNeedsAttention`, as on Gitea.
2. **Head.** `api.head(owner, repo, branch)`:
   - null (empty repository): the snapshot is empty with no head. Safe,
     because step 1 proved it is the right repository.
   - 404: "Branch '<branch>' was not found in owner/repo." The repository
     is not empty, so the branch is really missing.
3. **Folder.** `api.folderTree(owner, repo, head, folder)`:
   - 404: the folder does not exist yet, an empty snapshot. Unambiguous,
     because the commit was just read. This also covers the root of a
     commit whose tree is empty, which GitHub answers with 404 rather than
     an empty list (verified). Nested folders such as `finance/budget`
     list the same way (verified).
   - 422: "'<folder>' is a file, not a folder."
   - `truncated: true`: an error, never a partial listing.
   - Keep entries with `type == "blob"` and mode `100644` or `100755`
     (symlinks are `120000`, folders `tree`, submodules `commit`). Return
     `name -> sha`.

A pull costs three requests plus one per changed file.

### `read(name)`

`api.readFile(owner, repo, branch, pathOf(name))`; the version is the
returned `sha`. A 404 throws: the engine reads only names it has just
listed.

### `writeBatch(changes)`

1. The snapshot, identity check included.
2. If the repository is `archived`, throw a `RemoteNeedsAttention` error:
   "owner/repo is archived on GitHub, so nothing can be pushed to it." An
   archived repository answers writes with 404 (verified), which would
   otherwise read as a lost repository.
3. Stale check, identical to Gitea's five cases. On any stale name, throw
   `RemoteConflict(names)` and send nothing.
4. Drop every put whose `gitBlobSha(content)` equals its
   `expectedVersion`; its version is returned unchanged.
5. **If nothing remains, return without a request.**
6. **Empty repository** (no head): take the first remaining put by name
   and send it with `api.createFile` on the vault's branch, which creates
   the branch. If nothing else remains, return the versions. Otherwise
   **stop and throw `RemoteConflict` with the remaining names**, sending
   nothing more. The engine's retry pulls, finds the landed file equal to
   its dirty copy and clears it, and sends the rest through the normal,
   stale-checked path. Building the rest on top of `createFile`'s commit
   instead would be unsafe: if another device initialised the repository
   in between with a file of a different name, `createFile` still
   succeeds, on top of that device's commit, and the rest of the batch
   was only stale-checked against an empty snapshot. A 422 from
   `createFile` (the file exists after all) becomes `RemoteConflict` with
   every name of the batch. The retry costs one of the engine's three
   conflict rounds, once per vault.
7. `api.createTree(base: head, entries)` with one entry per remaining
   change; content is the file's text. If the batch deletes the last files
   of the repository, GitHub refuses the empty tree (404); the store then
   commits git's empty tree directly (one extra request to list the full
   tree first).
8. `api.createCommit(message, tree, parent: head)` with message
   `FlatPlan sync: <n> file(s)`.
9. `api.moveBranch(branch, commit)`.
10. Return `name -> gitBlobSha(content)` for every put. The server's blob
    SHA equals the locally computed one (verified, multi-byte UTF-8
    included).

Server refusals at step 9:

| answer | becomes |
|---|---|
| 422 `Update is not a fast forward` | `RemoteConflict` with every name of the batch. The head moved after the snapshot; the engine pulls and rebuilds. The tree and commit already made stay unreferenced and invisible. |
| 422 `Reference does not exist` | "Branch '<branch>' was not found in owner/repo." |
| 403, or 422 mentioning a protected branch | "GitHub refused the push to '<branch>': <message>. Check that the token has Contents: Read and write and the branch is not protected." |

Why step 6 is safe: whether the push stops after `createFile` on purpose
or because the network dropped, the next pull sees that file on the remote
with content equal to the dirty local file, and the engine already treats
this as "an interrupted earlier push already landed this file"
(`SyncEngine._pull`). Nothing is duplicated, lost or written unchecked.

Known limit, accepted: if someone force-pushes the branch back to an older
commit, a device that listed the newer head can still fast-forward from the
older one, so its commit brings back what the force-push removed. That is a
manual act outside FlatPlan.

Registration: `gitHubStoreFactory` in `sync/github/github_provider.dart`,
registered under `github` in `remoteStoreRegistryProvider`. Opening a
vault makes no request.

## 5. Connect flow

### Controller

`GitHubConnectController` (`providers/github_connect_controller.dart`), a
`ChangeNotifier` like `GiteaConnectController`, built by the form with an
API factory from `gitHubApiFactoryProvider` (tests override it with a
`MockClient`). Steps are the shared `ConnectStep` without `server`: token,
project, target.

`connect(token)`:

1. `listRepos()`.
   - 401: "GitHub rejected this token. Check it and try again."
   - `RemoteUnreachable`: "Could not reach GitHub."
   - A classic token whose `X-OAuth-Scopes` lacks `repo`: "This classic
     token cannot reach private repositories. Create a fine-grained token
     with the button below."
   - Record `tokenExpiresAt`.
2. The step becomes `project`, showing the list.

The list shows the private repositories the token was given, each with
its name and `owner/repo`, most recently pushed first. Typing filters it
locally. When the text has the form `owner/repo` and nothing matches,
`repo(owner, repo)` is tried and shown if found; that is how a public
repository is chosen. A hint under the field: "Public repository? Paste
owner/repo." When the list is empty (a fine-grained token given only
public repositories, or none), the hint says so: "This token has no
private repositories. Pick one under Repository access when creating the
token, or paste owner/repo."

`selectRepo(r)`:

1. `repo(owner, repo)` for fresh flags. Archived: "This repository is
   archived, so nothing can be pushed to it." `permissions.push` false:
   "You can read this repository but not push to it."
2. `probeWriteAccess(owner, repo)`. `permissions.push` describes the
   account, not a fine-grained token: a Contents: Read-only token still
   sees `push: true` (verified), so step 1 cannot catch it.
   - `denied`: "This token can read but not write. Create a token with
     Contents: Read and write."
   - `granted` or `unknown`: continue. `unknown` covers an empty
     repository, where GitHub refuses every git-object request with 409;
     a missing write permission there shows at the first push.
3. `branches`, preselecting `default_branch`. On an empty repository the
   list is empty and the default branch is offered as "will be created on
   first sync".
4. Suggest the vault name from the repository name. Move to `target`.

`checkFolder()` gives the same outcomes as Gitea: period files counted
with first and last, empty, missing, new repository (no head), or the
error message.

### Form

`GitHubVaultForm` (`views/github_vault_form.dart`), registered as
`gitHubVaultKind`, label "GitHub", an icon unlike the other kinds'. One
scrolling column built from the shared form parts:

```
Token    [ ••••••••••••••••  ]  [Connect]
         [Create a token on GitHub ↗]
         ▸ What the token needs
Repo     [ filter, or paste owner/repo ]
Branch   [ main ▾ ]   Folder [ budget ]   3 period files found
Name     [ budget ]                         [Create vault]
```

1. **Token.** A password field and "Connect".
   - "Create a token on GitHub" opens, through `url_launcher`,
     `https://github.com/settings/personal-access-tokens/new` with
     `name`, `description=FlatPlan budget sync`, `expires_in=366` and
     `contents=write`. GitHub's form asks for "A unique name for this
     token", so a fixed name would fail on the second device or vault; the
     builder makes it unique, for instance `FlatPlan <date> <time>` (40
     characters at most).
   - "What the token needs" says: under "Repository access" choose "Only
     select repositories" and pick the budget repository; "Contents: Read
     and write" is already set; you may change the expiry, up to "No
     expiration"; press "Generate token" and paste it here. GitHub shows
     it only once.
2. **Repository**, **Branch and folder**, **Name and Create vault**: as
   Gitea.

The edit form shows the location read-only, with the hint "To use a
different repository or folder, create a new vault". "Replace token" runs
`connect` and the write probe against the stored repository, and updates
`token_expires_at`. There is no "Trust again".

The vault list shows `tokenExpiryNotice` for GitHub vaults (section 1).

## 6. Error handling

Nothing falls back silently. Sync errors appear in the switcher status
line and the vault list, never in period editing.

| situation | behaviour |
|---|---|
| no network, timeout, 5xx gateway errors, rate limit | Offline; dirty files wait |
| 401 | "GitHub rejected the token. Replace it in the vault settings." |
| token expired | the same 401 message; the vault list already showed the expiry warning |
| renamed, recreated or vanished repository | the section 4 errors; the mirror is untouched |
| archived repository | readable; a push gives the archived error |
| head moved during a push | `RemoteConflict`, handled by the engine's existing retry |
| keychain unavailable | the form's save fails with the platform error; no vault created |

## 7. Unit tests

All with fakes, no network.

- **`tokenExpiryNotice`:** the moved GitLab cases pass unchanged.
- **`GitHubSettings`:** round trip, folder normalisation, location line
  with and without folder, `token_expires_at` absent and present.
- **`GitHubApi` against `MockClient`:**
  - the four headers on every request
  - per-segment encoding, including `{commit}:{folder}` and a name with
    spaces
  - `Link` pagination for repositories and branches, and the page cap
  - `listRepos` sends `visibility=private` and drops archived ones
  - `probeWriteAccess`: 201 granted, 403 denied, 409 and others unknown
  - the expiry header parsed as UTC and turned into the local date, and
    no expiry when the header is absent
  - `head`: 200, 409 empty, 404
  - `folderTree`: entries, root, 404, 422, `truncated`
  - base64 with line breaks and multi-byte UTF-8; the `encoding: none`
    fallback to the blob API
  - `createTree` entry shapes for a put and a delete (`sha: null`)
  - `moveBranch` always sends `force: false`
  - every status mapping, including the three rate-limit forms
  - a 3xx is not followed and becomes `RepositoryMoved`
  - timeout and malformed 2xx bodies
- **`GitHubRemoteStore`:**
  - `listTree` keeps only regular files
  - empty repository, missing branch, missing folder, folder is a file,
    truncated tree
  - the identity check's three errors, none of which returns `{}`
  - the five stale cases, with nothing sent
  - identical puts dropped, and no request when nothing remains
  - the git objects sequence with the right parent and base
  - the empty-repository path: a single-file batch is one `createFile`
    and returns its version; a larger batch is one `createFile`, then
    `RemoteConflict` with the remaining names and no tree, commit or
    branch move
  - 422 not a fast forward, 422 reference missing, 403 and protected
    branch mapped as in section 4
  - archived repository refused before any write
  - returned versions equal `gitBlobSha`
  - the engine's push and pull scenarios over a scripted `FakeGitHub`, as
    `gitea_engine_test.dart` does, including a three-file first push into
    an empty repository (it completes within the engine's conflict
    rounds, in two commits), an interrupted first push, and another
    device initialising the repository between the snapshot and
    `createFile` (its files survive)
- **`GitHubConnectController`:** happy path, 401, unreachable, classic
  token without `repo`, an empty private list with its hint, typed
  `owner/repo` (including a public repository), archived and no-push
  repositories, write probe denied, granted and unknown (the empty
  repository still proceeds), empty repository with a default branch to
  create, expiry recorded, each folder-check outcome.
- **Widgets:** the kind chooser lists "GitHub"; the token button opens the
  pre-filled URL (through an injectable launcher); the steps reveal in
  order; the edit form's read-only location and "Replace token"; the
  location line; the expiry notice.
- **Registry:** `github` is supported, and opening a vault makes no
  request.

## 8. Integration target (real github.com, local, opt-in)

`tool/integration/run.sh github` adds a GitHub entry to the connection
file the tests already read. It starts no container. It is never part of
the default run or of `all`, because it needs the developer's tokens and
network access.

The script reads `~/.config/flatplan/integration-github.env` (another path
through `FLATPLAN_GITHUB_ENV`):

```
FLATPLAN_GITHUB_REPO=felements/flatplan-sync-probe
FLATPLAN_GITHUB_TOKEN=github_pat_...            # Contents: Read and write
FLATPLAN_GITHUB_READONLY_TOKEN=github_pat_...   # Contents: Read-only
FLATPLAN_GITHUB_ADMIN_TOKEN=ghp_...             # optional, see below
```

When the file or a required key is missing, it fails and says which.
Tokens are never printed or written into the repository.

What runs against the repository:

- **Store contract**, each test on its own new branch `it-<random>`,
  deleted at teardown. The branch does not start from `main`: the harness
  makes a parentless commit on git's empty tree
  (`4b825dc642cb6eb9a060e54bf8d69288fbee4904`) and points the branch at
  it (verified; allowed with Contents: write). Every test therefore starts
  with no files at all, whatever `main` holds, and `main` is never
  written. Such a branch is empty but the repository is not, so `head()`
  is not null there; the contract's head assertions are parameterised for
  that.
- **Fresh repositories**, only when `FLATPLAN_GITHUB_ADMIN_TOKEN` is set (a
  dedicated, short-lived classic token with only `repo` and `delete_repo`,
  made for the run and revoked after it; not the GitHub CLI's own token,
  which would be widened for good and copied to disk). The harness
  creates private `it-…` repositories under the token's user (`POST
  /user/repos`; `felements` is a user account) and deletes them at
  teardown. The store uses the admin token for these cases, because a
  fine-grained token limited to the probe repository cannot see new
  repositories. They cover:
  - the contract's "new empty repository" cases, including the first
    push through `createFile` and the retry for the rest of the batch
  - identity: rename a repository and see the "renamed to" error from
    `listTree` and `writeBatch`, then the mirror survives an engine run

  Without the admin token these are skipped with that reason. The README
  says that this part runs with a classic token; the permissions involved
  (Contents: write) are the same for both token kinds.
- **Connect flow, through the real controller:** connect succeeds and
  lists the repository; a typed `owner/repo` resolves; the read-only token
  is caught by the write probe; a bad token gives the rejection message;
  the expiry is read from the header.
- **Engine end to end:** two engines with separate mirrors and journals
  on one test branch. A push from A pulls into B; concurrent edits produce
  the newest-wins result and a `.conflict-` copy.

The store contract and the connect flow tests take the provider as a
parameter today; the builder adapts what assumes a fresh repository per
test, without changing what is checked for Gitea and GitLab.

## 9. Documentation

- `AGENTS.md`: the new files, `github` registered, the shared expiry
  notice, and the `github` integration target.
- `doc/05_implementation_plan.md`: GitHub as completed (7.3); candidates
  renumbered.
- `doc/01_storage_models.md`, `doc/02_architecture.md`: the kind where
  remote vaults are described.
- `README.md` "Sync Freedom": GitHub vaults work.
- `PRIVACY.md`: a GitHub vault sends period files only to the repository
  the user picked on github.com; the token is kept in the platform
  keychain.
- `CHANGELOG.md` `[Unreleased]` → Added: the GitHub vault kind.
- `tool/integration/README.md`: the `github` target, the env file, the
  optional admin token, and how to create the tokens.

## 10. File map

New:

```
lib/src/sync/git_host/token_expiry.dart        (moved out of vault_kinds.dart)
lib/src/sync/github/github_settings.dart
lib/src/sync/github/github_api.dart
lib/src/sync/github/github_remote_store.dart
lib/src/sync/github/github_provider.dart
lib/src/providers/github_connect_controller.dart
lib/src/views/github_vault_form.dart
test/sync/git_host/token_expiry_test.dart
test/sync/github/fake_github.dart
test/sync/github/*_test.dart
test/github_connect_controller_test.dart
test/github_vault_form_test.dart
test/integration/github_*_test.dart
test/integration/support/github_admin.dart
```

Changed: `vault_kinds.dart` (the GitHub kind, the shared notice),
`open_vault_provider.dart` (registration), `gitlab_settings.dart` (the
moved helpers), `tool/integration/run.sh`, the integration support files
that assume a fresh repository, and the docs in section 9. No new
packages: `http`, `crypto`, `url_launcher` and `flutter_secure_storage` are
already dependencies.

## 11. Left to the builder

- The icon.
- Pagination details beyond the 10-page cap.
- The unique token name in the pre-filled URL.
- How the store contract's fresh-repository cases are parameterised.
- Whether `tokenExpiryNotice` keeps GitLab's static helpers as forwards.

## Appendix: verified against github.com

Probed on 2026-12-11 against `felements/flatplan-sync-probe` (private).
Unless the entry says otherwise, with the account's classic token (`repo`
scope) through `gh api` and plain HTTP without following redirects.

- **Empty repository:** `GET contents` answers 404 `This repository is
  empty.`; `GET git/ref/heads/main` answers 409 `Git Repository is
  empty.`; `GET branches` answers `[]`; `GET branches/main` answers 404
  `Branch not found`. Creating a blob or a tree answers 409 `Git
  Repository is empty.`
- **First file:** `PUT contents/budget/a.yaml` with `branch: main` on the
  empty repository answers 201 and creates the branch. The returned
  `content.sha` equals the locally computed blob SHA.
- **Push through git objects:** a tree with `base_tree` (the head
  **commit** SHA is accepted) and two inline-content entries, a commit
  with the head as parent, and `PATCH git/refs/heads/main {sha, force:
  false}` (200) give one commit changing both files. Blob SHAs of the
  listing equal the local `gitBlobSha`, multi-byte UTF-8 included.
- **Update and delete in one tree:** an entry with new content and an
  entry with `sha: null` give one commit; the deleted file is gone.
- **Deleting a path that does not exist:** `POST git/trees` answers 422
  `GitRPC::BadObjectState`. The stale check prevents sending this.
- **Stale head:** two commits on the same parent; the first branch move
  answers 200, the second 422 `Update is not a fast forward`, with or
  without `force: false` in the body. The branch keeps the first commit.
- **Moving a branch to the commit it already points at:** 200.
- **Missing branch:** `PATCH git/refs/heads/nope` answers 422 `Reference
  does not exist`; `GET git/ref/heads/nope` 404 `Not Found`; contents at
  `ref=nope` 404 `No commit found for the ref nope`.
- **Listing:** `GET git/trees/<commit>:budget` (and `main:budget`) lists
  the folder with `truncated: false`; a missing folder answers 404 `Not
  Found`; a file path answers 422 `Invalid object requested. SHA must
  identify a commit or a tree.`; a missing ref answers 404. `GET
  contents/<missing folder>` answers 404 `Not Found`, and a file path
  answers the file object.
- **Nested and non-ASCII folders:** `git/trees/<commit>:finance/budget`
  and `git/trees/<commit>:%D0%BC%D0%BE%D0%B9%20%D0%B1%D1%8E%D0%B4%D0%B6%D0%B5%D1%82`
  (`мой бюджет`, encoded per segment) list their files;
  `<commit>:finance/missing` answers 404.
- **Empty tree:** `POST git/trees {tree: []}` answers 422 `Invalid tree
  info`. A commit with `tree` set to git's empty tree
  `4b825dc642cb6eb9a060e54bf8d69288fbee4904` and no parents is accepted
  (201), and `POST git/refs` can point a new branch at it (201). On that
  commit, `git/trees/<commit>` (the root) and `<commit>:budget` both
  answer 404. A tree with `base_tree` set to that commit works. `DELETE
  git/refs/heads/<branch>` answers 204.
- **Last file:** Deleting the only remaining file through
  `base_tree` + `sha: null` answers 404 `Not Found`; with any other file
  left it works.
- **Reading:** `GET contents/<path>?ref=main` returns `encoding: base64`
  with line breaks in `content`, and the blob `sha`.
- **Renamed repository:** the old path answers 301 for GET (repository,
  ref, contents) and 307 for POST and PATCH, with `Location` set to
  `https://api.github.com/repositories/<id>/...`. `GET /repositories/<id>`
  returns the new `full_name`.
- **Archived repository:** `POST git/trees` and `PATCH git/refs` answer
  404 `Not Found` (not 403). `GET /repos/...` reports `archived: true`.
- **Branch protection on a private repository** needs GitHub Pro (403
  `Upgrade to GitHub Pro or make this repository public`), so it could not
  be probed on a free account; free-plan users cannot hit it either.
- **Bad token:** 401 `Bad credentials`, for classic and fine-grained
  shapes alike.
- A classic token's responses carry `X-OAuth-Scopes`.

### With fine-grained tokens

Two fine-grained tokens, created through the pre-filled form on
2026-12-11, limited to `felements/flatplan-sync-probe`, expiring
2027-01-10: one with Contents: Read and write, one with Contents:
Read-only (Metadata: Read-only is added to both by GitHub).

- **Pre-filled form:** `settings/personal-access-tokens/new?name=…&
  description=…&expires_in=30&contents=write` opened with the name,
  description, a custom expiry 30 days out and Contents: Read and write
  set. Repository access opened on "All repositories" and had to be
  switched to "Only select repositories" by hand. The name field says "A
  unique name for this token". The confirmation dialog lists the
  permissions and the expiry before anything is created; the token is
  shown once.
- **Expiry header:** every response, including `GET /user`, carries
  `GitHub-Authentication-Token-Expiration: 2027-01-09 23:00:00 UTC` for a
  token whose form showed 10 January 2027 (the account's time zone is
  UTC+1).
- **`GET /user/repos`** (no filter): 25 repositories, the selected
  private one plus all 24 public ones of the account, every one with
  `permissions.push: true`. With `visibility=private` (with or without
  `affiliation=owner`): only `felements/flatplan-sync-probe`.
- **`GET /repos/…` with the read-only token:** `permissions` is `{admin,
  maintain, push, triage, pull}` all true: it describes the account.
- **Write probe:** `POST git/blobs` answers 201 with the write token and
  403 `Resource not accessible by personal access token` with the
  read-only one. Moving the branch to its own head answers 200 and 403
  the same way; creating a tree 403 with the read-only token.
- **`X-Accepted-GitHub-Permissions`** names what an endpoint needs:
  `metadata=read` for the repository and `/user/repos`, `contents=read`
  for contents, `contents=write` for blobs and trees,
  `contents=write; contents=write,workflows=write` for moving a branch.
