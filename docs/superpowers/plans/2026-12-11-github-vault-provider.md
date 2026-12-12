# GitHub Vault Provider Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add a "GitHub" remote vault kind that syncs a vault folder in a github.com repository through the REST API, one commit per push, with a fine-grained personal access token. Unit tests cover it with a scripted fake; an opt-in integration target checks it against real github.com.

**Architecture:** `lib/src/sync/github/` adds settings, an API client, a `RemoteStore` and registration, beside `gitlab/` and `gitea/`. They reuse `git_host/git_blob.dart`, `providers/remote_connect.dart` and `components/remote_vault_form_parts.dart`. A push reads the branch head and the folder tree at that commit. It then creates a tree on top of the head and a commit with the head as parent, and moves the branch with `force: false`, so a head that moved meanwhile ends in `RemoteConflict`. A `GitHubConnectController` and `GitHubVaultForm` follow the Gitea connect flow without the server and certificate steps. `tool/integration/run.sh github` runs `test/integration/` against a real repository using tokens from a file outside the repository.

**Tech Stack:** Flutter / Dart, `package:http` (`MockClient` in unit tests), `hooks_riverpod` + `riverpod_generator`, `flutter_hooks`, `url_launcher`, bash.

**Spec:** `docs/superpowers/specs/2026-12-11-github-vault-provider-design.md`. Read it before any task. Its appendix lists GitHub's verified answers, which `FakeGitHub` must reproduce.

## Global Constraints

- Vault kind `github`, label `GitHub`, secret name `token`. Settings keys: `owner`, `repo`, `repo_id`, `branch`, `folder`, `token_expires_at` (`yyyy-MM-dd`, absent when null). There is no `base_url` key.
- Every GitHub request:
  - goes to `https://api.github.com` (`GitHubApi.apiRoot`; tests may pass another `baseUrl`)
  - sends `Authorization: Bearer <token>`, `Accept: application/vnd.github+json`, `X-GitHub-Api-Version: 2022-11-28` and `User-Agent: FlatPlan`
  - sets `followRedirects = false`
  - runs under one 30-second deadline for the whole exchange
- The branch move always sends `force: false`. No code path ever sends `force: true`.
- Nothing is sent when a push has nothing to change. `GitHubApi.createTree` throws `ArgumentError` on an empty change list, without a request.
- A truncated tree listing is an error, never a partial result.
- Path segments are encoded one at a time (`Uri.encodeComponent` per segment) and the slashes stay literal. This applies to file paths, the folder in `{commit}:{folder}`, and branch names in `git/ref/heads/{branch}` and `git/refs/heads/{branch}`.
- GitLab and Gitea behaviour is unchanged. Task 1 is the only task that touches their code, and their existing tests pass unchanged.
- Integration tests use `test()`, never `testWidgets()`. The widget test binding replaces `HttpClient` with one that answers 400 to everything. GitHub integration tests never write to `main` of the probe repository.
- No token is printed, logged, written into the repository or into `.dart_tool/`. GitHub tokens reach the tests only through the file `FLATPLAN_GITHUB_ENV` names.
- Each task ends with `flutter analyze` reporting `No issues found!` and a green `flutter test`. Commits are conventional and end with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- After editing a `@Riverpod` declaration, run `dart run build_runner build --delete-conflicting-outputs`.
- Exact user-facing copy. Placeholders are in angle brackets.

| Where | Text |
|---|---|
| kind label | `GitHub` |
| location line | `GitHub · <owner>/<repo>/<folder>` (folder part omitted when empty) |
| 401 during sync | `GitHub rejected the token. Replace it in the vault settings.` |
| 401 at connect | `GitHub rejected this token. Check it and try again.` |
| unreachable at connect | `Could not reach GitHub.` |
| rate limit | `GitHub asked FlatPlan to slow down; will retry later.` |
| no token | `Enter an access token first.` |
| classic token without `repo` | `This classic token cannot reach private repositories. Create a fine-grained token with the button below.` |
| connected | `Connected to GitHub` |
| archived, at connect | `This repository is archived, so nothing can be pushed to it.` |
| no push permission | `You can read this repository but not push to it.` |
| read-only token | `This token can read but not write. Create a token with Contents: Read and write.` |
| renamed | `<owner>/<repo> was renamed to <new>. Create a new vault for it.` |
| renamed, new name unknown | `<owner>/<repo> has moved. Create a new vault for it.` |
| different repository | `<owner>/<repo> is no longer the repository this vault was created with. Create a new vault.` |
| repository missing | `Repository <owner>/<repo> was not found, or the token cannot see it. It may have been renamed or deleted.` |
| archived, at push | `<owner>/<repo> is archived on GitHub, so nothing can be pushed to it.` |
| branch missing | `Branch '<branch>' was not found in <owner>/<repo>.` |
| push refused | `GitHub refused the push to '<branch>': <message>. Check that the token has Contents: Read and write and the branch is not protected.` |
| folder is a file | `'<folder>' is a file, not a folder.` |
| truncated listing | `GitHub listed '<folder>' only in part, so FlatPlan will not sync it.` |
| malformed answer | `Unexpected answer from GitHub: <detail>` |
| commit message | `FlatPlan sync: 1 file` / `FlatPlan sync: <n> files` |
| token field label | `Fine-grained personal access token` |
| token button | `Create a token on GitHub` |
| token help title | `What the token needs` |
| token help body | `Under "Repository access", choose "Only select repositories" and pick the repository for your budget. "Contents: Read and write" is already set. You may change the expiry, up to "No expiration". Press "Generate token" and paste the token here: GitHub shows it only once.` |
| repository field hint | `Filter, or paste owner/repo` |
| public hint | `Public repository? Paste owner/repo.` |
| empty-list hint | `This token has no private repositories. Pick one under Repository access when creating the token, or paste owner/repo.` |
| new branch helper | `Will be created on first sync` |
| edit hint | `To use a different repository or folder, create a new vault.` |
| token form URL | `https://github.com/settings/personal-access-tokens/new?name=<FlatPlan yyyy-MM-dd HH:mm:ss, encoded>&description=FlatPlan%20budget%20sync&expires_in=366&contents=write` |

## Review Focus

Five inputs the spec implies but its tests don't exercise, each pinned by a test in the task that owns the code:

1. **A token pasted with spaces or a line break**, as copying from GitHub's page often gives. Expected: trimmed before use and before saving. Test: Task 5 `connect trims the pasted token`.
2. **A repository pasted as a URL or a clone address** (`https://github.com/alice/budget`, `github.com/alice/budget/`, `alice/budget.git`). Expected: resolved like `alice/budget`. Test: Task 5 `a pasted GitHub URL or clone address resolves`.
3. **A branch name with a slash** (`budget/sync`). Expected: `git/ref/heads/budget/sync`, slashes literal, never `%2F`. Test: Task 3 `branch names keep their slashes`.
4. **A token expiring near midnight UTC.** GitHub answered `2027-01-09 23:00:00 UTC` for a token the form showed as 10 January. Expected: the stored date is the user's local date. Test: Task 2 `parseExpiryHeader gives the local date`.
5. **The connection dropping after the commit is made but before the branch moves.** Expected: nothing changes on the branch, the error is `RemoteUnreachable`, and the next push succeeds with exactly one new commit. Test: Task 4 `a push cut off before the branch move leaves the branch as it was`.

---

### Task 1: Share the token-expiry notice

**Files:**
- Create: `lib/src/sync/git_host/token_expiry.dart`, `test/sync/git_host/token_expiry_test.dart`
- Modify: `lib/src/sync/gitlab/gitlab_settings.dart` (`parseExpiry` and `formatDate` become one-line forwards), `lib/src/views/vault_kinds.dart` (`_gitLabNotice` becomes the public `tokenExpiryNotice`)

**Interfaces:**
- Produces:
  - In `sync/git_host/token_expiry.dart`: `DateTime? parseTokenExpiry(Object? value)` (today's `GitLabSettings.parseExpiry` body) and `String formatTokenDate(DateTime date)` (today's `formatDate` body).
  - In `views/vault_kinds.dart`: `VaultNotice? tokenExpiryNotice(Vault vault, DateTime now)`, today's `_gitLabNotice`, which reads `settings['token_expires_at']` and calls the two functions above. `gitLabVaultKind.notice` points at it.
  - The notice stays in `views/` rather than `git_host/`, because `VaultNotice` is a view type. This deviates from the spec's proposed home, which the spec leaves to the builder.

- [ ] **Step 1: Write the failing test** in `token_expiry_test.dart`: `parseTokenExpiry('2026-12-31') == DateTime(2026, 12, 31)`, `parseTokenExpiry(null)` and `parseTokenExpiry(42)` are null, `formatTokenDate(DateTime(2027, 1, 5)) == '2027-01-05'`.
- [ ] **Step 2:** Run `flutter test test/sync/git_host/token_expiry_test.dart`. Expected: FAIL, because the file does not exist.
- [ ] **Step 3:** Create `token_expiry.dart`, make the GitLab statics forward to it, and rename `_gitLabNotice` to `tokenExpiryNotice`.
- [ ] **Step 4:** Run `flutter analyze` and `flutter test`. Expected: `No issues found!`, all tests pass, and `test/vault_list_view_test.dart` is unchanged.
- [ ] **Step 5:** Commit `refactor: share the token-expiry notice between providers`.

### Task 2: `GitHubSettings`

**Files:**
- Create: `lib/src/sync/github/github_settings.dart`, `test/sync/github/github_settings_test.dart`

**Interfaces:**
- Consumes: `parseTokenExpiry`, `formatTokenDate` (Task 1).
- Produces:

```dart
class GitHubSettings {
  static const kind = 'github';
  static const secretName = 'token';
  final String owner, repo, branch, folder;
  final int repoId;
  final DateTime? tokenExpiresAt;
  const GitHubSettings({required this.owner, required this.repo, required this.repoId,
      required this.branch, this.folder = '', this.tokenExpiresAt});
  factory GitHubSettings.fromSettings(Map<String, dynamic> settings);
  Map<String, dynamic> toSettings();
  GitHubSettings withTokenExpiry(DateTime? expiresAt); // replaces, so null clears it
  String get fullName; // owner/repo
  String get locationLine;
  String pathOf(String name);
  static String normalizeFolder(String raw); // Gitea's rule, copied
  static Uri tokenFormUrl(DateTime now);
  static DateTime? parseExpiryHeader(String? value, {Duration? utcOffset});
}
```

- `withTokenExpiry` exists because a replacement token without expiry must clear the stored date. A null-coalescing `copyWith` could not do that.
- `parseExpiryHeader('2027-01-09 23:00:00 UTC')` parses the timestamp as UTC. It then shifts it by `utcOffset` when given (tests), or calls `toLocal()` (production), and returns the date only. A value that does not parse returns null.

- [ ] **Step 1: Write the failing tests:**
  - `round-trips through the settings map`: `repo_id` is read from an `int` or a `String`, `token_expires_at` is written as `'2027-01-10'` and is absent when null.
  - `withTokenExpiry replaces and clears`.
  - `location line with and without folder`: `GitHub · alice/budget/money` and `GitHub · alice/budget`.
  - `normalizeFolder trims slashes and spaces`: `' /money/ '` becomes `'money'`.
  - `tokenFormUrl pre-fills the token form`: for `DateTime(2026, 12, 11, 21, 5, 33)`, the query has `name == 'FlatPlan 2026-12-11 21:05:33'`, `description == 'FlatPlan budget sync'`, `expires_in == '366'` and `contents == 'write'`; the path is `/settings/personal-access-tokens/new`; the name is at most 40 characters.
  - `parseExpiryHeader gives the local date` (Review Focus 4): `'2027-01-09 23:00:00 UTC'` gives `DateTime(2027, 1, 10)` with `utcOffset: Duration(hours: 1)` and `DateTime(2027, 1, 9)` with `Duration(hours: -5)`; null and `'soon'` give null.
- [ ] **Step 2:** Run `flutter test test/sync/github/github_settings_test.dart`. Expected: FAIL, because the file does not exist.
- [ ] **Step 3:** Implement `GitHubSettings`.
- [ ] **Step 4:** Run the test. Expected: PASS.
- [ ] **Step 5:** Commit `feat(sync): add GitHub vault settings`.

### Task 3: `GitHubApi` and the scripted `FakeGitHub`

**Files:**
- Create: `lib/src/sync/github/github_api.dart`, `test/sync/github/fake_github.dart`, `test/sync/github/github_api_test.dart`

**Interfaces:**
- Consumes: `RemoteUnreachable`, `RemoteAuthRejected`, `RemoteNeedsAttention` (`remote_store.dart`); `GitHubSettings.parseExpiryHeader` (Task 2).
- Produces:

```dart
class GitHubApiException implements Exception { final int status; final String message; }
class RepositoryMoved extends GitHubApiException { final String? location; } // any 3xx
class RepositoryChanged extends GitHubApiException implements RemoteNeedsAttention {} // Task 4
class RepositoryArchived extends GitHubApiException implements RemoteNeedsAttention {} // Task 4
class GitHubRepo { final int id; final String name, fullName, defaultBranch;
  final bool isPrivate, archived, canPush; String get owner;
  factory GitHubRepo.fromJson(Map<String, dynamic> json); } // canPush = permissions.push
class TreeEntry { final String name, mode, type, sha;
  bool get isFile => type == 'blob' && (mode == '100644' || mode == '100755'); }
class FolderTree { final List<TreeEntry> entries; final bool truncated; }
class RepoFile { final String content, sha; }
class TreeChange { const TreeChange.put(String path, String content); const TreeChange.delete(String path);
  Map<String, dynamic> toJson(); } // put: {path, mode: '100644', type: 'blob', content}; delete: same with sha: null
enum WriteAccess { granted, denied, unknown }

class GitHubApi {
  static const apiRoot = 'https://api.github.com';
  GitHubApi({required http.Client client, required String token, String baseUrl = apiRoot,
      Duration timeout = const Duration(seconds: 30)});
  DateTime? get tokenExpiresAt; // from the latest successful answer's expiry header
  List<String>? get oauthScopes; // X-OAuth-Scopes of the latest answer; null when absent
  Future<List<GitHubRepo>> listRepos();
  Future<GitHubRepo> repo(String owner, String repo);
  Future<GitHubRepo> repoById(int id);
  Future<List<String>> branches(String owner, String repo);
  Future<String?> head(String owner, String repo, String branch); // null: empty repository (409)
  Future<FolderTree> folderTree(String owner, String repo, String commit, String folder);
  Future<RepoFile> readFile(String owner, String repo, String ref, String path);
  Future<String> createTree(String owner, String repo, String baseCommit, List<TreeChange> changes);
  Future<String> createCommit(String owner, String repo, String message, String tree, String parent);
  Future<void> moveBranch(String owner, String repo, String branch, String commit);
  Future<String> createFile(String owner, String repo, String branch, String path, String message, String content);
  Future<WriteAccess> probeWriteAccess(String owner, String repo);
}
```

- The class names repeat `gitea_api.dart`'s. No production file imports both; a test that needs both imports one with a prefix.
- **Request details** (spec section 3):
  - `listRepos` sends `visibility=private&per_page=100&sort=pushed`. It follows `Link: <url>; rel="next"` for at most 10 pages and drops `archived`. `branches` pages the same way with `per_page=100`.
  - `head` returns `object.sha`. A 409 returns null; a 404 throws `GitHubApiException(404)`.
  - `folderTree` calls `git/trees/{commit}:{folder}`, or `git/trees/{commit}` for an empty folder. A 422 throws `GitHubApiException(422, "'<folder>' is a file, not a folder.")`; a 404 is thrown as is.
  - `readFile` strips whitespace from the base64. When `encoding == 'none'`, it reads `git/blobs/{sha}` instead.
  - `createFile` sends `{message, content: base64(utf8), branch}` and returns `commit.sha`.
  - `probeWriteAccess` POSTs `git/blobs` with `{content: '', encoding: 'utf-8'}`. 201 is `granted`, 403 is `denied`, and any other `GitHubApiException` (409 included) is `unknown`. Auth and unreachable failures propagate.
- **Error mapping:**
  - Socket error, `HandshakeException`, timeout, 502, 503 and 504 → `RemoteUnreachable`.
  - 429, a 403 with `X-RateLimit-Remaining: 0`, and a 403 whose message contains `rate limit` (any case) → `RemoteUnreachable('GitHub asked FlatPlan to slow down; will retry later.')`.
  - Any 3xx → `RepositoryMoved` with `Location` resolved against the request.
  - 401 → `RemoteAuthRejected('GitHub rejected the token. Replace it in the vault settings.')`.
  - Any other non-2xx → `GitHubApiException(status, message ?? 'HTTP <status>')`.
  - A 2xx that does not parse → `GitHubApiException(status, 'Unexpected answer from GitHub: <detail>')`.
- **`FakeGitHub`** (test support): an in-memory github.com behind a `MockClient`, reproducing the spec appendix.
  - **Fields:**
    - `static const baseUrl = 'https://api.github.test'`, which the tests pass to `GitHubApi`
    - `owner`, `repo`, `repoId`, `defaultBranch`, `isPrivate`, `archived`, `canPush`
    - `validToken`, `readOnlyToken` (writes answer 403 `Resource not accessible by personal access token`), `classicScopes` (when set, sent as `X-OAuth-Scopes`), `tokenExpiration` (when set, sent as `GitHub-Authentication-Token-Expiration`)
    - commits: id → `{tree: Map<path, content>, parent}`, and `refs`: branch → commit id. No refs means an empty repository.
    - `renamedTo` and `recreatedId`, `otherRepos` (each with `private`), `truncateTrees`
    - `failWith` (method + path prefix → status and message), `throwOnRequest` (method + path prefix → exception)
    - `beforeMoveBranch` and `beforeCreateFile` callbacks, to simulate another device
    - `calls` (`METHOD path?query`), `commitMessages`, and the `head(branch)` and `fileOn(branch, path)` helpers
  - **Answers:**
    - An empty repository answers 409 `Git Repository is empty.` to ref, blob and tree requests, 404 `This repository is empty.` to contents, and `[]` to branches.
    - Moving a branch whose head is not the new commit's parent answers 422 `Update is not a fast forward`; a missing ref answers 422 `Reference does not exist`.
    - A tree that deletes a missing path answers 422 `GitRPC::BadObjectState`.
    - `createFile` on an existing path answers 422 `Invalid request.\n\n"sha" wasn't supplied.`.
    - An archived repository answers every write with 404 `Not Found`.
    - Renamed old paths answer 301 to GET and 307 otherwise, with `Location: <baseUrl>/repositories/<id>/<rest>`.
    - A tree at a commit whose tree is empty answers 404 for every path, root included.
    - Blob SHAs are `gitBlobSha` of the content.

- [ ] **Step 1: Write the failing tests** in `github_api_test.dart`. Names and key assertions:
  - `sends the four GitHub headers`: exact values from the Global Constraints.
  - `does not follow redirects`: the captured `request.followRedirects` is false.
  - `encodes each path segment and keeps the slashes`: `мой бюджет/a b.yaml` and `git/trees/<sha>:finance/budget`.
  - `branch names keep their slashes` (Review Focus 3): `head('alice', 'budget', 'budget/sync')` requests `/repos/alice/budget/git/ref/heads/budget/sync`; `moveBranch` requests `.../git/refs/heads/budget/sync`.
  - `listRepos asks for private repositories and follows Link pages`: 230 repositories over 3 pages; archived ones are dropped; a server that always sends `next` stops after 10 pages.
  - `head is null on an empty repository and throws 404 for a missing branch`.
  - `folderTree lists entries and the root, and reports truncation`; a 422 gives the folder-is-a-file message.
  - `readFile decodes base64 with line breaks and multi-byte UTF-8`: content `'note: Café – 5 €\n'`. `readFile falls back to the blob API for encoding none`.
  - `createTree sends puts and deletes`: the body is `{base_tree: <commit>, tree: [{path, mode: '100644', type: 'blob', content}, {path, mode: '100644', type: 'blob', sha: null}]}`. `createTree refuses an empty list without a request`: `throwsArgumentError`, and `calls` is empty.
  - `moveBranch always sends force false`.
  - `probeWriteAccess maps 201, 403 and 409`.
  - `reads the token expiry and scopes from the headers`: `tokenExpiresAt` set after a call that carries the header and null after one that does not; `oauthScopes == ['repo', 'gist']` from `repo, gist`.
  - `maps every status`: one case each, including the three rate-limit forms and a 10 ms timeout; `RepositoryMoved.location == 'https://api.github.test/repositories/7/contents/budget'`; a malformed 2xx gives a message starting `Unexpected answer from GitHub`.
- [ ] **Step 2:** Run `flutter test test/sync/github/github_api_test.dart`. Expected: FAIL, because `github_api.dart` does not exist.
- [ ] **Step 3:** Implement `GitHubApi`, following `GiteaApi._send`'s structure (one deadline, the same exception families), with the request details above.
- [ ] **Step 4:** Run the test. Expected: PASS.
- [ ] **Step 5:** Commit `feat(sync): add the GitHub API client`.

### Task 4: `GitHubRemoteStore` and registration

**Files:**
- Create: `lib/src/sync/github/github_remote_store.dart`, `lib/src/sync/github/github_provider.dart`, `test/sync/github/github_remote_store_test.dart`, `test/sync/github/github_provider_test.dart`, `test/sync/github/github_engine_test.dart`
- Modify: `lib/src/providers/open_vault_provider.dart` (call `registerGitHubProvider(registry)`), `test/open_vault_provider_test.dart`

**Interfaces:**
- Consumes: Tasks 2 and 3, `gitBlobSha`.
- Produces:
  - `class GitHubRemoteStore implements RemoteStore { GitHubRemoteStore({required GitHubApi api, required GitHubSettings settings}); static String commitMessage(int count); }`
  - In `github_provider.dart`:
    - `GitHubApi gitHubApiFor({required String token, http.Client? client})`. Without `client`, it uses a plain `http.Client()`; there is no pinned certificate.
    - `Future<RemoteStore> gitHubStoreFactory(RemoteVaultLocation location, Map<String, String> secrets)`, which throws `StateError('The GitHub vault has no token in secure storage.')` when the token is missing and makes no request.
    - `void registerGitHubProvider(RemoteStoreRegistry registry)`
- **Behaviour:** the spec's section 4, in its order.
  - **Snapshot:** identity check (`RepositoryChanged` 301, 404 or 409, with the exact texts), then `head`, then `folderTree`. The archived flag is kept for `writeBatch`.
  - **`writeBatch`:**
    - An archived repository throws `RepositoryArchived`.
    - Stale names throw `RemoteConflict` before any write.
    - Identical puts are dropped.
    - With nothing left, it returns without a request.
    - In an empty repository, it sends one `createFile` for the first remaining put by name. It returns if that was all; otherwise it throws `RemoteConflict` with the remaining names. A 422 there is `RemoteConflict` with every name of the batch.
    - Otherwise: `createTree`, `createCommit`, `moveBranch`.
  - **Refusals at the move:** 422 `not a fast forward` → `RemoteConflict` with every name of the batch; 422 `Reference does not exist` → the branch-missing `GitHubApiException(404)`; 403, or a 422 containing `protected` (any case) → the push-refused `GitHubApiException(403)`.

- [ ] **Step 1: Write the failing tests** in `github_remote_store_test.dart`, over `FakeGitHub`:
  - `listTree keeps only regular files`: a `100755` file is kept; a symlink, a folder and a submodule are dropped.
  - `an empty repository lists as empty`; `a missing folder lists as empty`; `a commit with an empty tree lists as empty`.
  - `a missing branch is an error, never empty`; `a folder that is a file is an error`; `a truncated tree is an error`.
  - `the identity check`:
    - a 301 gives `alice/budget was renamed to alice/money. Create a new vault for it.`, and `has moved` when `repoById` fails
    - a different `id` gives the different-repository text
    - a 404 gives the repository-missing text
    - each is a `RemoteNeedsAttention`, and `listTree` never returns `{}` for them
  - `the five stale cases send nothing`: the `calls` list has no POST, PUT or PATCH.
  - `identical puts are dropped and nothing is sent when nothing remains`.
  - `a push is one tree, one commit and one branch move on the listed head`: one commit with the message `FlatPlan sync: 2 files`, a parent equal to the old head, and the moved branch.
  - `returned versions equal gitBlobSha`.
  - `a single-file first push into an empty repository is one createFile`.
  - `a larger first push stops after createFile with a conflict for the rest`: no tree is created, and the `RemoteConflict` names are the remaining puts.
  - `createFile refused with 422 is a conflict for the whole batch`.
  - `a moved head at the branch move is a conflict for the whole batch`: `beforeMoveBranch` makes another commit; the branch keeps it.
  - `a missing branch at the move` and `a refused push` (403, and a 422 `Protected branch update failed`) give the exact texts.
  - `an archived repository refuses before any write`.
  - `a push cut off before the branch move leaves the branch as it was` (Review Focus 5): `throwOnRequest` on `PATCH .../git/refs/` → `RemoteUnreachable`, the head is unchanged; with the failure cleared, the same `writeBatch` succeeds and the branch is exactly one commit ahead.
- [ ] **Step 2: Write the failing tests** in `github_engine_test.dart`, the scenarios of `gitea_engine_test.dart` over `FakeGitHub`, plus:
  - `a three-file first push into an empty repository completes in two commits`
  - `an interrupted first push completes on the next sync without a conflict copy`
  - `another device initialising the repository first keeps its files`: `beforeCreateFile` commits a file with a different name and a shared name; after sync, both devices' versions survive under newest-wins and `.conflict-` rules.
- [ ] **Step 3:** Add `registry opens GitHub vaults` to `open_vault_provider_test.dart` and `the factory makes no request and needs the token` to `github_provider_test.dart`.
- [ ] **Step 4:** Run `flutter test test/sync/github test/open_vault_provider_test.dart`. Expected: FAIL.
- [ ] **Step 5:** Implement the store, the provider file and the registration.
- [ ] **Step 6:** Run `flutter analyze` and `flutter test`. Expected: `No issues found!`, all tests pass.
- [ ] **Step 7:** Commit `feat(sync): add the GitHub remote store`.

### Task 5: `GitHubConnectController`

**Files:**
- Create: `lib/src/providers/github_connect_controller.dart` (+ generated `.g.dart`), `test/github_connect_controller_test.dart`

**Interfaces:**
- Consumes: Tasks 2–4, `ConnectStep`, `FolderCheck` (`remote_connect.dart`).
- Produces:

```dart
typedef GitHubApiFactory = GitHubApi Function({required String token});
@Riverpod(keepAlive: true) GitHubApiFactory gitHubApiFactory(Ref ref); // gitHubApiFor(token: token)

class GitHubConnectController extends ChangeNotifier {
  GitHubConnectController({required GitHubApiFactory apiFactory, GitHubSettings? existing});
  ConnectStep step;            // starts at ConnectStep.token; ConnectStep.server is never used
  String? connectError;
  String? token;               // verified, trimmed
  DateTime? tokenExpiresAt;
  List<GitHubRepo> repos;      // listRepos result
  List<GitHubRepo> visibleRepos; // after filter()
  String? listHint;            // public hint or empty-list hint
  GitHubRepo? repo;
  List<String> branches;
  String? branch;
  bool branchIsNew;
  String folder;               // 'budget'
  FolderCheck? folderCheck;
  String? suggestedName;
  bool get busy;
  bool get canSave;
  Future<void> connect(String candidate);
  Future<void> filter(String query);
  Future<void> selectRepo(GitHubRepo chosen);
  void back();
  void selectBranch(String name);
  void updateFolder(String raw);
  Future<void> setFolder(String raw);
  Future<void> verifyReplacementToken(String candidate); // for the edit form
  GitHubSettings toSettings();
}
```

- The flow, the stale-answer guards (`_selectSeq`, `_folderSeq`, the 300 ms debounce on the `owner/repo` lookup) and `_run` follow `GiteaConnectController`. `connect`, `selectRepo` and `setFolder` behave as the spec's section 5 says.
- `filter` matches `name` and `fullName` case-insensitively. Before matching, a query is reduced to `owner/repo` when it looks like one: strip `https://`, `http://`, `github.com/`, a trailing `/` and a trailing `.git`. When nothing in the list matches, it looks the repository up with `repo(owner, repo)`.
- `verifyReplacementToken` connects with the candidate. It then calls `repo(owner, repo)` and checks that `id` equals the stored `repoId` (otherwise the different-repository text), then runs the write probe. On success it sets `token` and `tokenExpiresAt`.

- [ ] **Step 1: Write the failing tests** over `FakeGitHub`:
  - `happy path`: connect, then the step is `project` and `repos` lists the private repository; selecting it gives the step `target`, branch `main`, `suggestedName == 'budget'`; `toSettings()` carries `repoId` and the folder.
  - `connect trims the pasted token` (Review Focus 1): `connect('  tok \n')` sends `Bearer tok`, and `token == 'tok'`.
  - `an empty token asks for one`, `401`, `unreachable`, `a classic token without repo`: the exact texts.
  - `records the token expiry`, and leaves it null without the header.
  - `an empty private list shows the empty-list hint`; a non-empty one shows the public hint.
  - `filter narrows by name`, and `a pasted owner/repo outside the list resolves`: a public repository from `otherRepos`.
  - `a pasted GitHub URL or clone address resolves` (Review Focus 2): `https://github.com/alice/budget`, `github.com/alice/budget/` and `alice/budget.git` each end with `visibleRepos.single.fullName == 'alice/budget'`.
  - `an archived repository is refused` and `a repository without push permission is refused`: the exact texts.
  - `a read-only token is caught by the write probe`: the read-only text, and the step stays `project`.
  - `an empty repository proceeds with the default branch to create`: the probe answers 409, `branchIsNew` is true, and `folderCheck.kind == FolderCheckKind.newRepository`.
  - `each folder-check outcome`: period files with first and last, empty, missing, and an error message.
  - `a slow answer for an earlier pick never replaces the current one`.
  - `verifyReplacementToken accepts a token for the same repository and updates the expiry`; `it refuses a token whose repository id differs`.
- [ ] **Step 2:** Run `flutter test test/github_connect_controller_test.dart`. Expected: FAIL.
- [ ] **Step 3:** Implement the controller and provider. Run `dart run build_runner build --delete-conflicting-outputs`.
- [ ] **Step 4:** Run `flutter analyze` and `flutter test`. Expected: `No issues found!`, all tests pass.
- [ ] **Step 5:** Commit `feat: add the GitHub connect flow`.

### Task 6: `GitHubVaultForm` and the vault kind

**Files:**
- Create: `lib/src/views/github_vault_form.dart`, `lib/src/providers/link_opener.dart` (+ `.g.dart`), `test/github_vault_form_test.dart`
- Modify: `lib/src/views/vault_kinds.dart`, `test/vault_list_view_test.dart`

**Interfaces:**
- Consumes: Task 5, `tokenExpiryNotice` (Task 1), `TokenField`, `DoneLine`, `ErrorLine`, `FolderStatus` (`remote_vault_form_parts.dart`).
- Produces:
  - `typedef LinkOpener = Future<bool> Function(Uri url);` and `@Riverpod(keepAlive: true) LinkOpener linkOpener(Ref ref)`, which defaults to `launchUrl(url, mode: LaunchMode.externalApplication)`. Tests override it.
  - `class GitHubVaultForm extends HookConsumerWidget { const GitHubVaultForm({super.key, this.existing}); final Vault? existing; }`
  - `const gitHubVaultKind = VaultKindDescriptor(kind: 'github', label: 'GitHub', icon: Icons.hub_rounded, locationLine: …, buildForm: …, notice: tokenExpiryNotice)`, appended to `vaultKinds`. The icon is a builder's choice; it only has to differ from `folder_rounded`, `cloud_rounded` and `dns_rounded`.
- The layout is the spec's sketch. Keys: `github-token`, `github-create-token`, `github-search`, `github-branch`, `github-folder`, `github-name`. The token button opens `GitHubSettings.tokenFormUrl(DateTime.now())`. The save and edit logic is `GiteaVaultForm`'s: token first, then the registry entry. Editing saves `existingSettings!.withTokenExpiry(controller.tokenExpiresAt)` after a replaced token. There is no trust dialog.

- [ ] **Step 1: Write the failing widget tests:**
  - `the kind chooser lists GitHub`: `vaultKinds.map((k) => k.kind)` is `['local', 'gitlab', 'gitea', 'github']`.
  - `the token button opens the pre-filled form`: the overridden opener receives a URI with `contents=write` and `expires_in=366`.
  - `the steps reveal in order`: repository field after connect, branch and folder after the pick.
  - `creating a vault saves the token and the settings`: the secret is written, and the registry entry has kind `github`, `repo_id` and `token_expires_at`.
  - `the edit form shows the location read-only and replaces the token`: the edit hint is visible, and a replaced token without expiry removes `token_expires_at`.
  - `the location line`: `GitHub · alice/budget/budget`.
  - In `vault_list_view_test.dart`: `the GitHub kind reports the token expiry as a notice`, with the GitLab cases' dates.
- [ ] **Step 2:** Run `flutter test test/github_vault_form_test.dart test/vault_list_view_test.dart`. Expected: FAIL.
- [ ] **Step 3:** Implement the opener provider, the form and the kind. Run `build_runner`.
- [ ] **Step 4:** Run `flutter analyze` and `flutter test`. Expected: `No issues found!`, all tests pass.
- [ ] **Step 5:** Commit `feat: add the GitHub vault form`.

### Task 7: GitHub integration harness, store contract and engine

**Files:**
- Create: `test/integration/support/github.dart`, `test/integration/support/github_admin.dart`, `test/integration/github_store_test.dart`
- Modify: `tool/integration/run.sh`, `test/integration/support/store_contract.dart`, `test/integration/engine_e2e_test.dart`

**Interfaces:**
- Produces, in `support/github.dart`:

```dart
class GitHubIntegration {
  static const environmentVariable = 'FLATPLAN_GITHUB_ENV';
  final String owner, repo, token, readOnlyToken;
  final String? adminToken;
  static GitHubIntegration? load(); // null when the variable is unset or the file is missing
}
String? gitHubSkipReason(GitHubIntegration? it); // 'GitHub is not configured. Run tool/integration/run.sh github.'
String? gitHubAdminSkipReason(GitHubIntegration? it);
// adds: 'Needs FLATPLAN_GITHUB_ADMIN_TOKEN, a classic token with repo and delete_repo.'
```

- Produces, in `support/github_admin.dart`:

```dart
class GitHubAdmin {
  GitHubAdmin(GitHubIntegration it);
  Future<String> createEmptyBranch(); // it-<random> on a parentless commit of tree 4b825dc642cb6eb9a060e54bf8d69288fbee4904
  Future<void> deleteBranch(String branch);
  Future<void> putFile(String branch, String path, String content); // one commit, via the contents API
  Future<String?> headCommit(String branch);
  GitHubRemoteStore store({required String branch, String folder = 'budget', String? token});
  // with the admin token only:
  Future<GitHubRepo> createRepo(); // private, empty, it-<random>, POST /user/repos
  Future<void> deleteRepo(String name);
  Future<void> renameRepo(String name, String newName);
  GitHubRemoteStore storeOn(GitHubRepo repo, {String folder = 'budget', String branch = 'main'});
  void close();
}
```

- **`run.sh`:**
  - New target `github`. It is in neither `DEFAULT_TARGETS` nor `all`, and the usage text says so.
  - The env file is `${FLATPLAN_GITHUB_ENV:-$HOME/.config/flatplan/integration-github.env}`. The script fails with its path when the file is missing, and with the key's name when `FLATPLAN_GITHUB_REPO`, `FLATPLAN_GITHUB_TOKEN` or `FLATPLAN_GITHUB_READONLY_TOKEN` is missing. It checks with `grep -q '^KEY='` and never prints a value.
  - When `github` is the only target, the script skips Docker entirely: prerequisites, certificate, compose, provisioning, `servers.json` and stopping.
  - `run_tests` passes `FLATPLAN_GITHUB_ENV=<path>` when `github` was chosen.
- **`StoreHarness`** gains `final bool startsWithoutCommits` (default `true`). `a new empty repository lists as empty` asserts `head()` is null only when it is true. Gitea and GitLab harnesses do not pass it. The test bodies keep checking what they check today.

- [ ] **Step 1:** Write `support/github.dart` and `support/github_admin.dart`, and parameterise `StoreHarness`. Run `flutter test test/integration`. Expected: the Gitea and GitLab groups are skipped as before, and nothing fails.
- [ ] **Step 2:** Write `github_store_test.dart`:
  - `runStoreContract('github', …)` on a new empty branch per test, with `startsWithoutCommits: false`. `storeFor` maps `branch: 'main'` to the test branch; `putRemote` writes to the test branch. Teardown deletes the branch.
  - `runStoreContract('github fresh repository', …)` with `createRepo` and `storeOn`, skipped by `gitHubAdminSkipReason`. Teardown deletes the repository.
  - `the server refuses a push built on a moved head`: an API subclass whose `head` returns a head captured before `putFile` moved the branch. `writeBatch` throws `RemoteConflict`, and the head stays at `putFile`'s commit.
- [ ] **Step 3:** In `engine_e2e_test.dart`, add a `github` group whose `newRepository` creates an empty branch and returns `() => admin.store(branch: branch)`, deleting the branch at teardown.
- [ ] **Step 4:** Extend `run.sh`, then run `tool/integration/run.sh github`. Expected: the GitHub store contract and engine tests pass, and `github fresh repository` is skipped with its reason (there is no admin token yet). Then run `tool/integration/run.sh gitea`. Expected: unchanged results.
- [ ] **Step 5:** Commit `test(integration): run the GitHub store and engine against github.com`.

### Task 8: Connect flow and identity on github.com

**Files:**
- Create: `test/integration/github_connect_test.dart`, `test/integration/github_identity_test.dart`

**Interfaces:**
- Consumes: Task 7's support, Task 5's controller built with `gitHubApiFor`.

- [ ] **Step 1: Write `github_connect_test.dart`:**
  - `connect lists the probe repository and reads the expiry`: the step is `project`, `repos` contains `<owner>/<repo>`, `tokenExpiresAt` is not null.
  - `a pasted owner/repo resolves`.
  - `the read-only token is caught by the write probe`: the read-only text.
  - `a bad token is rejected`: the 401 text, with token `github_pat_` followed by 82 `x`.
  - `the folder check counts period files on a test branch`: two files written with `putFile`, then `FolderCheckKind.periodFiles` with count 2, after `selectBranch(testBranch)`.
- [ ] **Step 2: Write `github_identity_test.dart`**, skipped by `gitHubAdminSkipReason`:
  - `a renamed repository is an error naming the new path`: `listTree` and `writeBatch` throw `RepositoryChanged` containing `was renamed to <owner>/<new>`.
  - `the mirror survives a sync against a renamed repository`: a `SyncDevice` with files, rename, sync → `SyncFailure`, and the mirror files are unchanged.
- [ ] **Step 3:** Run `tool/integration/run.sh github`. Expected: the connect tests pass and the identity tests are skipped with their reason.
- [ ] **Step 4:** Ask the user once whether to add an admin token for the skipped groups. For example, they run `gh auth refresh -h github.com -s delete_repo` and put the token in the env file as `FLATPLAN_GITHUB_ADMIN_TOKEN`; the token is never shown in chat. If they add it, run the target again. Expected: everything passes, and no `it-…` repository is left on the account (`gh repo list --json name -q '.[].name' | grep '^it-'` prints nothing). If they decline, record the skip in the PR description.
- [ ] **Step 5:** Commit `test(integration): check the GitHub connect flow and repository identity on github.com`.

### Task 9: Documentation, a hands-on check, and the PR

**Files:**
- Modify: `AGENTS.md`, `doc/05_implementation_plan.md`, `doc/01_storage_models.md`, `doc/02_architecture.md`, `README.md`, `PRIVACY.md`, `CHANGELOG.md`, `tool/integration/README.md`, `docs/superpowers/specs/2026-12-11-github-vault-provider-design.md` (status line)

- [ ] **Step 1:** Update the docs as the spec's section 9 lists:
  - `CHANGELOG.md` `[Unreleased]` → Added: `GitHub vaults: keep a vault in a folder of a github.com repository, with a fine-grained token the app helps you create.`
  - `doc/05`: GitHub as `7.3 (completed)`, with candidates renumbered.
  - The spec's status becomes `implemented (Phase 7.3)`.
  - `tool/integration/README.md`: the `github` target, the env file and its keys, the optional admin token, and the pre-filled token form links.
- [ ] **Step 2:** Run `flutter analyze` and `flutter test`. Expected: `No issues found!`, all tests pass.
- [ ] **Step 3:** Hands-on check with the `run` skill. Launch the Linux desktop app and create a GitHub vault with `FLATPLAN_GITHUB_TOKEN` on a new test branch, folder `budget`. Create the next period and confirm that the file appears on GitHub in one commit. Delete the test branch afterwards. Report what was seen; if the app cannot be driven here, say so.
- [ ] **Step 4:** Commit `docs: document GitHub vaults`. Push `feat/github-vault-provider` and open the PR against `main` with the title `feat: add GitHub vault provider`. The description gives the summary, the test results, which integration groups ran or were skipped, and ends with `🤖 Generated with [Claude Code](https://claude.com/claude-code)`.
