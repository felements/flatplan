# Gitea / Forgejo Vault Provider Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add a "Gitea / Forgejo" remote vault kind. It syncs a vault folder through the Gitea REST API, as one atomic commit per push, with pinned self-signed certificates. It is verified by unit tests and by a local Docker integration suite against real Gitea, Forgejo and GitLab servers.

**Architecture:** First, the provider-neutral GitLab plumbing moves to shared places, changing only imports: blob hashing, the pinned HTTP client, `CertificateRejected`, the connect-step model and the generic form widgets. Then `lib/src/sync/gitea/` adds settings, an API client, a `RemoteStore` and registration, and a `GiteaConnectController` and `GiteaVaultForm` mirror the GitLab connect flow. `tool/integration/run.sh` starts Docker servers over HTTPS with a self-signed certificate and runs `test/integration/` against them.

**Tech Stack:** Flutter / Dart, `package:http` (`MockClient` in unit tests), `hooks_riverpod` + `riverpod_generator`, `flutter_hooks`, Docker Compose, bash, openssl.

**Spec:** `docs/superpowers/specs/2026-12-09-gitea-forgejo-vault-provider-design.md`. Read it before any task. Its appendix lists the server behaviour verified on live servers, which the fakes must reproduce.

## Global Constraints

- Vault kind `gitea`, label `Gitea / Forgejo`, secret name `token`. Settings keys: `base_url`, `owner`, `repo`, `repo_id`, `branch`, `folder`, `cert_fingerprint` (absent when null).
- The token needs only the `write:repository` scope. Never call `/user` or `/user/repos`: they need `read:user`.
- Every Gitea request:
  - sends `Authorization: token <token>` and `Accept: application/json`
  - sets `followRedirects = false`
  - runs under one 30-second deadline for the whole exchange
  - lives under `<base_url>/api/v1`
- Never send a commit request with an empty `files` list: both servers create an empty commit. `GiteaApi.changeFiles` throws `ArgumentError` on an empty list.
- In the Gitea API, path segments are encoded one at a time (`Uri.encodeComponent` per segment) and the slashes stay literal.
- GitLab behaviour is unchanged. In Tasks 1–2, GitLab source and GitLab tests change only their imports and the renamed or now-public symbols. No GitLab logic line changes.
- Integration tests use `test()`, never `testWidgets()`. The widget test binding replaces `HttpClient` with one that answers 400 to everything.
- Pinned images: `gitea/gitea:28.4.0`, `codeberg.org/forgejo/forgejo:16.0.7`, `gitea/gitea:1.20`, `codeberg.org/forgejo/forgejo:1.20`. GitLab CE's tag is pinned in Task 11.
- Each task ends with `flutter analyze` reporting `No issues found!` and a green `flutter test`. Commits are conventional and end with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- After editing a `@Riverpod` declaration, run `dart run build_runner build --delete-conflicting-outputs`.
- Exact user-facing copy. Placeholders are in angle brackets.

| Where | Text |
|---|---|
| kind label | `Gitea / Forgejo` |
| 401 during sync | `The server rejected the token. Replace it in the vault settings.` |
| 401 at connect | `The server rejected this token. Check it and try again.` |
| no address | `Enter the server address first.` |
| no API | `No Gitea or Forgejo API found at <base_url>. Check the address.` |
| redirect at connect | `The server redirects to <target>. Use that address instead.` |
| old server | `This server runs version <v>; FlatPlan needs Gitea or Forgejo 1.<min> or newer.` |
| no push permission | `You can read this repository but not push to it.` |
| read-only token | `This token can read but not write. Create a token with Repository: Read and Write.` |
| renamed | `<owner>/<repo> was renamed to <new>. Create a new vault for it.` |
| renamed, new name unknown | `<owner>/<repo> has moved. Create a new vault for it.` |
| different repository | `<owner>/<repo> is no longer the repository this vault was created with. Create a new vault.` |
| repository missing | `Repository <owner>/<repo> was not found. It may have been renamed or deleted.` |
| branch missing | `Branch '<branch>' was not found in <owner>/<repo>.` |
| push refused | `The server refused the push to '<branch>': <message>. Check that the token has write:repository and the branch is not protected.` |
| folder is a file | `'<folder>' is a file, not a folder.` |
| malformed answer | `Unexpected answer from the server: <detail>` |
| commit message | `FlatPlan sync: 1 file` / `FlatPlan sync: <n> files` |
| connected | `Connected to <Gitea 28.4.0 \| Forgejo 16.0.7>` |
| search hint | `Type to search, or paste owner/repo` |
| public hint | `Public repository? Type its name or paste owner/repo.` |
| new branch helper | `Will be created on first sync` |
| URL field | label `Server URL`, hint `https://git.example.com`, helper `http:// is allowed for internal servers.` |
| edit hint | `To use a different repository or folder, create a new vault.` |

## Review Focus

Five inputs the spec implies but its tests don't exercise, each pinned by a test in the task that owns the code:

1. **A vault folder with years of history:** 120 period files. `listTree` must return all of them; a truncated listing makes the engine delete mirror files. Today the servers return everything in one answer (checked on 2026-12-09). Tests: Task 5 unit test and Task 9 integration `a 120-file folder lists completely`.
2. **A server address pasted from the browser:** with a trailing slash, with `/api/v1` from the API docs page, or as `http://` that redirects to `https://`. Expected: normalised, or a message naming the address to use. Tests: Task 3 `normalizeBaseUrl` cases and Task 6 `a redirecting address names the target`.
3. **A server under a sub-path** (`https://example.com/git`). Expected: requests go to `/git/api/v1/...`. Test: Task 4 `builds URLs under a path prefix`.
4. **Folder names with spaces or Cyrillic characters** (`мой бюджет`). Expected: these work end to end. Tests: Task 4 per-segment encoding and Task 9 `a folder with a space and non-ASCII name round-trips`.
5. **An intranet server reached by an address its certificate wasn't issued for** (an IP address, or another hostname). Expected: the pin covers it, because the trust offer appears for any rejected certificate. Test: the harness certificate's only SAN is `git.flatplan.invalid`, so every integration connection to `localhost` is a name mismatch. Task 8 `the right pin connects` proves it works.

---

### Task 1: Move the shared sync plumbing out of `gitlab/`

**Files:**
- Move: `lib/src/sync/gitlab/git_blob.dart` → `lib/src/sync/git_host/git_blob.dart` (`git mv`)
- Create: `lib/src/sync/git_host/pinned_client.dart`
- Modify: `lib/src/sync/gitlab/gitlab_http.dart`, `lib/src/sync/gitlab/gitlab_api.dart`, `lib/src/sync/gitlab/gitlab_remote_store.dart`, `lib/src/sync/remote_store.dart`, `lib/src/providers/gitlab_connect_controller.dart`, `lib/src/views/gitlab_vault_form.dart` (imports only)
- Move: `test/sync/gitlab/git_blob_test.dart` → `test/sync/git_host/git_blob_test.dart`
- Modify (imports, and the one rename): `test/sync/gitlab/fake_gitlab.dart`, `test/sync/gitlab/gitlab_remote_store_test.dart`, `test/sync/gitlab/gitlab_http_test.dart`, plus any test that uses `CertificateRejected`

**Interfaces:**
- Produces:
  - `String gitBlobSha(String content)` in `sync/git_host/git_blob.dart`, unchanged.
  - In `sync/git_host/pinned_client.dart`:
    - `String certificateFingerprint(List<int> der)`
    - `class PinnedClient { final http.Client client; CertificateRejected? takeRejected(); void close(); }`
    - `PinnedClient buildPinnedClient({required String host, String? certFingerprint, Duration timeout = const Duration(seconds: 30)})`, the body of today's `buildGitLabClient`.
  - `class CertificateRejected implements RemoteNeedsAttention { final String host, subject, fingerprint; }` in `sync/remote_store.dart`. Same constructor and `toString`.
  - `gitLabApiFor` stays in `gitlab_http.dart` and calls `buildPinnedClient`.

- [ ] **Step 1:** `git mv` both git_blob files. Cut `certificateFingerprint`, `PinnedClient` and the builder from `gitlab_http.dart` into `pinned_client.dart`, renaming the builder to `buildPinnedClient`. Cut `CertificateRejected` from `gitlab_api.dart` into `remote_store.dart`.
- [ ] **Step 2:** Fix the imports. Run `flutter analyze`. Expected: `No issues found!`
- [ ] **Step 3:** Run `flutter test`. Expected: all tests pass, with the same count as before the move.
- [ ] **Step 4:** Run `git diff -M --stat` and `git diff -M -- lib/src/sync/gitlab lib/src/providers/gitlab_connect_controller.dart lib/src/views/gitlab_vault_form.dart`. Expected: only import lines, removed moved declarations, and the `buildGitLabClient` → `buildPinnedClient` call.
- [ ] **Step 5:** Commit `refactor: move provider-neutral sync plumbing out of gitlab/`.

### Task 2: Share the connect-flow model and form parts

**Files:**
- Create: `lib/src/providers/remote_connect.dart`, `lib/src/components/remote_vault_form_parts.dart`, `test/remote_connect_test.dart`
- Modify: `lib/src/providers/gitlab_connect_controller.dart` (remove the moved types and import them), `lib/src/views/gitlab_vault_form.dart` (remove the private widgets and the dialog, use the public ones), `test/gitlab_connect_controller_test.dart` and `test/gitlab_vault_form_test.dart` (imports only)

**Interfaces:**
- Produces, in `providers/remote_connect.dart`:
  - `enum ConnectStep`, `enum FolderCheckKind` and `class FolderCheck`, moved unchanged.
  - New: `factory FolderCheck.fromFileNames(Iterable<String> names)`. It returns `FolderCheck.periodFiles(count, first:, last:)` over the names that end in `.yaml` and do not contain `.conflict-`, with `.yaml` stripped and sorted. When there are none it returns `FolderCheck.empty()`.
- Produces, in `components/remote_vault_form_parts.dart` (the former private widgets, made public with the same rendering):
  - `FolderStatus(FolderCheck check)`
  - `DoneLine(String text)`
  - `ErrorLine(String message)`
  - `TokenField({required TextEditingController controller, required bool busy, required VoidCallback onConnect, required Key fieldKey, required String label})`
  - `Future<bool> showTrustCertificateDialog(BuildContext context, CertificateRejected offer)`
- The GitLab form passes `fieldKey: const Key('gitlab-token')` and `label: 'Personal access token'`. `_TokenHelp` and `_ProjectAvatar` stay in the GitLab form.

- [ ] **Step 1: Write the failing test** in `test/remote_connect_test.dart`

```dart
test('fromFileNames counts period files and skips conflict copies and other files', () {
  final check = FolderCheck.fromFileNames([
    '2026-10-october.yaml', 'README.md', '2026-09-september.yaml',
    '2026-09-september.conflict-2026-10-01-1200.yaml',
  ]);
  expect(check.kind, FolderCheckKind.periodFiles);
  expect(check.count, 2);
  expect(check.first, '2026-09-september');
  expect(check.last, '2026-10-october');
});

test('fromFileNames without period files is empty', () {
  expect(FolderCheck.fromFileNames(['README.md']).kind, FolderCheckKind.empty);
});
```

- [ ] **Step 2:** Run `flutter test test/remote_connect_test.dart`. Expected: FAIL, because `remote_connect.dart` does not exist.
- [ ] **Step 3:** Create `remote_connect.dart` by moving the three types and adding `fromFileNames`. Move the widgets and the dialog into `remote_vault_form_parts.dart`, and point the GitLab controller and form at both files.
- [ ] **Step 4:** Run `flutter analyze` and `flutter test`. Expected: `No issues found!`, all tests pass, and the GitLab widget tests are unchanged apart from imports.
- [ ] **Step 5:** Commit `refactor: share connect-flow state and form parts between providers`.

### Task 3: `GiteaSettings`

**Files:**
- Create: `lib/src/sync/gitea/gitea_settings.dart`, `test/sync/gitea/gitea_settings_test.dart`

**Interfaces:**
- Produces:

```dart
class GiteaSettings {
  static const kind = 'gitea';
  static const secretName = 'token';
  final String baseUrl, owner, repo, branch, folder;
  final int repoId;
  final String? certFingerprint;
  const GiteaSettings({required this.baseUrl, required this.owner, required this.repo,
      required this.repoId, required this.branch, this.folder = '', this.certFingerprint});
  factory GiteaSettings.fromSettings(Map<String, dynamic> settings); // repo_id may be int or numeric string
  Map<String, dynamic> toSettings();
  GiteaSettings copyWith({String? certFingerprint});
  String get host;            // Uri.parse(baseUrl).host
  String get fullName;        // 'owner/repo'
  String get locationLine;    // '<host> · owner/repo[/folder]'
  String pathOf(String name); // 'folder/name', or 'name' at the root
  static String normalizeBaseUrl(String raw);
  static String normalizeFolder(String raw);
}
```

- [ ] **Step 1: Write the failing tests.** Use `s = GiteaSettings(baseUrl: 'https://git.example.lan', owner: 'alice', repo: 'budget', repoId: 42, branch: 'main', folder: 'budget', certFingerprint: 'AB:CD')`.
  - `round-trips through the settings map`:
    - `s.toSettings()` equals `{'base_url': 'https://git.example.lan', 'owner': 'alice', 'repo': 'budget', 'repo_id': 42, 'branch': 'main', 'folder': 'budget', 'cert_fingerprint': 'AB:CD'}`
    - `fromSettings` of that map gives back every field
  - `reads repo_id from a string`: `'42'` gives `42`.
  - `omits cert_fingerprint when null`.
  - `location line with and without a folder`: `'git.example.lan · alice/budget/budget'` and `'git.example.lan · alice/budget'`.
  - `host ignores a path prefix`: `https://example.com/git` gives `example.com`.
  - `pathOf`: `'budget/a.yaml'`, and `'a.yaml'` when the folder is empty.
  - `normalizeBaseUrl`:
    - `' git.example.lan/ '` → `'https://git.example.lan'`
    - `'http://10.0.0.5:3000/'` → `'http://10.0.0.5:3000'`
    - `'https://git.example.lan/api/v1/'` → `'https://git.example.lan'`
    - `'https://example.com/git/'` → `'https://example.com/git'`
  - `normalizeFolder`: `'/budget/'` → `'budget'`.
- [ ] **Step 2:** Run `flutter test test/sync/gitea/gitea_settings_test.dart`. Expected: FAIL, because the file does not exist.
- [ ] **Step 3:** Implement. `normalizeBaseUrl` uses GitLab's rules (trim, strip trailing slashes, default to `https://`), then also strips one trailing `/api/v1`.
- [ ] **Step 4:** Run the test. Expected: PASS.
- [ ] **Step 5:** Commit `feat(sync): add GiteaSettings`.

### Task 4: `GiteaApi` and the scripted `FakeGitea`

**Files:**
- Create: `lib/src/sync/gitea/gitea_api.dart`, `test/sync/gitea/fake_gitea.dart`, `test/sync/gitea/gitea_api_test.dart`

**Interfaces:**
- Consumes: `CertificateRejected`, `RemoteUnreachable`, `RemoteAuthRejected`, `RemoteNeedsAttention` (`remote_store.dart`).
- Produces:

```dart
class GiteaApiException implements Exception { final int status; final String message; }
class RepositoryMoved extends GiteaApiException { final String? location; } // any 3xx
class RepositoryChanged extends GiteaApiException implements RemoteNeedsAttention {} // used by Task 5
class RepoSummary { final int id; final String name, fullName, defaultBranch;
  final bool empty, canPush, archived; String get owner; factory RepoSummary.fromJson(Map<String, dynamic>); }
class ContentEntry { final String name, path, sha, type; bool get isFile => type == 'file'; }
class RepoFile { final String content, sha; }
class FileChange { final String operation; final String path; final String? content; final String? sha;
  Map<String, dynamic> toJson(); } // content goes out as base64 of its UTF-8 bytes; null fields omitted
enum WriteAccess { granted, denied, unknown }

class GiteaApi {
  GiteaApi({required http.Client client, required String baseUrl, required String token,
      Duration timeout = const Duration(seconds: 30),
      CertificateRejected? Function()? takeRejectedCertificate});
  Future<String> version();
  Future<List<RepoSummary>> searchRepos(String query);
  Future<RepoSummary> repo(String owner, String repo);
  Future<RepoSummary> repoById(int id);
  Future<List<String>> branches(String owner, String repo);
  Future<bool> branchExists(String owner, String repo, String branch);
  Future<List<ContentEntry>> list(String owner, String repo, String ref, String path);
  Future<RepoFile> readFile(String owner, String repo, String ref, String path);
  Future<void> changeFiles(String owner, String repo, String branch, String message, List<FileChange> files);
  Future<WriteAccess> probeWriteAccess(String owner, String repo, String branch);
}
```

- **Request details:**
  - `searchRepos` sends `q`, `limit=50`, `sort=updated`, `order=desc`. An empty query makes one request with `is_private=true`. A typed query makes a private request and an unfiltered one, merged by `id` with private results first. Keep only `canPush && !archived`.
  - `branches` pages with `page` and `limit=50` until a page is shorter than 50. A `null` body means no branches.
  - `list` with an empty path calls `/repos/o/r/contents?ref=`. A JSON object answer throws `GiteaApiException(status, "'<path>' is a file, not a folder.")`.
  - `readFile` strips whitespace from the base64 before decoding.
  - `probeWriteAccess` POSTs `{branch, message: 'FlatPlan write check'}` with no `files` key. 422 → `granted`, 403 → `denied`, any other `GiteaApiException` → `unknown`. Auth, unreachable and certificate failures propagate.
- **Error mapping:** as in the spec's section 3. 401 → `RemoteAuthRejected('The server rejected the token. Replace it in the vault settings.')`. The message is `message`, then `: <errors[0]>` when `errors` is non-empty and differs from it, falling back to `HTTP <status>`.
- **`FakeGitea`** (test support) is an in-memory server behind a `MockClient` that reproduces the spec appendix:
  - **Fields:**
    - `flavor` (`GiteaFlavor.gitea` or `GiteaFlavor.forgejo`) and `version`
    - `owner`, `repo`, `repoId`, `defaultBranch`, `files` (full path → content), `branches`, `empty`
    - `canPush`, `archived`, `writeScope`, `validToken`
    - `renamedTo` (old paths answer `301` with `Location` set to the new path) and `recreatedId` (the old path answers a different, empty repository)
    - `redirects` (path prefix → `Location`, answered with 301; used for the http→https case)
    - `otherRepos` (extra search results)
    - `failWith` (path prefix → status), `throwOnRequest`, `pauseSearch`, `pauseList`
    - `beforeCommit` (a callback run between validation and apply, to simulate a race)
    - `calls` (`METHOD path?query`), `commitMessages`, `emptyCommits`
  - **Flavor differences:** stale `sha` gives 422 on Gitea and 409 on Forgejo. Listing an empty repository gives 404 on Gitea and `200 []` on Forgejo. The branch list of an empty repository is `null` on Gitea and `[]` on Forgejo. Forgejo's 404s carry `errors`.
  - **Commits** are atomic: if any file fails its check, nothing is applied.

- [ ] **Step 1: Write the failing tests** in `gitea_api_test.dart`. Names and key assertions:
  - `sends the token and JSON accept headers`: `authorization == 'token gitea-secret'` and `accept == 'application/json'`.
  - `does not follow redirects`: the captured `request.followRedirects` is false.
  - `builds URLs under a path prefix`: with base `https://example.com/git`, `version()` hits `/git/api/v1/version`.
  - `encodes each path segment and keeps the slashes`:
    - `budget/2026-09-september.yaml` keeps its slash
    - `мой бюджет/a b.yaml` becomes `/contents/%D0%BC%D0%BE%D0%B9%20%D0%B1%D1%8E%D0%B4%D0%B6%D0%B5%D1%82/a%20b.yaml`
  - `lists the root without a trailing segment`: path `/api/v1/repos/alice/budget/contents`, query `ref=main`.
  - `a listing that is an object names the folder as a file`.
  - `readFile decodes base64 with line breaks and multi-byte UTF-8`: content `'note: Café – 5 €\n'`, plus its `sha`.
  - `searchRepos with an empty query asks for private repositories only`: one call, containing `is_private=true`.
  - `searchRepos with a query merges private and public results without duplicates`.
  - `searchRepos drops repositories it cannot push to and archived ones`.
  - `branches treats null as none and follows pages`: 120 branches across three pages.
  - `changeFiles sends base64 content and sha per operation`:
    - an update decodes to `{operation: 'update', path: 'budget/a.yaml', content: base64('x'), sha: 'abc'}`
    - a delete has no `content`
  - `changeFiles refuses an empty list without a request`: `throwsArgumentError`, and `calls` is empty.
  - `probeWriteAccess omits files`: the body has no `files` key; 422 → `granted`, 403 → `denied`, 500 → `unknown`.
  - `maps every status`: one case each.
    - socket error → `RemoteUnreachable`
    - 429, 502, 503 and 504 → `RemoteUnreachable`
    - 401 → `RemoteAuthRejected` with the exact text
    - 301 → `RepositoryMoved` with `location == 'https://git.test/api/v1/repos/alice/money'`
    - 404 → `GiteaApiException(404)`
    - a 10 ms timeout → `RemoteUnreachable`
    - `HandshakeException` with a recorded offer → `CertificateRejected`
    - a malformed 2xx → message starting `Unexpected answer from the server`
  - `joins Forgejo errors into the message`: `'GetContentsOrList: object does not exist [id: , rel_path: other]'`.
- [ ] **Step 2:** Run `flutter test test/sync/gitea/gitea_api_test.dart`. Expected: FAIL, because `gitea_api.dart` does not exist.
- [ ] **Step 3:** Implement `GiteaApi`, following `GitLabApi._send`'s structure (one deadline, the same exception families), with the request details above.
- [ ] **Step 4:** Run the test. Expected: PASS.
- [ ] **Step 5:** Commit `feat(sync): add the Gitea / Forgejo API client`.

### Task 5: `GiteaRemoteStore` and registration

**Files:**
- Create: `lib/src/sync/gitea/gitea_remote_store.dart`, `lib/src/sync/gitea/gitea_provider.dart`, `test/sync/gitea/gitea_remote_store_test.dart`, `test/sync/gitea/gitea_provider_test.dart`, `test/sync/gitea/gitea_engine_test.dart`
- Modify: `lib/src/providers/open_vault_provider.dart` (call `registerGiteaProvider(registry)`), `test/open_vault_provider_test.dart`

**Interfaces:**
- Consumes: `GiteaApi`, `RepositoryMoved` and `RepositoryChanged` (Task 4), `GiteaSettings` (Task 3), `gitBlobSha` and `buildPinnedClient` (Task 1).
- Produces:
  - `class GiteaRemoteStore implements RemoteStore { GiteaRemoteStore({required GiteaApi api, required GiteaSettings settings}); static String commitMessage(int count); }`
  - In `gitea_provider.dart`:
    - `GiteaApi giteaApiFor({required GiteaSettings settings, required String token, http.Client? client})`, which pins through `buildPinnedClient`
    - `Future<RemoteStore> giteaStoreFactory(RemoteVaultLocation location, Map<String, String> secrets)`, which throws `StateError` when the token is missing and makes no request
    - `void registerGiteaProvider(RemoteStoreRegistry registry)`
- **Behaviour (spec section 4):** `listTree` always calls `repo()` first.
  - `RepositoryMoved` makes a best-effort `repoById` lookup, then throws `RepositoryChanged(301, renamed text)`.
  - A 404 throws `RepositoryChanged(404, repository-missing text)`.
  - An `id` that differs from `repoId` throws `RepositoryChanged(409, different-repository text)`.
  - `empty` returns `{}`.
  - After that, the listing runs; its 404 resolves through `branchExists`.
- **`writeBatch` server answers:**
  - `sha does not match` (409 or 422) → `RemoteConflict` with the batch's update and delete names
  - 422 `already exists` → `RemoteConflict` with the create names
  - 404 `branch does not exist` → the branch-missing text
  - 403 → the push-refused text

- [ ] **Step 1: Write the failing tests.** Run them for both flavors where the flavor matters, with `for (final flavor in GiteaFlavor.values) group(flavor.name, …)`.
  - `listTree`:
    - `keeps only files directly in the folder`: `budget/a.yaml`, `budget/sub/b.yaml` and `README.md` give `{'a.yaml': gitBlobSha(...)}`.
    - `lists the root when the folder is empty`.
    - `checks the repository before listing`: `calls.first` starts with `GET /api/v1/repos/alice/budget`.
    - `an empty repository is empty`, for both flavors.
    - `a missing folder on an existing branch is empty`.
    - `a missing branch is an error`, with the exact text.
    - `a renamed repository is an error naming the new path` (`renamedTo = 'alice/money'`).
    - `a renamed repository whose new name cannot be found has moved` (`failWith['/repositories/'] = 500`).
    - `a different repository at the same path is an error, even when empty` (`recreatedId = 99`).
    - `a missing repository is an error`.
    - Each of the last four asserts a `RepositoryChanged` whose `needsAttention` holds through `SyncFailure.from(e).needsAttention`.
    - `a 120-file folder lists completely`.
  - `read`: `returns the content and its sha as the version`.
  - `writeBatch`:
    - `maps creates, updates and deletes with their sha`.
    - The five stale cases, each throwing `RemoteConflict` with no POST in `calls`.
    - `drops puts whose content is already there`.
    - `an all-identical batch sends nothing`: no POST, and `emptyCommits == 0`.
    - `a stale sha refused by the server is a conflict` (`beforeCommit` edits the file), for both flavors.
    - `an already-existing create refused by the server is a conflict`.
    - `a branch removed mid-push is named` (`beforeCommit` removes the branch).
    - `a refused push says what to check` (`writeScope = false`).
    - `returns gitBlobSha versions`.
    - `commit message counts files`: `FlatPlan sync: 1 file` and `FlatPlan sync: 2 files`.
  - `gitea_provider_test.dart`: `registers under the gitea kind`, `builds a store without a request`, `a missing token is a StateError`.
  - `open_vault_provider_test.dart`: the registry supports `'gitea'`.
  - `gitea_engine_test.dart`, for both flavors:
    - The seven scenarios of `test/sync/gitlab/gitlab_engine_test.dart`, over `FakeGitea`.
    - `a renamed repository fails the pull and keeps the mirror`: the failure has `needsAttention == true`, and the mirror still holds `a.yaml`.
    - `a repository recreated at the same path fails the pull and keeps the mirror`.
- [ ] **Step 2:** Run `flutter test test/sync/gitea test/open_vault_provider_test.dart`. Expected: FAIL, because the store does not exist.
- [ ] **Step 3:** Implement the store, the provider and the registration.
- [ ] **Step 4:** Run the same tests. Expected: PASS. Then run `flutter test`: all pass.
- [ ] **Step 5:** Commit `feat(sync): add the Gitea / Forgejo remote store`.

### Task 6: `GiteaConnectController`

**Files:**
- Create: `lib/src/providers/gitea_connect_controller.dart` (plus its generated `.g.dart`), `test/gitea_connect_controller_test.dart`

**Interfaces:**
- Consumes: `GiteaApi`, `RepoSummary`, `WriteAccess`, `RepositoryMoved` (Task 4); `giteaApiFor` (Task 5); `ConnectStep`, `FolderCheck` and `FolderCheck.fromFileNames` (Task 2).
- Produces:

```dart
typedef GiteaApiFactory = GiteaApi Function({required GiteaSettings settings, required String token});
@Riverpod(keepAlive: true) GiteaApiFactory giteaApiFactory(Ref ref); // → giteaApiFor
class GiteaConnectController extends ChangeNotifier {
  static const searchDebounce = Duration(milliseconds: 300);
  static const minimumMinor = 20; // Task 9 may raise it
  static String describeServer(String version);    // Forgejo when the version contains '+gitea-' (7+) or ends in '-<digits>' (1.x, e.g. '1.20.1-0'):
                                                   // '16.0.7+gitea-1.22.0' → 'Forgejo 16.0.7', '1.20.1-0' → 'Forgejo 1.20.1-0', '28.4.0' → 'Gitea 28.4.0', '1.21.0-rc1' → 'Gitea 1.21.0-rc1'
  static bool isSupportedVersion(String version);  // false only for '1.N…' with N < minimumMinor
  GiteaConnectController({required GiteaApiFactory apiFactory, GiteaSettings? existing});
  String baseUrl; String? certFingerprint; ConnectStep step; String? connectError;
  CertificateRejected? pendingCertificate; String? token; String? serverLabel;
  List<RepoSummary> repos; RepoSummary? repo; List<String> branches; String? branch;
  bool branchIsNew; String folder; FolderCheck? folderCheck; String? suggestedName;
  bool get busy; bool get canSave;
  void setBaseUrl(String raw);
  Future<void> connect(String candidate);
  Future<void> trustCertificate(); void dismissCertificate();
  Future<void> search(String query);
  Future<void> selectRepo(RepoSummary chosen);
  void back(); void selectBranch(String name); void updateFolder(String raw); Future<void> setFolder(String raw);
  Future<void> verifyReplacementToken(String candidate);
  Future<void> fetchCurrentCertificate(String storedToken);
  GiteaSettings toSettings();
}
```

- The state handling copies `GitLabConnectController` (`_run`, `_notify`, the search sequence, the server-change reset and `dispose`), minus the self-hosted toggle, token info and avatars.
- **`connect`:**
  - With an empty `baseUrl` it sets `Enter the server address first.` without a request.
  - It calls `version()`. `RepositoryMoved` gives the redirect text, where `<target>` is `location` with a trailing `/api/v1/version` removed. A `GiteaApiException` gives the no-API text. An unsupported version gives the old-server text.
  - It sets `serverLabel`, then `searchRepos('')`, and moves to `project`.
- **`selectRepo`:**
  1. `repo()` again, for fresh permissions. If the user cannot push, show the no-push text.
  2. `probeWriteAccess` on `default_branch`. `denied` gives the read-only text.
  3. `branches`. When the list is empty, set `[default_branch]` and `branchIsNew = true`.
  4. Check the folder, then move to `target`.
- **`verifyReplacementToken`:** `version`, then `repo` (which must match `repoId`, else the different-repository text), then the push check, then the write probe.

- [ ] **Step 1: Write the failing tests.** Build the controller over `FakeGitea.client` as `test/gitlab_connect_controller_test.dart` does.
  - `connect without an address asks for one`: the message is set and `calls` is empty.
  - `connect reaches the repository step and names the server`:
    - `serverLabel == 'Gitea 28.4.0'`
    - `repos.single.fullName == 'alice/budget'`
    - `calls[0] == 'GET /api/v1/version'`
    - `calls[1]` contains `is_private=true`
  - `a Forgejo version is labelled Forgejo`: `'Forgejo 16.0.7'`. `describeServer` also gives `'Forgejo 1.20.1-0'` and `'Gitea 1.21.0-rc1'`.
  - `isSupportedVersion` accepts `1.20.0`, `1.20.1-0`, `7.0.0`, `16.0.7+gitea-1.22.0` and `28.4.0`, and rejects `1.19.4` and `1.19.4-0`.
  - `an old server is refused`: version `1.19.4` gives the exact old-server text.
  - `a server without the API is named as such`: `failWith['/api/v1/version'] = 404`.
  - `a redirecting address names the target`: base `http://git.test`, version answers `301` to `https://git.test/api/v1/version`. The message is `The server redirects to https://git.test. Use that address instead.`
  - `a certificate offer, then trust, then success`.
  - `a rejected token`: the 401-at-connect text.
  - `a 403 shows the server's message`.
  - `the first list shows private repositories only and a query adds public ones`.
  - `typed owner/repo resolves a repository the search missed`.
  - `selecting a repository without push permission stops`: the step stays `project`.
  - `a read-only token is caught before the location step`.
  - `an inconclusive write probe continues`: `failWith` POST `/contents` = 500 gives `step == target`.
  - `the write probe never commits`: `emptyCommits == 0`, and `files` is unchanged.
  - `an empty repository offers its default branch as new`: `branches == ['main']`, `branchIsNew`, and `folderCheck.kind == newRepository`.
  - `folder check: period files, empty, missing, error`.
  - `toSettings records the repository id`.
  - `changing the address drops the pin and the connection`.
  - `replacing the token checks the stored repository`: with `recreatedId`, it shows the different-repository text.
  - `fetching the current certificate offers a changed one`.
- [ ] **Step 2:** Run `flutter test test/gitea_connect_controller_test.dart`. Expected: FAIL, because the controller does not exist.
- [ ] **Step 3:** Implement, then run `dart run build_runner build --delete-conflicting-outputs`.
- [ ] **Step 4:** Run the test. Expected: PASS.
- [ ] **Step 5:** Commit `feat: add the Gitea / Forgejo connect controller`.

### Task 7: `GiteaVaultForm` and the vault kind

**Files:**
- Create: `lib/src/views/gitea_vault_form.dart`, `test/gitea_vault_form_test.dart`
- Modify: `lib/src/views/vault_kinds.dart` (`giteaVaultKind`; `vaultKinds` becomes `[localVaultKind, gitLabVaultKind, giteaVaultKind]`), `test/vault_form_view_test.dart`

**Interfaces:**
- Consumes: `GiteaConnectController` and `giteaApiFactoryProvider` (Task 6); the shared form parts (Task 2); `ProjectInitial` (`views/project_initial.dart`) for the repository rows.
- Produces:
  - `class GiteaVaultForm extends HookConsumerWidget { const GiteaVaultForm({super.key, this.existing}); }`
  - `const giteaVaultKind`: kind `gitea`, label `Gitea / Forgejo`, icon `Icons.dns_rounded`, location from `GiteaSettings.locationLine`, no notice.
  - Widget keys: `gitea-url`, `gitea-token`, `gitea-search`, `gitea-branch`, `gitea-folder`, `gitea-name`.
- Same layout and behaviour as `GitLabVaultForm`:
  - The wizard labels are `['Token', 'Repository', 'Location']`, and the URL field sits in the token step.
  - The first done line is `<serverLabel> · <host> · Token verified`.
  - Saving writes the secret first, as GitLab does.
  - The token help panel (`How to create a token`) reads: `User settings → Applications → Generate new token. Give it a name, set repository and organisation access to "All" (or the repositories it should reach), and under permissions set "repository" to "Read and write". Nothing else is needed. The token is shown once; copy it before leaving the page.`

- [ ] **Step 1: Write the failing tests.** Set up the harness like `test/gitlab_vault_form_test.dart`, overriding `giteaApiFactoryProvider` with `FakeGitea`.
  - `vault_form_view_test.dart`: `the kind chooser lists Gitea / Forgejo`.
  - `connecting without an address says so`.
  - `the steps reveal in order and Create vault saves the vault`. The saved vault has kind `gitea` and `settings['repo_id'] == 42`, and `secrets.read(id, 'token')` returns the token entered.
  - `the done line names the server`: `find.textContaining('Gitea 28.4.0 · git.test')`.
  - `the public-repository hint is shown under the list`.
  - `the trust dialog appears and Trust continues`.
  - `the edit form shows the location read-only and offers Replace token`.
  - `the edit form of a pinned vault shows the fingerprint and Trust again`.
  - `the location line`: `vaultKindFor(vault).locationLine(vault) == 'git.test · alice/budget/budget'`.
- [ ] **Step 2:** Run `flutter test test/gitea_vault_form_test.dart test/vault_form_view_test.dart`. Expected: FAIL.
- [ ] **Step 3:** Implement the form and the kind.
- [ ] **Step 4:** Run `flutter analyze` and `flutter test`. Expected: `No issues found!`, all pass.
- [ ] **Step 5:** Commit `feat: add the Gitea / Forgejo vault form`.

### Task 8: Integration harness and certificate tests

**Files:**
- Create:
  - `tool/integration/compose.yaml`, `tool/integration/run.sh` (executable), `tool/integration/README.md`
  - `dart_test.yaml` (declares the tag `integration:`)
  - `test/integration/support/servers.dart`, `test/integration/support/gitea_admin.dart`, `test/integration/tls_test.dart`

**Interfaces:**
- **Connection file:** `.dart_tool/integration/servers.json`, passed to the tests in `FLATPLAN_INTEGRATION_SERVERS`.

```json
{"fingerprint": "AB:…", "servers": [{"target": "gitea", "kind": "gitea",
  "base_url": "https://localhost:3443", "username": "flat", "password": "…",
  "token": "…", "read_only_token": "…"}]}
```

- **Test support:**

```dart
const integrationSkip = 'Integration servers are not running. Run tool/integration/run.sh.';
class IntegrationServer { final String target, kind, baseUrl, username, password, token; final String? readOnlyToken; }
class IntegrationServers { final String fingerprint; final List<IntegrationServer> servers;
  static IntegrationServers? load(); // null when the variable is unset or the file is missing
  Iterable<IntegrationServer> ofKind(String kind); }
class GiteaAdmin { // basic auth over a client pinned to the fingerprint
  GiteaAdmin(IntegrationServer server, String fingerprint);
  Future<RepoSummary> createRepo({String? name}); // private and empty; a unique `it-…` name when null
  Future<void> renameRepo(String repo, String newName);
  Future<void> putFile(String repo, String path, String content); // a change behind the store's back
  Future<String?> headCommit(String repo, String branch);         // null before the first commit
  GiteaApi api({String? token});                                  // pinned; server.token by default
  void close(); }
```

- **Every integration test file** starts with `@Tags(['integration'])` and `library;`. It wraps its groups in `group(..., skip: servers == null ? integrationSkip : null)`, and each test creates its own repository.
- **Targets** (container port 3000, `PROTOCOL=https`, `ROOT_URL=https://localhost:<port>/`, SQLite, `INSTALL_LOCK=true`, certificate mounted read-only):

| target | image | host port | env prefixes |
|---|---|---|---|
| `gitea` | `gitea/gitea:28.4.0` | 3443 | `GITEA__` |
| `forgejo` | `codeberg.org/forgejo/forgejo:16.0.7` | 3444 | `GITEA__` and `FORGEJO__` |
| `gitea-min` | `gitea/gitea:1.20` | 3445 | `GITEA__` |
| `forgejo-min` | `codeberg.org/forgejo/forgejo:1.20` | 3446 | `GITEA__` and `FORGEJO__` |

- **`run.sh [target...] [--keep]`:**
  1. Uses `set -euo pipefail`. With no target it runs the four targets above. Compose project `flatplan-it`; work folder `.dart_tool/integration/`.
  2. `openssl req -x509` makes a key and certificate with subject `CN=git.flatplan.invalid` and SAN `DNS:git.flatplan.invalid` only (Review Focus 5). The fingerprint comes from `openssl x509 -noout -fingerprint -sha256`, keeping the part after `=`.
  3. `docker compose up -d <targets>`, then waits up to 120 s per target for `curl -sk https://localhost:<port>/api/v1/version` to return 200.
  4. Per target, as user `git`, finds the CLI with `sh -c 'command -v forgejo || command -v gitea'`. It runs `admin user create --username flat --password <random> --email flat@example.invalid --must-change-password=false`, then `admin user generate-access-token --username flat --token-name <name> --scopes <scope> --raw`, once with `write:repository` and once with `read:repository`.
  5. Writes `servers.json` and runs `flutter test --tags integration test/integration`.
  6. On success without `--keep`: `docker compose down -v`. With `--keep`: prints each target's URL, user, password and token. On failure: prints the failing step and target, and leaves the containers up.
- **`README.md`:** prerequisites (Docker with compose, Flutter, openssl), usage, targets, `--keep`, how to update a pinned tag, and how to stop kept containers (`docker compose -p flatplan-it down -v`).

- [ ] **Step 1: Write `tls_test.dart`.** For each `ofKind('gitea')` server:
  - `an unpinned client is offered the script's certificate`: `CertificateRejected` with `fingerprint == servers.fingerprint`.
  - `a wrong pin is refused`.
  - `the right pin connects`: `version()` is not empty.
- [ ] **Step 2:** Run `flutter test`. Expected: all pass, and the integration tests are reported as skipped.
- [ ] **Step 3:** Write `compose.yaml`, `run.sh`, `README.md`, `dart_test.yaml` and the support files.
- [ ] **Step 4:** Run `tool/integration/run.sh`. Expected: exit 0, `All tests passed!`, and the containers removed. `docker ps --filter name=flatplan-it` shows none.
- [ ] **Step 5:** Commit `test: add the Docker integration harness with certificate checks`.

### Task 9: Store contract, identity and engine on real servers; set the version gate

**Files:**
- Create: `test/integration/support/store_contract.dart`, `test/integration/gitea_store_test.dart`, `test/integration/gitea_identity_test.dart`, `test/integration/engine_e2e_test.dart`
- Possibly modify: `lib/src/providers/gitea_connect_controller.dart` (`minimumMinor`), its test, `tool/integration/compose.yaml` (the `-min` tags), the README and the spec's appendix

**Interfaces:**
- Consumes: `GiteaAdmin`, `IntegrationServers` (Task 8); `GiteaRemoteStore` (Task 5).
- Produces:

```dart
class StoreHarness {
  final RemoteStore store; // folder 'budget', branch 'main', on a fresh empty repository
  final RemoteStore Function({String folder, String branch}) storeFor;
  final Future<void> Function(String path, String content) putRemote;
  final Future<String?> Function() head;
  final Future<void> Function() dispose;
}
void runStoreContract(String label, Future<StoreHarness> Function() create);
```

- [ ] **Step 1: Write the contract** in `store_contract.dart`:
  - `a new empty repository lists as empty`
  - `the first push creates the branch and the folder`
  - `returned versions equal the listed versions`
  - `multi-byte content round-trips` (`'note: Café – 5 €, Бюджет\n'`)
  - `a folder with a space and non-ASCII name round-trips` (`storeFor(folder: 'мой бюджет')`)
  - `a stale put is a conflict and the head does not move`
  - `a stale delete is a conflict and the head does not move`
  - `an identical push sends nothing and the head does not move`
  - `a missing folder on an existing branch is empty`
  - `a missing branch is an error`
  - `a 120-file folder lists completely` (one batch of 120 puts, then `listTree().length == 120`)
- [ ] **Step 2: Write the Gitea suites.**
  - `gitea_store_test.dart` runs the contract per Gitea-kind server. It adds `a stale sha sent straight to the server is a conflict`, using a test-local `GiteaApi` subclass whose `list` returns a captured older listing, so the store's own check passes and the server refuses.
  - `gitea_identity_test.dart`:
    - `a renamed repository is an error naming the new path`: `listTree` and `writeBatch` throw `RepositoryChanged` containing `renamed to flat/<new>`.
    - `a repository recreated at the old name is an error`: contains `no longer the repository`.
    - `the engine keeps the mirror when the repository changed`: the pull failure has `needsAttention`, and the mirror files remain.
  - `engine_e2e_test.dart`, per server, with two engines (separate `MemoryWorkspace` mirrors and journals, as in `gitea_engine_test.dart`):
    - `a push from one device pulls into another`
    - `concurrent edits keep the newest and a conflict copy`
- [ ] **Step 3:** Run `tool/integration/run.sh`. Expected: all pass on all four targets. If only the `-min` targets fail on a server behaviour, this is the version-gate case in Step 4. Any other failure is a bug to fix in Tasks 4–5 code, with a unit test reproducing it added to `FakeGitea` and the store tests.
- [ ] **Step 4: Set the version gate.**
  - If the `-min` targets pass, `minimumMinor` stays `20`.
  - Otherwise, move both `-min` tags up one minor at a time (`1.21`, `1.22`, …) until they pass. Set `minimumMinor` to that minor, update the old-server test, and note the result in the README and the spec's appendix.
- [ ] **Step 5:** Commit `test: run the store contract and engine against real Gitea and Forgejo`, saying in the body which minimum was verified.

### Task 10: Connect flow on real servers

**Files:**
- Create: `test/integration/gitea_connect_test.dart`

**Interfaces:**
- Consumes: `GiteaConnectController` with the default `giteaApiFor` factory (Task 6); `GiteaAdmin` (Task 8).

- [ ] **Step 1: Write the tests**, per Gitea-kind server:
  - `connect offers the certificate, trusting it connects, and the server is named`:
    - `pendingCertificate.fingerprint == servers.fingerprint`
    - after `trustCertificate()`, `step == project`
    - `serverLabel` starts with `Forgejo ` for the `forgejo*` targets and `Gitea ` otherwise
  - `the private repository is listed`.
  - `typed owner/repo resolves`.
  - `selecting shows a new repository before the first push and period files after it`: `newRepository`, then `periodFiles` with count 1 after a store push and `setFolder('budget')`.
  - `a bad token is rejected`: the 401-at-connect text.
  - `a read-only token is caught by the write probe`: the read-only text.
  - `the write probe makes no commit`: `head` is unchanged after `selectRepo`.
- [ ] **Step 2:** Run `tool/integration/run.sh`. Expected: all pass on all four targets.
- [ ] **Step 3:** Commit `test: run the Gitea / Forgejo connect flow against real servers`.

### Task 11: GitLab target

**Files:**
- Modify: `tool/integration/compose.yaml`, `tool/integration/run.sh`, `tool/integration/README.md`, `test/integration/tls_test.dart`, `test/integration/engine_e2e_test.dart`
- Create: `test/integration/support/gitlab_admin.dart`, `test/integration/gitlab_store_test.dart`, `test/integration/gitlab_connect_test.dart`

**Interfaces:**
- Produces: `class GitLabAdmin { GitLabAdmin(IntegrationServer server, String fingerprint); Future<ProjectSummary> createProject({String? name}); Future<void> putFile(int projectId, String path, String content); Future<String?> headCommit(int projectId, String branch); GitLabApi api({String? token}); void close(); }`
- **Compose service `gitlab`:**
  - Image `gitlab/gitlab-ce:<X.Y.Z>-ce.0`: pin the version `latest` points to at implementation time, and record it in the README.
  - Port `8443:8443`, `shm_size: 256m`, environment `GITLAB_ROOT_PASSWORD`.
  - `GITLAB_OMNIBUS_CONFIG` sets: `external_url 'https://localhost:8443'`; `nginx['ssl_certificate']` and `nginx['ssl_certificate_key']` to the mounted files; `letsencrypt['enable'] = false`; `prometheus_monitoring['enable'] = false`; `puma['worker_processes'] = 0`; `sidekiq['concurrency'] = 5`.
- **`run.sh`:**
  - Target `gitlab` waits up to 900 s for `https://localhost:8443/users/sign_in` to return 200. It creates the token with `gitlab-rails runner`: a personal access token for `root` with scopes `['api']`, expiring in 7 days, set through `set_token` to a random `glpat-…` value.
  - The servers.json entry has kind `gitlab`, user `root` and no `read_only_token`.
  - Target `all` means all five targets.

- [ ] **Step 1: Write the GitLab suites.**
  - `gitlab_store_test.dart` runs `runStoreContract` over `GitLabRemoteStore`, with a `StoreHarness` built on `GitLabAdmin`.
  - `tls_test.dart` and `engine_e2e_test.dart` gain GitLab cases.
  - `gitlab_connect_test.dart` drives `GitLabConnectController`:
    - `setSelfHosted(true)` and `setBaseUrl`
    - `connect` offers the certificate, and trusting it connects
    - search finds the project
    - `selectProject` shows `newRepository`, then `periodFiles` after a push
    - a bad token is rejected
- [ ] **Step 2:** Run `tool/integration/run.sh gitlab`. Expected: all pass. Run `tool/integration/run.sh`: the four Gitea and Forgejo targets still pass, and the GitLab tests are skipped because no GitLab server is in the file.
- [ ] **Step 3:** Commit `test: add a GitLab target to the integration harness`.

### Task 12: Documentation, a hands-on check, and the PR

**Files:**
- Modify: `AGENTS.md`, `doc/05_implementation_plan.md`, `doc/01_storage_models.md`, `doc/02_architecture.md`, `README.md`, `PRIVACY.md`, `CHANGELOG.md`, `tool/integration/README.md`, and the token help text in `lib/src/views/gitea_vault_form.dart` if Step 2 finds different labels

- [ ] **Step 1: Docs** (spec section 9).
  - `AGENTS.md`: Phase 7.2 completed, `sync/git_host/`, `sync/gitea/`, the new providers, views and components, `gitea` registered, and a Delivery Workflow line saying `tool/integration/run.sh` verifies providers against real servers.
  - `doc/05_implementation_plan.md`: 7.2 completed; the candidates renumbered.
  - `doc/01`, `doc/02`, `README.md` "Sync Freedom", `PRIVACY.md`.
  - `CHANGELOG.md` `[Unreleased]` → `### Added`:
    - `Gitea / Forgejo vaults: keep a vault in a folder of a Gitea or Forgejo repository, on a public server or an intranet one with a self-signed certificate, which is trusted once by its fingerprint. Sign in with an access token that has the write:repository permission; every sync is one commit.`
    - `For developers: tool/integration/run.sh starts real Gitea, Forgejo and (on request) GitLab servers in Docker and runs the sync providers against them.`
- [ ] **Step 2: Attach the real app.**
  1. Run `tool/integration/run.sh gitea forgejo --keep`.
  2. In each server's web UI (log in as `flat`), create a token by hand and check that the help text's labels match. Correct the help text if they don't.
  3. Run `flutter run -d linux`, add a Gitea / Forgejo vault at `https://localhost:3443` with the printed token, trust the certificate, pick a repository, create a period, and confirm the `FlatPlan sync: 1 file` commit appears in the web UI. Repeat against Forgejo on port 3444.
  4. Run `docker compose -p flatplan-it down -v`.
- [ ] **Step 3: Final verification.** `flutter analyze` → `No issues found!`. `flutter test` → all pass, with the integration tests skipped. `tool/integration/run.sh all` → `All tests passed!`.
- [ ] **Step 4:** Commit `docs: document the Gitea / Forgejo provider and the integration harness`. Push `feat/gitea-forgejo-vault-provider`, then open a PR against `main` titled `feat: Gitea / Forgejo vault provider`. The body summarises the change, links the spec, and lists the integration run's targets and the verified minimum version. It ends with `🤖 Generated with [Claude Code](https://claude.com/claude-code)`.
