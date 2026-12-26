# Release Pipeline Setup

Every push to `main` runs `.github/workflows/release.yml`: it computes the
next version from git history, tests, builds Windows (zip + MSIX), Linux
(tar + deb) and macOS (dmg), generates release notes and publishes a GitHub
Release tagged `v<version>`. A release goes to the Microsoft Store when you
start `.github/workflows/publish-store.yml` by hand. Pull requests are gated
by `.github/workflows/ci.yml` (analyze + test).

Note on rapid merges: overlapping runs share a concurrency group and GitHub
keeps only the newest pending run — with three quick merges, the middle run
is cancelled (shows as ❌) and its commits are simply included in the next
run's release. Every commit still ends up in a release; versions never race.

Design: `docs/superpowers/specs/2026-07-20-release-pipeline-design.md`.

## How versioning works

- Git `v*` tags are the source of truth. The `version:` in `pubspec.yaml` is
  only used for local dev builds and is patched (not committed) in CI.
- [svu](https://github.com/caarlos0/svu) reads the latest `v*` tag and bumps
  it from conventional commit messages: `feat:` → minor, `fix:` → patch,
  `feat!:` / `BREAKING CHANGE:` → major. Any other commit still gets a patch
  bump (`--always`), so every merge to `main` produces a release.
- The release job creates the `v<version>` tag, which becomes the baseline
  for the next run.

## The macOS build

- `build-macos` runs `flutter build macos` and packs the app into
  `flatplan-macos-<version>.dmg`. It needs no secrets.
- **Architectures follow Flutter.** The job names none, so the app runs on
  whatever Flutter's stable channel builds for by default: today a universal
  app for Apple Silicon and Intel. Flutter has announced that its default will
  become Apple Silicon only; the dmg changes with it, and that release's
  changelog should say so.
- **Not notarized.** The app is ad-hoc signed, so macOS blocks its first start
  until the user allows it (README, "First start on macOS"). Notarization needs
  a paid Apple Developer account, a Developer ID certificate and secrets for
  both in this job, the hardened runtime, and a build without the
  `get-task-allow` entitlement that Xcode adds to an ad-hoc signed app.

## Publishing to the Microsoft Store

Actions → **Publish to Microsoft Store** → "Run workflow". It builds the
chosen release (the latest by default) for the Store and then does what
**action** says:

| Action | What happens |
| --- | --- |
| `package` | Only builds `flatplan-store-<version>.msix` and attaches it to the run. Needs no secrets. |
| `draft` (default) | Also uploads it to Partner Center as a draft. Review it there and submit it yourself. |
| `submit` | Also sends it to certification. |

- **The first publication is made by hand.** Microsoft's CLI only updates an
  app that is already live in the Store. Run `package`, download the file from
  the run and upload it in Partner Center, with the listing, age ratings and
  privacy policy.
- **`draft` and `submit` replace a pending draft.** The CLI deletes it and
  starts from the last published submission, so listing changes waiting in
  that draft are lost.
- **The build never sees the Store secrets.** They are read only by the
  `publish` job, which runs nothing but Microsoft's CLI. The actions of others
  and the CLI are pinned; raise the versions by hand.
- **It is a workflow of its own** because the Store takes one submission at a
  time and certifies it for hours or days, while every merge makes a release.
  An approval inside the Release run would also hold back the releases after
  it: that run keeps its place in the concurrency group until someone answers.
- **The `.msix` attached to a GitHub release is not the Store's file.** It is
  signed with the msix tool's test certificate and names that certificate as
  its publisher, so the Store does not accept it and Windows does not trust it.

## One-time repository setup

### 1. Secrets

Settings → Secrets and variables → Actions → **Secrets** → "New repository
secret". The five Store secrets go into the `ms-store` environment instead
(section 3):

| Secret | Used by | Where to get it |
| --- | --- | --- |
| `ANTHROPIC_API_KEY` | release notes job | [console.anthropic.com](https://console.anthropic.com) → API Keys. Optional: without it, releases ship a plain commit list. |
| `TENANT_ID` | Store publish | Entra admin center → the app registration's **Directory (tenant) ID**. |
| `CLIENT_ID` | Store publish | Same app registration's **Application (client) ID**. |
| `CLIENT_SECRET` | Store publish | App registration → Certificates & secrets → new client secret (copy the **value**, not the ID). Note the expiry — rotate before it lapses. |
| `SELLER_ID` | Store publish | Partner Center → Account settings → Organization profile → Legal info → **Seller ID**. |
| `APP_ID` | Store publish | Partner Center → Apps and games → flatplan → Product identity → **Store ID** (e.g. `9NBLGGH4R315`). |

The Azure AD (Entra) app registration must be associated with the Partner
Center account: Partner Center → Account settings → User management →
Microsoft Entra applications → add the app with **Manager** role.

### 2. Repository variables (optional)

Same page → **Variables**:

| Variable | Default | Purpose |
| --- | --- | --- |
| `RELEASE_NOTES_ENABLED` | `true` | Set to `false` to skip the Anthropic API call and ship the commit-list fallback. |

### 3. `ms-store` environment

Settings → Environments → `ms-store`. The `publish` job of the Store workflow
runs in it.

- **Deployment branches: `main` only** (Deployment branches and tags →
  Selected branches and tags → add `main`). Without this, a workflow edited on
  any branch could read the secrets.
- **Keep the five Store secrets here**, not in the repository secrets: then no
  other job or workflow can read them.
- **Required reviewers** are optional: they add an approval click to every
  `draft` and `submit`.

### 4. Branch protection (recommended)

Settings → Branches → rule for `main`: require the `test` check from the CI
workflow before merging.

## First-run verification checklist

1. Merge this pipeline to `main` (or trigger via Actions →
   Release → "Run workflow").
2. Watch the run: `version` prints the computed version; `test`,
   `build-windows`, `build-linux`, `build-macos`, `notes` run in parallel.
3. After `release`: check the repo's Releases page — new `v<version>`
   release with 5 assets and readable notes.
4. Once the app is live in the Store and the secrets are set: run Publish to
   Microsoft Store with `draft` and confirm that the draft appears in Partner
   Center → flatplan → Submissions.

## Failure modes

| Symptom | Cause / fix |
| --- | --- |
| Notes are a plain commit list | `ANTHROPIC_API_KEY` missing/invalid, API error, or `RELEASE_NOTES_ENABLED=false`. Never blocks the release. |
| Publish to Microsoft Store: "Secrets not set" | The named secrets are missing from the repository and from the `ms-store` environment. Set them and re-run the failed job; the package is already built. |
| Publish to Microsoft Store: "This seems to be your first submission" | The app is not live in the Store yet. Publish it by hand first. |
| Publish to Microsoft Store fails while another submission is in certification | Run it again after that submission clears. |
| `build-macos` is cancelled with "The job was not acquired by Runner" and `release` is skipped | GitHub had no free macOS runner for about 15 minutes. Re-run the failed jobs (Actions → run → re-run failed jobs). |
| Wrong version bump | Check commit messages follow conventional commits; svu only reads `feat`/`fix`/breaking markers. |
