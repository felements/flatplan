# Integration tests against real Gitea, Forgejo and GitLab servers

`tool/integration/run.sh` starts Gitea and Forgejo servers, and on request
GitLab CE, in Docker, serving HTTPS with a fresh self-signed certificate. It
gives each server a user and tokens, then runs `test/integration/` against
them. Everything runs locally, and none of it runs in CI.

A plain `flutter test` reports the integration tests as skipped, with the
reason `Integration servers are not running. Run tool/integration/run.sh.`
In a run without a server of some kind, that kind's tests are skipped with a
reason that names the target to run, such as
`No gitlab server in this run. Run tool/integration/run.sh gitlab.`

## Prerequisites

- Docker with the compose plugin (`docker compose version` works)
- Flutter, the same SDK as for the rest of the project
- `openssl` 1.1.1 or newer (the script uses `req -addext`), `curl` and `bash`
- Host ports 3443–3446, and 8443 for `gitlab`, free on `127.0.0.1`. The
  servers listen there only, so they are never reachable from the network.
- For `gitlab`, about 4 GB of free RAM and several minutes: GitLab CE takes
  that long to start (about 2.5 minutes on a fast machine).

## Usage

```sh
tool/integration/run.sh                  # the four Gitea and Forgejo targets
tool/integration/run.sh gitea forgejo    # only these targets
tool/integration/run.sh gitlab           # GitLab only: it is opt-in
tool/integration/run.sh all              # all five targets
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

`gitea` and `forgejo` are the newest releases tested. `gitea-min` and
`forgejo-min` are the oldest supported releases: the connect flow refuses
anything older (`GiteaConnectController.minimumMinor`, 20). On 2026-12-10
the whole suite passed on both, so 1.20 is the verified minimum. Forgejo
1.20.6-1 reports its version as `1.20.6+1`.

`gitlab` is GitLab CE 19.6.3, the release `gitlab/gitlab-ce:latest` pointed
to on 2026-12-10. It runs only when asked for (`gitlab` or `all`). Its
`compose.yaml` settings keep it small: one Puma process, five Sidekiq
threads, and no Prometheus or Let's Encrypt.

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
  probe that catches a read-only token.

## Keeping the servers: `--keep`

With `--keep`, the servers stay up after the tests pass. The script prints
each server's URL, user, password and write token, and the certificate's
fingerprint. To connect the running app to one by hand, add a Gitea / Forgejo
vault, or a self-hosted GitLab vault, with that URL and token, and trust the
certificate when FlatPlan offers it. The fingerprint it shows should match
the printed one. On GitLab, sign in to the web UI as `root` with the printed
password.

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
