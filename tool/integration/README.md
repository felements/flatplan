# Integration tests against real Gitea, Forgejo, GitLab, GitHub, S3 and WebDAV servers

`tool/integration/run.sh` starts Gitea and Forgejo servers, and on request
GitLab CE, in Docker, serving HTTPS with a fresh self-signed certificate. It
gives each server a user and tokens, then runs `test/integration/` against
them. Everything runs locally, and none of it runs in CI.

The opt-in WebDAV targets, `nextcloud` and `apache` (`webdav` names both),
start Nextcloud and Apache httpd with `mod_dav` the same way (see
[The WebDAV targets](#the-webdav-targets)).

The opt-in `github` target is different: it starts nothing, and runs the
GitHub tests against real github.com with your own tokens (see
[The `github` target](#the-github-target)).

The opt-in S3 targets, `seaweedfs` and `garage` (`s3` names both), start two
S3-compatible servers in a compose project of their own (see
[The S3 targets](#the-s3-targets)).

A plain `flutter test` reports the integration tests as skipped, with the
reason `Integration servers are not running. Run tool/integration/run.sh.`
In a run without a server of some kind, that kind's tests are skipped with a
reason that names the target to run, such as
`No gitlab server in this run. Run tool/integration/run.sh gitlab.` The GitHub
tests say `GitHub is not configured. Run tool/integration/run.sh github.`, and
the S3 tests `S3 servers are not running. Run tool/integration/run.sh s3.`

## Prerequisites

- Docker with the compose plugin (`docker compose version` works)
- Flutter, the same SDK as for the rest of the project
- `openssl` 1.1.1 or newer (the script uses `req -addext`), `curl` and `bash`
- Host ports 3443–3446, and 8443 for `gitlab`, free on `127.0.0.1`. The
  servers listen there only, so they are never reachable from the network.
- For `gitlab`, about 4 GB of free RAM and several minutes: GitLab CE takes
  that long to start (about 2.5 minutes on a fast machine).
- For the S3 targets, host ports 9443–9445 free on `127.0.0.1`.
- For `webdav`, host ports 9543 and 9544 free on `127.0.0.1`, and a minute or
  two for Nextcloud to install itself on its first start.
- For `github` alone, none of the above except Flutter: it needs network
  access to github.com and the tokens described below, not Docker.

## Usage

```sh
tool/integration/run.sh                  # the four Gitea and Forgejo targets
tool/integration/run.sh gitea forgejo    # only these targets
tool/integration/run.sh gitlab           # GitLab only: it is opt-in
tool/integration/run.sh github           # github.com only: opt-in, no Docker
tool/integration/run.sh s3               # SeaweedFS and Garage: opt-in
tool/integration/run.sh webdav           # Nextcloud and Apache: opt-in
tool/integration/run.sh all              # every Docker target, never github
tool/integration/run.sh gitea --keep     # leave the servers running afterwards
```

The script:

1. Makes a key and a certificate in `.dart_tool/integration/tls/` for
   `git.flatplan.invalid` only. The tests connect to `localhost`, so every
   connection is also a name mismatch: this proves that a pinned certificate
   works for a server reached by an address it was not issued for.
2. Removes any servers left from an earlier run, then starts the chosen
   targets with `docker compose` (project `flatplan-it`, file `compose.yaml`).
   It waits up to 120 s for each Gitea and Forgejo server to answer
   `/api/v1/version`, and up to 900 s for GitLab to answer `/users/sign_in`.
3. On each Gitea and Forgejo server, creates the user `flat` (email
   `flat@example.invalid`, random password) with the server's admin CLI. It
   also creates one token with only `write:repository` and one with only
   `read:repository`. GitLab seeds `root` with a random password from
   `GITLAB_ROOT_PASSWORD`; the script then gives `root` a personal access
   token with the `api` scope that expires in 7 days, through
   `gitlab-rails runner` and `set_token`, and checks that GitLab accepts it.
   GitLab gets no read-only token.
4. Writes the addresses, credentials and certificate fingerprint to
   `.dart_tool/integration/servers.json`. It then runs
   `flutter test --tags integration test/integration` with that path in
   `FLATPLAN_INTEGRATION_SERVERS`. Every test makes a repository of its own.
5. On success, stops the servers, deletes their volumes and deletes
   `servers.json`.

If a step fails, the script names the step and target, exits non-zero and
leaves the servers running for inspection:

```sh
docker compose -p flatplan-it ps
docker compose -p flatplan-it logs gitea
```

## Targets

| target | image | URL |
|---|---|---|
| `gitea` | `gitea/gitea:28.4.0` | `https://localhost:3443` |
| `forgejo` | `codeberg.org/forgejo/forgejo:16.0.7` | `https://localhost:3444` |
| `gitea-min` | `gitea/gitea:1.20.6` | `https://localhost:3445` |
| `forgejo-min` | `codeberg.org/forgejo/forgejo:1.20.6-1` | `https://localhost:3446` |
| `gitlab` | `gitlab/gitlab-ce:19.6.3-ce.0` | `https://localhost:8443` |
| `nextcloud` | `nextcloud:35.0.4-apache` | `https://localhost:9543/remote.php/dav/files/flat` |
| `apache` | `httpd:2.4.72` | `https://localhost:9544/dav` |

`gitea` and `forgejo` are the newest releases tested. `gitea-min` and
`forgejo-min` are the oldest supported releases: the connect flow refuses
anything older (`GiteaConnectController.minimumMinor`, 20). On 2026-12-10
the whole suite passed on both, so 1.20 is the verified minimum. Forgejo
1.20.6-1 reports its version as `1.20.6+1`.

`gitlab` is GitLab CE 19.6.3, the release `gitlab/gitlab-ce:latest` pointed
to on 2026-12-10. It runs only when asked for (`gitlab` or `all`). Its
`compose.yaml` settings keep it small: one Puma process, five Sidekiq
threads, and no Prometheus or Let's Encrypt.

## The `github` target

`tool/integration/run.sh github` runs the GitHub tests against github.com. It
starts no container, makes no certificate and writes no `servers.json`. It is
never part of the default run or of `all`: it needs network access and your
own tokens, so you name it when you want it. `--keep` has nothing to keep
for it.

### The env file

The script reads `~/.config/flatplan/integration-github.env`. To use another
file, set `FLATPLAN_GITHUB_ENV` to its path. The tokens belong in this file
and nowhere else: it sits outside the repository so one can never be
committed, and it must be mode 600 (`chmod 600 ~/.config/flatplan/integration-github.env`).
The script fails and names the file or the key when one is missing; it never
prints a value.

```sh
FLATPLAN_GITHUB_REPO=alice/flatplan-sync-probe
FLATPLAN_GITHUB_TOKEN=github_pat_...
FLATPLAN_GITHUB_READONLY_TOKEN=github_pat_...
FLATPLAN_GITHUB_ADMIN_TOKEN=ghp_...
```

| key | needed | what it is |
|---|---|---|
| `FLATPLAN_GITHUB_REPO` | yes | `owner/repo` of a private repository you can spare. The tests write only to `it-` branches of it. |
| `FLATPLAN_GITHUB_TOKEN` | yes | A fine-grained token for that repository with Contents: Read and write. |
| `FLATPLAN_GITHUB_READONLY_TOKEN` | yes | A fine-grained token for that repository with Contents: Read-only. The connect flow's write probe must catch it. |
| `FLATPLAN_GITHUB_ADMIN_TOKEN` | no | A classic token with the `repo` and `delete_repo` scopes. Without it, the fresh-repository and repository-identity groups are skipped. |

### Creating the two fine-grained tokens

GitHub's token form takes its name, description, expiry and permission from
the address. Open each link, choose **Only select repositories** under
Repository access and pick the probe repository (the form opens on All
repositories, and a link cannot preselect one), press **Generate token**, and
copy the token into the env file at once: GitHub shows it only once. Spaces in
the address are written `%20`.

- Contents: Read and write, for `FLATPLAN_GITHUB_TOKEN`:
  `https://github.com/settings/personal-access-tokens/new?name=FlatPlan%20integration%20write&description=FlatPlan%20integration%20tests&expires_in=30&contents=write`
- Contents: Read-only, for `FLATPLAN_GITHUB_READONLY_TOKEN`:
  `https://github.com/settings/personal-access-tokens/new?name=FlatPlan%20integration%20read-only&description=FlatPlan%20integration%20tests&expires_in=30&contents=read`

GitHub wants a unique name for each token, so change the `name` when you make
a second one. Metadata: Read-only is added by GitHub on its own.

### The optional admin token

The tests that make their own repositories need a classic token: a
fine-grained token limited to the probe repository cannot see a new one. Make
a dedicated, short-lived one for the run. Do not borrow the GitHub CLI's token
(`gh auth refresh -s delete_repo` would widen the credential you use every day
for good, and copying it to a file would leave it on disk).

Open
`https://github.com/settings/tokens/new?scopes=repo,delete_repo&description=FlatPlan%20integration`,
choose a short expiry (a day or a week), press **Generate token**, and put it
in the env file as `FLATPLAN_GITHUB_ADMIN_TOKEN`; GitHub shows it only once.
Only `repo` and `delete_repo` are ticked. Revoke the token at
`https://github.com/settings/tokens` once the run is done, and delete the line
from the env file. It reaches every repository of your account while it lives,
so treat it like a password. The tests use it to create, rename and delete
private repositories named `it-...` under its user, and to push to those. The
harness refuses to change any other repository: it keeps the names of the
repositories it created itself and checks every delete, rename and push
against them before it sends a request.

### What runs on github.com

- **Store contract and engine end to end**, each test on a new branch
  `it-<random>` of the probe repository, deleted when the test ends. The branch
  is a parentless commit on git's empty tree, so every test starts with no
  files whatever `main` holds. Nothing is ever written to `main`.
- **The last file**: deleting the only file of the repository, which github.com
  answers 404 when sent as a tree, so the store commits git's empty tree; and
  deleting the last file of the folder while another file stays.
- **Connect flow**, through the real controller: connect and list, a pasted
  `owner/repo`, a public repository by name, the read-only token caught by the
  write probe, a bad token, the token's expiry read from the response header,
  and the folder check.
- **Fresh repositories and identity**, only with the admin token: the
  contract's new-empty-repository cases, including the first push into an empty
  repository, and a renamed repository, which is an error and never an empty
  vault. Without the token these are skipped with the reason
  `Needs FLATPLAN_GITHUB_ADMIN_TOKEN, a classic token with repo and delete_repo.`

## The S3 targets

`tool/integration/run.sh s3` (or `seaweedfs`, `garage`) starts two
S3-compatible servers. They live in their own file, `compose.s3.yaml`, and
compose project, `flatplan-it-s3`, so a `down` of either project never
touches the other's containers; `s3.sh` holds their start, provisioning and
stop, and `run.sh` sources it. Both start in seconds. They are part of
`all`, never of the default run.

| target | image | endpoint | region |
|---|---|---|---|
| `seaweedfs` | `chrislusf/seaweedfs:4.59` | `https://localhost:9443`, a certificate of its own | `us-east-1` |
| `garage` | `dxflrs/garage:v2.6.0` | `http://localhost:9444` (admin API on 9445) | `garage` |

MinIO is not among them: it stopped publishing free images in October 2025.

SeaweedFS's certificate, for `s3.flatplan.invalid`, is made in
`.dart_tool/integration/tls-s3/` on every S3 run, apart from the git
servers' `tls/`: a git run replaces its own certificate each time, which
would otherwise change what S3 servers kept with `--keep` present.

The script makes one bucket, `flatplan`, on each, with a key that may read,
list and write it and a key that may only read and list it. SeaweedFS reads
its keys from `.dart_tool/integration/seaweedfs-identities.json`, written
with random secrets before it starts, and makes the bucket through
`weed shell`. Garage gets a one-node layout, the bucket and the keys through
its CLI, a random RPC secret per run, and `root_domain =
".s3.garage.localhost"` (`garage.toml`) for the virtual-hosted style test.
The endpoints, keys and SeaweedFS's certificate fingerprint go to
`.dart_tool/integration/s3-servers.json` (owner-only), named by
`FLATPLAN_INTEGRATION_S3`; `servers.json` and its loader stay as they are.
Every test works in a folder of its own, `t-<random>/…`, so the tests share
the bucket.

What the two servers do differently, measured on 2026-12-24 and checked by
`s3_conditions_test.dart` on every run:

| | SeaweedFS 4.59 | Garage v2.6.0 |
|---|---|---|
| `If-None-Match` / `If-Match` on PUT, `If-Match` on DELETE | checked (412) | ignored |
| a wrong secret | `SignatureDoesNotMatch` | 403 `AccessDenied` "Invalid signature" |
| an unknown key | `InvalidAccessKeyId` | 403 `AccessDenied` "No such key" |
| a clock 20 minutes off | `RequestTimeTooSkewed` | accepted |

AWS S3, Cloudflare R2 and Backblaze B2 need accounts and are not tested
here.

To run the S3 tests again against kept servers (`--keep`), or to stop them:

```sh
FLATPLAN_INTEGRATION_S3=$PWD/.dart_tool/integration/s3-servers.json \
  flutter test --tags integration test/integration
docker compose -p flatplan-it-s3 down -v
```

## The WebDAV targets

`nextcloud` and `apache` run only when asked for (`nextcloud`, `apache`,
`webdav` for both, or `all`), and the URL in the table is each one's WebDAV
root for the user `flat`.

- `nextcloud` is Nextcloud 35.0.4 on SQLite. The image's own Apache serves
  HTTPS through its `default-ssl` site, with the run's certificate mounted at
  the snakeoil paths that site names. Nextcloud installs itself on its first
  start with a random admin password (`NEXTCLOUD_ADMIN_PASSWORD`), which the
  tests never use; the script waits up to 300 s for `/status.php`. It then
  turns off the brute-force protection (the tests send wrong passwords on
  purpose), and with `occ` creates the user `flat` with an app password, the
  credential the form asks for, and a second user `other`, whose root `flat`
  must not reach. Passwords reach `occ` through the environment, never a
  command line.
- `apache` is Apache httpd 2.4.72 with `mod_dav_fs` and Basic authentication,
  from `webdav/httpd.conf`, serving the folder at `/dav`. The script adds two
  users with `htpasswd -i`: `flat`, who may do everything, and `reader`, who
  may only read (GET, HEAD, OPTIONS and PROPFIND), standing for a read-only
  account. It waits up to 60 s for `/`, the image's unauthenticated
  "It works!" page.

Their `servers.json` entries carry the WebDAV root as `base_url`, `flat`'s
password (the app password on Nextcloud) as `password` and an empty `token`.
Apache's adds `read_only_username` and `read_only_password`, Nextcloud's
`other_username`. Every test makes a folder of its own, named with a space
and Cyrillic, and deletes it at the end.

The git-shaped store contract (`support/store_contract.dart`: branches,
heads, a missing folder that reads as empty) does not apply to WebDAV, where
a missing folder is an error, so the WebDAV tests are their own.

Synology DSM's WebDAV Server, ownCloud, and the servers built on
`golang.org/x/net/webdav` (rclone, SFTPGo, Caddy) are not among the targets
and are untested.

## What the tests cover

- `tls_test.dart`: certificate pinning, including a server reached by an
  address its certificate was not issued for, on every target.
- `gitea_store_test.dart` and `gitlab_store_test.dart`: the store contract
  in `support/store_contract.dart`, which every provider's store must pass.
  On Gitea and Forgejo, also the servers' own check of a stale `sha`.
- `gitea_identity_test.dart`: a renamed repository, and a new one created
  at the old name, are errors and never an empty vault; the engine keeps
  its mirror.
- `engine_e2e_test.dart`: two devices syncing one repository, including
  concurrent edits, on every target.
- `gitea_connect_test.dart` and `gitlab_connect_test.dart`: the connect
  wizard's controller against the real server, from trusting the
  certificate to the folder check. On Gitea and Forgejo, also the write
  probe that catches a read-only token. On GitLab, also the old path of a
  project that moved, which the server answers with a redirect.
- `webdav_store_test.dart`, on `nextcloud` and `apache`: an empty vault
  folder lists empty; a folder without the marker, a missing folder and a
  file at the address are errors; files named with a space, `#`, `?`, `%`,
  `+` and Cyrillic round-trip, with the versions the listing gives; a stale
  put or delete is a conflict that changes nothing, and the server itself
  refuses a stale `If-Match` and a create over a file; 120 files list
  completely; subfolders, hidden files and other kinds are ignored; a quick
  second write succeeds; on Nextcloud another user's root is an error. The
  connect probe passes and leaves nothing behind, and on Apache it finds
  `reader` read-only.
- `webdav_connect_test.dart`: the connect wizard's controller through the
  production API factory, from trusting the certificate to the marker it
  makes, creating a missing folder, and a wrong password; and two devices
  syncing one folder, including concurrent edits.
- `github_store_test.dart`, `github_identity_test.dart`,
  `github_connect_test.dart` and the `github` group of `engine_e2e_test.dart`:
  the same checks for the GitHub provider, against github.com (see
  [The `github` target](#the-github-target)). There is no certificate to pin,
  so `tls_test.dart` has no GitHub case.
- `s3_store_test.dart`: the S3 store on both S3 servers. That covers round
  trips (multi-byte content, a folder with a space and Cyrillic letters),
  stale versions, a write landing after the listing (caught where the server
  checks conditions, the documented gap where it does not), a listing over
  pages, a missing bucket and refused keys, a deleted marker, a read-only
  key and a skewed clock; and, on SeaweedFS, certificate pinning.
- `s3_conditions_test.dart`: the connect probe's finding for each condition
  matches what the server does with a stale one, and the probe leaves
  nothing behind.
- `s3_connect_test.dart`, `s3_engine_test.dart` and
  `s3_virtual_host_test.dart`: the S3 connect controller, two devices
  syncing one folder, and virtual-hosted style on Garage (connected to
  127.0.0.1 whatever `*.localhost` resolves to).

## Keeping the servers: `--keep`

With `--keep`, the servers stay up after the tests pass. The script prints
each server's URL, user, password and write token, and the certificate's
fingerprint. To connect the running app to one by hand, add a Gitea / Forgejo
vault, or a self-hosted GitLab vault, with that URL and token, and trust the
certificate when FlatPlan offers it. The fingerprint it shows should match
the printed one. On GitLab, sign in to the web UI as `root` with the printed
password. For a WebDAV vault, use the printed URL with a folder name added,
the user `flat` and the printed password.

To run the tests again against the kept servers:

```sh
FLATPLAN_INTEGRATION_SERVERS=$PWD/.dart_tool/integration/servers.json \
  flutter test --tags integration test/integration
```

To stop kept servers, or servers left by a failed run:

```sh
docker compose -p flatplan-it down -v
```

The next run of `run.sh` also removes them before it starts.

The passwords and tokens are only for these throwaway servers. They are
printed only by `--keep`, and live in `.dart_tool/integration/`, which git
ignores. Never commit them.

## Updating a pinned tag

Image tags are pinned, so every run uses the same servers. To move one:

1. Change the image in `compose.yaml` and in the table above. Use an exact
   release tag such as `1.20.6`, never a series tag such as `1.20`, which
   moves when a patch release comes out.
2. Run `tool/integration/run.sh <target>` and get it green.
3. Forgejo publishes no `latest` tag, so choose an exact release from
   codeberg.org/forgejo/forgejo. Forgejo 1.x tags end in `-<build>`
   (`1.20.6-1`).
4. GitLab CE tags end in `-ce.<build>` (`19.6.3-ce.0`). To find the release
   `latest` points to, compare digests:
   `docker buildx imagetools inspect gitlab/gitlab-ce:latest` and the same
   for the exact tag should print the same `Digest`.

Moving `gitea-min` or `forgejo-min` changes the oldest version FlatPlan
supports. Change `GiteaConnectController.minimumMinor` and its message in the
same commit.
