# Gitea / Forgejo vault provider

Date: 2026-12-09
Status: implemented (Phase 7.2)

## Summary

The second remote vault provider. A vault can live in a folder of a Gitea
or Forgejo repository, reached through the REST API with an access token.
One provider serves both servers: Forgejo is a Gitea fork, and every
endpoint this provider uses behaves the same on both, apart from the
differences listed in the appendix.

It follows the GitLab provider
(`2026-09-16-gitlab-vault-provider-design.md`) closely. Versions are git
blob SHAs, each push is one commit, and a self-signed certificate is
trusted by pinning its fingerprint. The provider-neutral parts of the
GitLab code move to a shared place so both providers use them. GitLab's
own behaviour does not change.

This spec also adds a Docker-based integration suite. One local script
starts real Gitea, Forgejo and (on request) GitLab servers over HTTPS
with a self-signed certificate. It then runs the providers against them.

## Why

Gitea and Forgejo are the most common self-hosted git servers after
GitLab. The goal is to cover the usual installs:

- a public server with a normal certificate (Let's Encrypt or similar)
- an intranet server with a self-signed certificate

The provider is for anyone who runs one of these, not for one particular
server. The Docker suite exists so a developer can check, at any time,
that the app still connects to and syncs with the real servers. Mocked
HTTP alone cannot show that.

## Goals

- A "Gitea / Forgejo" vault kind with the same guarantees as GitLab:
  - one atomic commit per push
  - stale writes rejected, never silently overwritten
  - an ambiguous "not found" never empties the mirror
- Self-signed certificates handled by the existing fingerprint pin.
- Unit tests with fakes, as for GitLab.
- An integration suite against real servers in local Docker, rerunnable
  on any dev machine with one script. It covers Gitea and Forgejo by
  default and GitLab on request.

## Non-goals

- Running the integration suite in CI. Local runs are enough.
- OAuth sign-in, a GitHub provider, a Codeberg preset.
- Trusting a certificate authority instead of one certificate. A server
  whose certificate is replaced stops syncing until the user presses
  "Trust again". This is the same known limit as GitLab.
- Any change to how GitLab vaults behave.

## Anti-goals

These would make the work a failure even if it technically ran:

- A "skip certificate verification" switch. Anyone on the network path
  could then capture a token that reaches every repository the user can.
- Sending a commit request with an empty file list. Both servers then
  create an empty commit (verified, see appendix).
- Reading a 404 on the folder listing as "empty" before ruling out a
  missing repository or branch. The engine deletes mirror files that it
  no longer sees on the remote.
- Rewriting GitLab logic to share it. Only code that is already
  provider-neutral moves, and GitLab call sites change only their imports.

## Decisions

| Question | Decision | Who / why |
|---|---|---|
| One provider or two? | **One**, vault kind `gitea`, labelled "Gitea / Forgejo". The app does not need to know which server it talks to. | Agreed in conversation. The API surface is shared (appendix). |
| Share code with GitLab how? | **A separate provider over shared plumbing** (approach 1 below). | Picked in conversation. |
| Self-signed certificates? | **Pin one certificate by SHA-256 fingerprint**, exactly as GitLab. | Agreed in conversation. |
| Default server? | **None.** The server address is always required. | Agreed. Most installs are self-hosted. Codeberg, the big public Forgejo server, is meant for open-source projects, not private budget data. |
| Authentication? | **Access token** with the scope `write:repository` and nothing else. | Agreed. Verified to be enough for every call this provider makes. |
| Tests? | **Unit tests with fakes, plus a Docker integration suite run locally by a script.** | The user asked for both, and for local runs. The shape of the script is the builder's call within section 8. |
| GitLab in Docker? | **Yes, as an opt-in target of the same script.** | The user approved it (64 GB host). It checks that moving the shared code broke nothing. Opt-in because GitLab takes minutes to start. |
| What can be edited after creation? | **Name, token and trusted certificate.** Server, repository, branch and folder are fixed. | Same rule and reason as GitLab: the mirror and journal belong to one remote location. |
| How is the repository identified? | **`owner/repo` for requests, plus the numeric `repo_id` checked on every pull.** Redirects are never followed. | My call after review. A renamed repository answers its old path with a 301. A repository recreated at the old name is a different, empty repository. Both were verified, and both must be errors, not an empty vault. |
| Oldest supported server? | **The oldest release that passes the integration contract, starting from 1.20.** The suite runs it by default. | My call after review. The gate must be backed by a test, not by release notes. |
| Which repositories does the picker list? | **Private repositories the token can push to; a typed query also searches public ones.** | My call after review. On a public server, "the 50 most recent repositories" would be mostly other people's. `is_private=true` needs no extra token scope (verified). |

## Approaches considered

1. **Separate provider over shared plumbing (chosen).** Code that is
   already provider-neutral moves out of `sync/gitlab/` into a shared
   folder: blob hashing, the pinned HTTP client, the certificate offer, the
   folder-check model, and the generic form widgets. Gitea gets its own
   settings, API client, store, connect controller and form. Cost: about
   40 lines of stale-write checking and the roughly 300-line connect flow
   exist twice. Gain: GitLab's code paths stay exactly as tested, and the
   diff is easy to review.
2. **One shared "git host" layer.** GitLab and Gitea implement one
   interface; a single store, controller and form serve both. This means
   the least code, and a future GitHub provider becomes cheap. Rejected:
   it rewrites working GitLab code, and GitLab's quirks (gitlab.com
   default, legacy vs fine-grained tokens, token expiry, avatars) would
   all have to pass through the shared interface.

Also dropped:

- Gitea's one-file-at-a-time API: a push would make several commits and
  could stop halfway.
- Speaking the git protocol: there is no solid git library for Dart, and
  it would not help on phones.

Approach 1's extraction is also the first step of approach 2, should a
GitHub provider later make that worthwhile.

## 1. Shared plumbing

These move, with their tests, and keep their behaviour. GitLab code only
changes imports. Proposed locations (the builder may adjust names):

| What | From | To |
|---|---|---|
| `gitBlobSha` | `sync/gitlab/git_blob.dart` | `sync/git_host/git_blob.dart` |
| `certificateFingerprint`, `PinnedClient`, the client builder (renamed from `buildGitLabClient` to `buildPinnedClient`) | `sync/gitlab/gitlab_http.dart` | `sync/git_host/pinned_client.dart` |
| `CertificateRejected` | `sync/gitlab/gitlab_api.dart` | `sync/remote_store.dart`, beside `RemoteAuthRejected` |
| `ConnectStep`, `FolderCheckKind`, `FolderCheck` | `providers/gitlab_connect_controller.dart` | `providers/remote_connect.dart` |
| `showTrustCertificateDialog` and the private `_FolderStatus`, `_DoneLine`, `_TokenField`, `_ErrorLine` widgets, made public | `views/gitlab_vault_form.dart` | `components/remote_vault_form_parts.dart` |

`gitLabApiFor` stays in `gitlab_http.dart` and calls `buildPinnedClient`.
The HTTP-to-exception mapping inside `GitLabApi._send` does **not** move;
Gitea gets its own (section 3). If a moved widget has GitLab wording
baked in, the wording becomes a parameter. The GitLab form passes its
current text, so it renders exactly as before.

The full existing test suite must stay green after this step on its own,
before any Gitea code is added. That makes the move one reviewable commit.

## 2. Vault location and secrets

A Gitea vault is `VaultLocation.remote(kind: 'gitea', settings: {...},
secretNames: ['token'])`. Settings keys, all non-secret:

| key | example | notes |
|---|---|---|
| `base_url` | `https://git.example.lan` | Scheme, host, optional port and path prefix (servers behind a sub-path, such as `https://example.com/git`). No trailing slash. Plain `http://` is allowed. |
| `owner` | `alice` | user or organisation |
| `repo` | `budget` | |
| `repo_id` | `42` | numeric id, recorded at creation and checked on every pull (section 4) |
| `branch` | `main` | |
| `folder` | `budget` | no leading or trailing slash; empty means the repository root |
| `cert_fingerprint` | `AB:CD:…` | same format and meaning as GitLab; absent when the system trust store is used |

`GiteaSettings` (`sync/gitea/gitea_settings.dart`) is the typed view,
with `fromSettings`, `toSettings`, `host`, `pathOf(name)` and
`locationLine`. Normalisation of the URL and folder reuses GitLab's rules,
which are copied, not shared.

The location line is `<host> · owner/repo/folder`, with the folder part
omitted when empty, for example `git.example.lan · alice/budget/budget`.

Requests address the repository by `owner/repo`, because the contents
API only takes the path. The numeric `repo_id` guards that path. On
2026-12-09 both servers answered a renamed repository's old path with a
`301` to the new one, for GET and POST alike. After a rename, a new
repository created at the old name has a new id and is empty. Without
the guard, the first case would let pulls silently follow the redirect
while every push fails. The second would make the vault see an empty
folder and delete the mirror's files. Section 4 turns both into errors
that leave the mirror untouched. The fix in both cases is a new vault, as
for any other location change.

There is no token-expiry notice. Neither server reports an expiry for
access tokens (verified).

Secrets reuse `SecureVaultSecrets` unchanged: token written first,
registry entry second, as for GitLab.

## 3. `GiteaApi`

A thin typed client in `sync/gitea/gitea_api.dart`. All paths are under
`<base_url>/api/v1`. Every request sends `Authorization: token <token>`
and `Accept: application/json`, with one 30-second deadline for the whole
exchange.

| method | request | notes |
|---|---|---|
| `version()` | `GET /version` | `{"version": "..."}` |
| `searchRepos(q)` | `GET /repos/search?q=<q>&limit=50&sort=updated&order=desc`, with `is_private=true` added for the private request | Answer is `{"ok": true, "data": [...]}`. With an empty query, one request with `is_private=true`: on a public server the unfiltered list is mostly other people's repositories. With a typed query, two requests (private and unfiltered) merged by id, private first. Keep only entries with `permissions.push == true` and `archived == false`. |
| `repo(owner, repo)` | `GET /repos/{owner}/{repo}` | uses `id`, `full_name`, `name`, `default_branch`, `empty`, `permissions.push` |
| `repoById(id)` | `GET /repositories/{id}` | used only to name the new path in the "renamed" error |
| `branches(owner, repo)` | `GET /repos/{owner}/{repo}/branches` | An empty repository answers `null` on Gitea 28 and on both 1.20 releases, and `[]` on Forgejo 16 (see the appendix); either means none. Follow pagination until done. |
| `branchExists(owner, repo, b)` | `GET /repos/{owner}/{repo}/branches/{b}` | 200 true, 404 false |
| `list(owner, repo, ref, path)` | `GET /repos/{owner}/{repo}/contents/{path}?ref=` or, for the root, `.../contents?ref=` | array of `{name, path, sha, type}`; `type` is `file`, `dir`, `symlink` or `submodule`. An object instead of an array means the path is a file: error "`<folder>` is a file, not a folder". |
| `readFile(owner, repo, ref, path)` | `GET /repos/{owner}/{repo}/contents/{path}?ref=` | `content` is base64 (strip whitespace before decoding), `sha` is the blob SHA |
| `changeFiles(owner, repo, branch, message, files)` | `POST /repos/{owner}/{repo}/contents` with `{branch, message, files: [{operation, path, content?, sha?}]}` | `operation` is `create`, `update` or `delete`; `content` is base64; `sha` is the current blob SHA for update and delete |
| `probeWriteAccess(owner, repo, branch)` | `POST /repos/{owner}/{repo}/contents` with `{branch, message}` and **no `files` key** | Makes no commit. 403 means the token lacks `write:repository`; 422 (`[Files]: Required`) means it has it. Never send `files: []`: that makes an empty commit. |

Every request sets `followRedirects = false`. A 3xx answer throws
`RepositoryMoved(location)`, a `GiteaApiException` subtype carrying the
`Location` header. Following redirects is never right here: a GET would
silently read a renamed repository, and a POST would fail with no
explanation.

Path segments are percent-encoded **one segment at a time**, and the
slashes between them stay literal (`contents/budget/2026-09-september.yaml`).
This differs from GitLab, which encodes the whole path into one segment.

Response mapping:

| response | exception |
|---|---|
| socket error, handshake failure, timeout, 429, 502, 503, 504 | `RemoteUnreachable` |
| handshake failure where the pinned client recorded a rejected certificate | `CertificateRejected` |
| 401 | `RemoteAuthRejected("Gitea rejected the token. Replace it in the vault settings.")`. The same wording serves Forgejo; the builder may say "The server" instead. |
| other non-2xx | `GiteaApiException(status, message)` |
| 2xx with a body that does not parse | `GiteaApiException` ("Unexpected answer from the server"), never a raw `FormatException` or `TypeError` |

`message` is the JSON `message` field. When the body also has a
non-empty `errors` array, append its first entry, because Forgejo
sometimes puts a generic word in `message` (`GetContentsOrList`) and the
specifics in `errors`. Fall back to `HTTP <status>`.

## 4. `GiteaRemoteStore`

`sync/gitea/gitea_remote_store.dart`, implementing `RemoteStore`. Names
are file names directly inside the vault folder.

`listTree()`:

1. **Identity check, on every call.** `api.repo(owner, repo)`:
   - `RepositoryMoved` triggers a best-effort `api.repoById(repo_id)` to
     find the new name. It then throws
     `GiteaApiException(301, "owner/repo was renamed to <new>. Create a new
     vault for it.")`, or "owner/repo has moved" when the lookup fails.
   - A 404 throws `GiteaApiException(404, "Repository owner/repo was not
     found. It may have been renamed or deleted.")`.
   - If the answer's `id` differs from `repo_id`, throw
     `GiteaApiException(409, "owner/repo is no longer the repository this
     vault was created with. Create a new vault.")`.
   - If the repository is `empty`, return `{}`. It is the right
     repository, so this is safe.
2. `api.list(owner, repo, branch, folder)`. Keep `type == "file"` entries
   and return `name -> sha`. Directories, symlinks and submodules are
   ignored. Forgejo answers an empty folder or repository with `200 []`,
   which gives `{}`.
3. On 404 from the listing: if `branchExists`, return `{}` (the folder
   does not exist yet). Otherwise throw `GiteaApiException(404, "Branch
   '<branch>' was not found in owner/repo.")`.

A pull therefore costs two requests (three when the folder is missing).
That is acceptable for a sync that runs on triggers, and it is the price
of never mistaking a different repository for an empty one.

`read(name)`: `api.readFile`; version is the returned `sha`. A 404 throws,
because the engine reads only names it has just listed.

`writeBatch(changes)`:

1. `listTree()` for the current SHAs.
2. Stale check, identical to GitLab's five cases. On any stale name, throw
   `RemoteConflict(names)` and send nothing.
3. Drop every put whose `gitBlobSha(content)` equals its
   `expectedVersion`; its version is returned unchanged.
4. **If no operations remain, return without a request.**
5. Build operations: `create` for a put with `expectedVersion` null;
   `update` with `sha: expectedVersion`; `delete` with `sha:
   expectedVersion`. Content is base64 of the UTF-8 bytes.
6. `api.changeFiles(owner, repo, branch, "FlatPlan sync: <n> file(s)",
   files)`. The servers check every `sha` themselves and refuse the whole
   batch if one is stale (verified: no file of a refused batch changes).
   On an empty repository the call creates the branch (verified).
7. Return `name -> gitBlobSha(content)` for every put. The server's blob
   SHA equals the locally computed one (verified).

Server-side refusals, which cover the race between step 1 and step 6:

| answer | becomes |
|---|---|
| 409 or 422 with a message containing `sha does not match` (Forgejo uses 409, Gitea 422) | `RemoteConflict` with the names of the batch's update and delete operations. The engine's retry pulls again and rebuilds. |
| 422 with `already exists` | `RemoteConflict` with the batch's create names |
| 404 with `branch does not exist` | `GiteaApiException(404, "Branch '<branch>' was not found in owner/repo.")` |
| 403 | `GiteaApiException(403, "The server refused the push to '<branch>': <message>. Check that the token has write:repository and the branch is not protected.")` |

Registration: `giteaStoreFactory` in `sync/gitea/gitea_provider.dart`,
registered under `gitea` in `remoteStoreRegistryProvider` next to GitLab.
Opening a vault makes no request.

## 5. Connect flow

### Controller

`GiteaConnectController` (`providers/gitea_connect_controller.dart`) is a
`ChangeNotifier` like `GitLabConnectController`, built by the form with an
API factory from `giteaApiFactoryProvider`, which tests override with a
`MockClient`. Its steps are the shared `ConnectStep`: server, token, repo
(the `project` step), target.

`connect(token)` stops at the first failure with a message naming the fix:

1. `version()`.
   - `CertificateRejected` sets `pendingCertificate`. "Trust" stores the
     fingerprint and reruns `connect`, exactly as GitLab.
   - `RemoteUnreachable` gives "Could not reach `<base_url>`".
   - A 404, or a body without `version`, gives "No Gitea or Forgejo API
     found at `<base_url>`. Check the address."
   - A version of the form `1.N` with N below the supported minimum gives
     "This server runs version `<v>`; FlatPlan needs Gitea or Forgejo
     1.`<min>` or newer." Every other version string is accepted. The
     minimum starts at 1.20, where the multi-file commit endpoint arrived.
     It is raised to the oldest release whose `gitea-min` and
     `forgejo-min` integration targets pass every contract test (section
     8). The write probe's "no commit" behaviour is the one most likely to
     differ on old servers. The constant and the docs state the result.
   - On success the server is shown as "Connected to Forgejo `<v>`" when
     the version contains `+gitea-`, else "Connected to Gitea `<v>`".
2. `searchRepos("")`.
   - 401 gives "The server rejected this token."
   - 403 gives the server's message, which names the missing scope.
3. The step becomes `project`, showing the first results.

The first list shows the private repositories the token can push to. A
hint under it says "Public repository? Type its name or paste
owner/repo." `search(query)` debounces 300 ms. When the query contains
`/` and the filtered results are empty, it also tries `repo(owner,
repo)` and shows that repository if found. The chosen repository's `id`
is stored as `repo_id`.

`selectRepo(r)`:

1. `repo(owner, repo)` for fresh permissions. If `permissions.push` is
   false: "You can read this repository but not push to it."
2. `probeWriteAccess(owner, repo, default_branch)`.
   - 403: "This token can read but not write. Create a token with
     Repository: Read and Write."
   - 422: continue.
   - Any other answer: continue (best effort; a real problem shows at the
     first push).
3. `branches`, preselecting `default_branch`. On an empty repository the
   branch list is empty: the default branch is offered as "will be created
   on first sync".
4. Suggest the vault name from the repository name. Move to `target`.

`checkFolder()` matches GitLab's outcomes: period files counted (names
ending `.yaml` without `.conflict-`, with first and last), empty, missing,
new repository (when `empty`), or the server's error message.

### Form

`GiteaVaultForm` (`views/gitea_vault_form.dart`), registered as
`giteaVaultKind` with label "Gitea / Forgejo". The icon is the builder's
choice, as long as it differs from GitLab's. One scrolling column, built
from the shared form parts:

```
Server   [ https://git.example.lan          ]
Token    [ ••••••••••••••••  ]  [Connect]
         ▸ How to create a token
Repo     [ search, or paste owner/repo ]
Branch   [ main ▾ ]   Folder [ budget ]   3 period files found
Name     [ budget ]                         [Create vault]
```

1. **Server.** A required URL field, hint "https://git.example.com
   (http:// is allowed for internal servers)".
2. **Token.** A password field and "Connect". The expandable "How to
   create a token" says: User settings → Applications → Generate new
   token; give it a name; set repository and organisation access to "All"
   (or the repositories it should reach); under permissions set
   "repository" to "Read and write"; nothing else is needed. The token
   is shown once. The builder checks these labels against the Gitea and
   Forgejo containers' UIs and corrects them if they differ.
3. **Repository.** Search with results, each row showing name and
   `owner/repo`. Hint: "Type to search, or paste owner/repo".
4. **Branch and folder.** As GitLab.
5. **Name** and "Create vault".

Create, the trust dialog, and the edit form behave as for GitLab. In the
edit form, location fields are read-only with the hint "To use a
different repository or folder, create a new vault". "Replace token"
runs `connect` plus the write probe against the stored repository. A
vault with a pinned certificate offers "Trust again".

## 6. Error handling

Nothing falls back silently. Sync errors appear in the switcher status
line and the vault list, never in period editing.

| situation | behaviour |
|---|---|
| no network, timeout, 429, 5xx gateway errors | Offline; dirty files wait |
| 401 | "Gitea rejected the token. Replace it in the vault settings." |
| 403 during sync | the push-refused message from section 4 |
| certificate changed | "The server's certificate changed. Trust it again in the vault settings." Never re-trusted automatically. |
| listing 404 | resolved as in section 4; a missing repository or branch is an error, never empty |
| stale versions, either side | `RemoteConflict`, handled by the engine's existing retry |
| keychain unavailable | the form's save fails with the platform error; no vault created |
| secret missing at open | existing resolver behaviour |

## 7. Unit tests

All with fakes, no network, except the existing local TLS test.

- **Shared plumbing:** the moved tests pass unchanged apart from imports;
  the GitLab suites stay green.
- **`GiteaSettings`:** round trip, URL and folder normalisation, location
  line with and without folder, path prefix in `base_url`.
- **`GiteaApi` against `MockClient`:**
  - the token and accept headers
  - per-segment path encoding of `budget/2026-09-september.yaml` and of a
    name with spaces
  - root listing
  - base64 decoding, including a multi-byte UTF-8 file and base64 with
    line breaks
  - search filtering on `push` and `archived`
  - `null` branches
  - every status mapping
  - a 3xx is not followed and becomes `RepositoryMoved` carrying its
    `Location`
  - `searchRepos` sends one private request for an empty query and two
    for a typed one, merged without duplicates
  - message extraction from `message` plus `errors`
  - timeout
  - malformed 2xx bodies
- **`GiteaRemoteStore`:**
  - `listTree` keeps only files
  - the four 404 outcomes, plus a 200 `[]`
  - `read` version
  - operation mapping with `sha`
  - the five stale cases, with nothing sent
  - identical puts dropped, and no request when nothing remains (assert
    that no POST is made)
  - 409 and 422 `sha does not match` and 422 `already exists` mapped to
    `RemoteConflict`
  - branch 404 and 403 rewrites
  - the identity check:
    - a 301 gives the "renamed to" error, with and without a successful
      `repoById`
    - a different `id` at the same path gives an error, including when
      that repository is empty
    - a missing repository gives the not-found error
    - none of these returns `{}`
  - returned versions equal `gitBlobSha`
  - the engine's push and pull scenarios over a scripted `FakeGitea`, as
    `gitlab_engine_test.dart` does
- **`GiteaConnectController`:**
  - happy path
  - certificate offer, then trust, then success
  - not a Gitea server
  - version 1.19 refused
  - Forgejo and Gitea labels
  - 401
  - 403 with a scope message
  - write probe 403 caught, write probe 422 passes, other answers pass
  - no push permission
  - typed `owner/repo`
  - empty repository with a default branch to create
  - each folder-check outcome
- **Widgets:**
  - the kind chooser lists "Gitea / Forgejo"
  - the URL is required before connecting
  - the steps reveal in order
  - trust dialog
  - the edit form's read-only location, "Replace token" and "Trust again"
  - the location line
- **Registry:** `gitea` is supported, and opening a vault makes no request.

## 8. Integration suite (Docker, local)

### Script

`tool/integration/run.sh [target...] [--keep]`. The targets are:

- `gitea` and `forgejo`: the newest pinned releases
- `gitea-min` and `forgejo-min`: the oldest supported releases, which
  back the version gate
- `gitlab`

With no target it runs the four Gitea and Forgejo targets; each starts in
seconds. `gitlab` is opt-in because GitLab CE needs several minutes and
about 4 GB of RAM to start. The script:

1. Generates a fresh self-signed certificate in a gitignored work folder,
   `.dart_tool/integration/`. Its only SAN is `git.flatplan.invalid`, on
   purpose: the tests reach every server as `localhost`, so every
   connection is a name mismatch, which proves the pin covers an intranet
   server reached by an address its certificate was not issued for.
2. Starts the chosen servers with `docker compose`
   (`tool/integration/compose.yaml`), each serving HTTPS on its own local
   port with that certificate. Image tags are pinned, so a run is
   reproducible; updating a tag is a deliberate change. The pinned tags are
   `gitea/gitea:28.4.0`, `codeberg.org/forgejo/forgejo:16.0.7`,
   `gitea/gitea:1.20.6`, `codeberg.org/forgejo/forgejo:1.20.6-1` and
   `gitlab/gitlab-ce:19.6.3-ce.0` (Forgejo has no `latest` tag). Gitea and
   Forgejo skip the install wizard through environment settings
   (`INSTALL_LOCK`, SQLite); GitLab takes its root password from the
   environment.
3. Waits for each server to answer its version endpoint.
4. Per server, creates a user and tokens (each test makes the repository
   it needs):
   - Gitea and Forgejo: one token with only `write:repository` (proving
     that is enough) and one with only `read:repository`, for the
     write-probe test. Both through the admin CLI inside the container.
   - GitLab: a personal access token with `api` through `gitlab-rails
     runner`.
5. Writes the connection details (URLs, user names, passwords, tokens and
   the certificate fingerprint) to a gitignored file in the work folder, and
   runs `flutter test --tags integration` with its path in an environment
   variable.
6. Stops and removes the containers and volumes, unless `--keep` is given.
   With `--keep` it prints each server's URL, user, password and token, so
   a developer can connect the running FlatPlan app to them by hand.

It exits non-zero if any step or test fails. It prints which server and
step failed, and leaves the containers running in that case so they can be
inspected. Tokens exist only for one run and are never committed.

### Tests

`test/integration/`, tagged `integration`. When the connection file is
absent they are skipped with a reason pointing at the script. A plain
`flutter test` therefore stays green on a machine without Docker and
reports them as skipped.

A shared store-contract test, parameterised by a store factory, runs
against each target. Gitea and Forgejo use `GiteaRemoteStore`, GitLab uses
`GitLabRemoteStore`. It checks:

- On a new empty repository, `listTree` is `{}`, and the first push
  creates the branch and the folder.
- Put, list and read round-trip, including multi-byte UTF-8 content.
  Returned versions equal the server's SHAs.
- A stale put and a stale delete raise `RemoteConflict`. The branch head
  does not move.
- The server-side check: a commit sent with a stale `sha` directly
  through the API client becomes `RemoteConflict` (Gitea and Forgejo).
- An all-identical push sends nothing, and the branch head does not move.
- A missing folder on an existing branch is `{}`. A missing branch is an
  error.
- Gitea and Forgejo only:
  - after renaming the repository through the admin API, `listTree` and
    `writeBatch` raise the "renamed to" error naming the new path
  - after creating a new, empty repository at the old name, `listTree`
    raises the "no longer the repository" error
  - in an engine run over both cases, the mirror's files survive

Per target, also:

- **Certificate:**
  - no pin gives `CertificateRejected` carrying the fingerprint of the
    script's certificate
  - a wrong pin is rejected
  - the right pin connects
- **Connect flow, through the real controller:**
  - connect succeeds and shows the server and version
  - search finds the repository
  - a typed `owner/repo` resolves
  - the folder check shows "new repository" before the first push and
    "N period files" after it
  - a bad token gives the rejection message
  - for Gitea and Forgejo, the read-only token is caught by the write probe
- **Engine end to end:** two engines with separate mirrors and journals on
  one repository. A push from A pulls into B. Concurrent edits on both
  produce the newest-wins result and a `.conflict-` copy, as
  `ConflictPolicy` defines.

Not in CI.

## 9. Documentation

- `AGENTS.md`: the new and moved files, `gitea` registered, and how to run
  the integration script.
- `doc/05_implementation_plan.md`: Gitea / Forgejo as completed (7.2);
  candidates updated.
- `doc/01_storage_models.md`, `doc/02_architecture.md`: mention the kind
  where remote vaults are described.
- `README.md` "Sync Freedom": GitLab, Gitea and Forgejo vaults work.
- `PRIVACY.md`: a Gitea / Forgejo vault sends period files only to the
  server the user configured; the token is kept in the platform keychain.
- `CHANGELOG.md` `[Unreleased]` → Added: the vault kind, and the
  integration script for developers.
- `tool/integration/README.md`: prerequisites (Docker with compose,
  Flutter), usage, targets, `--keep`, and how to update a pinned image tag.

## 10. File map

New:

```
lib/src/sync/git_host/git_blob.dart            (moved)
lib/src/sync/git_host/pinned_client.dart       (moved out of gitlab_http.dart)
lib/src/sync/gitea/gitea_settings.dart
lib/src/sync/gitea/gitea_api.dart
lib/src/sync/gitea/gitea_remote_store.dart
lib/src/sync/gitea/gitea_provider.dart
lib/src/providers/remote_connect.dart          (moved out of the GitLab controller)
lib/src/providers/gitea_connect_controller.dart
lib/src/components/remote_vault_form_parts.dart (moved out of the GitLab form)
lib/src/views/gitea_vault_form.dart
test/sync/git_host/*_test.dart                 (moved)
test/sync/gitea/fake_gitea.dart
test/sync/gitea/*_test.dart
test/gitea_connect_controller_test.dart
test/gitea_vault_form_test.dart
test/integration/*_test.dart
tool/integration/run.sh
tool/integration/compose.yaml
tool/integration/README.md
```

Changed: `remote_store.dart` (`CertificateRejected`), the GitLab files
(imports only), `open_vault_provider.dart` (registration),
`vault_kinds.dart`, `.gitignore` if the work folder is outside
`.dart_tool/`, a `dart_test.yaml` declaring the `integration` tag, and the
docs in section 9. No new packages: `http`, `crypto` and
`flutter_secure_storage` are already dependencies. No platform changes:
macOS already has the network entitlement.

## 11. Left to the builder

- Exact names of the shared folder and files in section 1.
- The icon.
- Branch-list pagination details (page size, headers).
- How the connection details reach the tests (file path in an environment
  variable is the suggestion).
- The pinned GitLab CE tag and how the script waits for GitLab readiness.
- Checking the token-creation labels against both servers' UIs.

## Appendix: verified against live servers

Probed on 2026-12-09 against `gitea/gitea:latest` (version 28.4.0) and
`codeberg.org/forgejo/forgejo:16` (version `16.0.7+gitea-1.22.0`), both
over HTTPS with a self-signed certificate. Unless noted, both behave the
same. Rechecked on 2026-12-10 through `tool/integration/run.sh`, which
adds the oldest supported releases, `gitea/gitea:1.20.6` (version
`1.20.6`) and `codeberg.org/forgejo/forgejo:1.20.6-1` (version
`1.20.6+1`); where they differ from the newest, the entry says so.

- A token with only `write:repository` can search, read the repository,
  list branches and contents, read files and commit. `/user` and
  `/user/repos` need `read:user`, so the provider does not use them.
- A bad token gives 401 on every endpoint, including the otherwise public
  `/repos/search`.
- Contents listing returns `sha` equal to `git hash-object` of the file.
  The raw endpoint also sends it as the `ETag`.
- `POST /repos/{o}/{r}/contents` with several files is one commit, and is
  atomic: a batch with one valid update and one stale delete changes
  nothing.
- Stale `sha`: Gitea 422, Forgejo 409, both with `sha does not match`.
  Forgejo 1.20.6+1 answers 422, like Gitea. `create` on an existing
  path: 422 `already exists` on all four.
- Gitea accepts an `update` with no `sha` (no check); Forgejo refuses it
  (422). Forgejo 1.20.6+1 accepts it, like Gitea. The provider always
  sends `sha`.
- `files: []` creates an empty commit on both. Omitting `files` gives 422
  `[Files]: Required` with no commit. A token with only `read:repository`
  gets 403 on that same request, before validation.
- Committing to an empty repository with `branch: main` creates the
  branch. Committing to a missing branch of a non-empty repository gives
  404 with `branch does not exist` in `message` on all four (Gitea 28
  adds the repository id: `branch does not exist [repo_id: 2 name: nope]`).
- Listing an empty repository, at any path and any `ref`: Gitea 28.4.0
  answers 404 (`object does not exist [id: main, rel_path: ]`); Forgejo
  16.0.7, Gitea 1.20.6 and Forgejo 1.20.6+1 answer `200 []`. The store
  never lists an empty repository: the repository read before every
  listing says `empty: true` on all four. Branch list of an empty
  repository: Forgejo 16 `[]`, the other three `null`.
- Listing an unknown `ref` of a non-empty repository is 404 `object does
  not exist [id: <ref>, rel_path: ]` on all four, for the root, an
  existing folder, a missing folder and a file alike; never `200 []`. So
  a missing branch always reaches the store's `branchExists` check and
  becomes an error, and is never read as an empty vault.
- Changing (`update` or `delete`) a missing file: Gitea 28 404 `object
  does not exist`; Forgejo 16, Gitea 1.20.6 and Forgejo 1.20.6+1 500 with
  an empty `message`. The store's own stale check prevents sending this.
- Forgejo, and Gitea 1.20, sometimes answer with a generic `message` and
  the details in `errors` (a 404 for a missing path, for instance).
  Gitea 28 puts the details in `message`, and answers
  `GET /branches/<missing>` with just `not found`.
- `GET /version` works on all four. Forgejo 7 and later report
  `<version>+gitea-<compat>` (`16.0.7+gitea-1.22.0`). Forgejo 1.20.6-1
  reports `1.20.6+1`: the Gitea version and its build number after a
  `+`, although the image tag has a `-`. The connect flow names a
  version ending in `+<digits>` or `-<digits>` Forgejo.
  `/api/forgejo/v1/version` exists only on Forgejo.
- `Authorization: token` and `Authorization: Bearer` both work.
- Token listings carry no expiry.
- Renaming a repository makes its old API paths answer `301` with
  `Location` set to the new path, for GET and POST alike. The 1.20
  releases answer `307` instead; the API client treats every 3xx as a
  move.
  `GET /repositories/{id}` returns the new `full_name`. A repository
  created afterwards at the old name has a new `id` and `empty: true`.
- `/repos/search` lists other users' public repositories too. Adding
  `is_private=true` leaves only private repositories the token can reach,
  with no extra scope.
- The token-creation pages, read through the web UI on 2026-12-10, all
  spell it "Repository and organization access" (with a z). Gitea 28.4.0:
  Applications has the form "Generate New Token" under "Manage Access
  Tokens"; access is "Public only" or "All (public, private, and
  limited)"; each permission category (activitypub, issue, misc,
  notification, organization, package, repository, user) is "No Access",
  "Read" or "Read and Write". Forgejo 16.0.7: Applications lists "Access
  tokens" with a "New access token" button that opens "Generate new
  token"; access also offers "Specific repositories"; the permissions sit
  under "Select permissions" and read "Read and write". On both 1.20.6
  releases the form is on the Applications page itself, access is "Public
  only" or "All", and the permissions are a collapsed "Select permissions"
  section. The help text in `gitea_vault_form.dart` says what is true for
  all of them.

### Version gate

`GiteaConnectController.minimumMinor` is 20: 1.20 brought the multi-file
commit endpoint every push uses. Verified on 2026-12-10: the whole
integration suite (certificate pinning, the store contract, the
repository-identity checks and the two-device engine runs) passes on
Gitea 1.20.6 and Forgejo 1.20.6+1, the `gitea-min` and `forgejo-min`
targets, so the minimum stays at 1.20.
