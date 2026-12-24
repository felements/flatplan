#!/usr/bin/env bash
# Starts Gitea, Forgejo and, on request, GitLab CE and the WebDAV servers
# Nextcloud and Apache httpd in Docker over HTTPS with a fresh self-signed
# certificate, gives each a user and tokens or passwords, and runs
# test/integration/ against them. The github target runs the GitHub tests
# against real github.com instead, with the developer's own tokens, and
# starts no container. The S3 targets (seaweedfs, garage, or s3 for both)
# start S3 servers through s3.sh. See tool/integration/README.md.
#
#   tool/integration/run.sh [target...|all] [--keep]
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
COMPOSE_FILE="$ROOT/tool/integration/compose.yaml"
PROJECT=flatplan-it
WORK="$ROOT/.dart_tool/integration"
TLS="$WORK/tls"
SERVERS_JSON="$WORK/servers.json"
# GitLab is opt-in: it needs several minutes and about 4 GB of RAM to start.
DEFAULT_TARGETS="gitea forgejo gitea-min forgejo-min"
# The S3 servers are opt-in too, and part of all; s3 names both.
# The WebDAV servers are opt-in as well, and part of all; webdav names both.
WEBDAV_TARGETS="nextcloud apache"
ALL_TARGETS="$DEFAULT_TARGETS gitlab seaweedfs garage $WEBDAV_TARGETS"
# github is opt-in too, and never part of all: it needs the developer's
# tokens and the network.
KNOWN_TARGETS="$ALL_TARGETS github s3"
# The repository and tokens of the github target. Only key names are ever
# checked or printed, never a value.
GITHUB_ENV_FILE=${FLATPLAN_GITHUB_ENV:-$HOME/.config/flatplan/integration-github.env}
GITHUB_ENV_KEYS="FLATPLAN_GITHUB_REPO FLATPLAN_GITHUB_TOKEN FLATPLAN_GITHUB_READONLY_TOKEN"
# The Gitea and Forgejo user; GitLab's tests run as root.
USERNAME=flat
EMAIL=flat@example.invalid

targets=""
# The chosen git servers that run in Docker: all but github and the S3
# servers, which s3_targets holds.
docker_targets=""
s3_targets=""
keep=false
fingerprint=""
started=false
# What the script is doing, and for which target, for the failure message.
step=""
target=""

usage() {
  cat <<EOF
Usage: tool/integration/run.sh [target...|all] [--keep]

Targets: $KNOWN_TARGETS
         webdav: $WEBDAV_TARGETS
         all: $ALL_TARGETS
         none given: $DEFAULT_TARGETS
         s3: seaweedfs garage
         github runs against github.com with the tokens in
         $GITHUB_ENV_FILE
         (FLATPLAN_GITHUB_ENV names another file). It runs only when named:
         it is part of neither all nor the default.
--keep   leave the servers running and print how to sign in to them
EOF
}

port_of() {
  case $1 in
    gitea) echo 3443 ;;
    forgejo) echo 3444 ;;
    gitea-min) echo 3445 ;;
    forgejo-min) echo 3446 ;;
    gitlab) echo 8443 ;;
    nextcloud) echo 9543 ;;
    apache) echo 9544 ;;
  esac
}

# The vault kind the tests use for the target.
kind_of() {
  case $1 in
    gitea | forgejo | gitea-min | forgejo-min) echo gitea ;;
    gitlab) echo gitlab ;;
    nextcloud | apache) echo webdav ;;
  esac
}

# The user the tests act as on the target.
user_of() {
  case $(kind_of "$1") in
    gitea | webdav) echo "$USERNAME" ;;
    gitlab) echo root ;;
  esac
}

# The path of the user's WebDAV root on a WebDAV target; empty on the
# others.
dav_root_of() {
  case $1 in
    nextcloud) echo "/remote.php/dav/files/$USERNAME" ;;
    apache) echo /dav ;;
  esac
}

# Where the target answers 200 once it is ready, and how long to wait for
# that.
ready_path_of() {
  case $1 in
    nextcloud) echo /status.php ;;
    apache) echo / ;;
    *)
      case $(kind_of "$1") in
        gitea) echo /api/v1/version ;;
        gitlab) echo /users/sign_in ;;
      esac
      ;;
  esac
}
wait_seconds_of() {
  case $1 in
    # The first start copies Nextcloud into its volume and installs it.
    nextcloud) echo 300 ;;
    apache) echo 60 ;;
    *)
      case $(kind_of "$1") in
        gitea) echo 120 ;;
        gitlab) echo 900 ;;
      esac
      ;;
  esac
}

# Per-target values live in variables such as token_gitea_min.
put() { printf -v "${1}_${2//-/_}" '%s' "$3"; }
get() {
  local name="${1}_${2//-/_}"
  printf '%s' "${!name}"
}

compose() { docker compose -p "$PROJECT" -f "$COMPOSE_FILE" "$@"; }

on_exit() {
  local status=$? where=""
  if [ "$status" -eq 0 ]; then return; fi
  if [ -n "$target" ]; then where=" for target '$target'"; fi
  echo >&2
  echo "run.sh: FAILED at step '$step'$where (exit $status)." >&2
  if $started; then
    echo "The containers are left running for inspection:" >&2
    echo "  docker compose -p $PROJECT ps" >&2
    echo "  docker compose -p $PROJECT logs <target>" >&2
    if [ -f "$SERVERS_JSON" ]; then
      echo "Re-run the tests against them:" >&2
      echo "  FLATPLAN_INTEGRATION_SERVERS=$SERVERS_JSON flutter test --tags integration test/integration" >&2
    fi
    echo "Stop them: docker compose -p $PROJECT down -v" >&2
  fi
  s3_failure_hint
}

parse_args() {
  local arg
  for arg in "$@"; do
    case $arg in
      --keep) keep=true ;;
      -h | --help)
        usage
        exit 0
        ;;
      -*)
        echo "run.sh: unknown option '$arg'." >&2
        usage >&2
        exit 2
        ;;
      all)
        # shellcheck disable=SC2086 # the targets are fixed words
        add_targets $ALL_TARGETS
        ;;
      s3)
        # shellcheck disable=SC2086 # the targets are fixed words
        add_targets $S3_TARGETS
        ;;
      webdav)
        # shellcheck disable=SC2086 # the targets are fixed words
        add_targets $WEBDAV_TARGETS
        ;;
      *)
        case " $KNOWN_TARGETS " in
          *" $arg "*) ;;
          *)
            echo "run.sh: unknown target '$arg'." >&2
            usage >&2
            exit 2
            ;;
        esac
        add_targets "$arg"
        ;;
    esac
  done
  if [ -z "$targets" ]; then targets=$DEFAULT_TARGETS; fi
  local t
  for t in $targets; do
    if is_s3_target "$t"; then
      s3_targets="${s3_targets:+$s3_targets }$t"
    elif [ "$t" != github ]; then
      docker_targets="${docker_targets:+$docker_targets }$t"
    fi
  done
}

# Adds each target not yet chosen, keeping the order.
add_targets() {
  local t
  for t in "$@"; do
    case " $targets " in
      *" $t "*) ;;
      *) targets="${targets:+$targets }$t" ;;
    esac
  done
}

has_target() {
  case " $targets " in
    *" $1 "*) return 0 ;;
    *) return 1 ;;
  esac
}

check_prerequisites() {
  local tool tools=flutter
  step="check the prerequisites"
  if [ -n "$docker_targets$s3_targets" ]; then tools="docker openssl curl flutter"; fi
  for tool in $tools; do
    if ! command -v "$tool" >/dev/null; then
      echo "run.sh: $tool is not on the PATH." >&2
      return 1
    fi
  done
  if [ -n "$docker_targets$s3_targets" ] && ! docker compose version >/dev/null 2>&1; then
    echo "run.sh: 'docker compose' is not available." >&2
    return 1
  fi
}

# The github target's env file must exist and name every required key. Only
# the path and key names are printed: the values are tokens. The tests get
# the file's absolute path, as they run from $ROOT.
check_github_env() {
  local key
  step="check the GitHub env file"
  if [ ! -f "$GITHUB_ENV_FILE" ]; then
    echo "run.sh: the GitHub env file $GITHUB_ENV_FILE is missing." >&2
    echo "Create it with the keys $GITHUB_ENV_KEYS (see tool/integration/README.md)," >&2
    echo "or name another file with FLATPLAN_GITHUB_ENV." >&2
    return 1
  fi
  for key in $GITHUB_ENV_KEYS; do
    if ! grep -q "^$key=" "$GITHUB_ENV_FILE"; then
      echo "run.sh: $GITHUB_ENV_FILE has no $key." >&2
      return 1
    fi
  done
  GITHUB_ENV_FILE="$(cd "$(dirname "$GITHUB_ENV_FILE")" && pwd)/$(basename "$GITHUB_ENV_FILE")"
}

# A self-signed certificate for git.flatplan.invalid only. The tests reach
# the servers as localhost, so every connection is also a name mismatch:
# a pinned certificate has to work for an address it was not issued for.
make_certificate() {
  step="generate the certificate"
  mkdir -p "$TLS"
  if ! openssl req -x509 -newkey rsa:2048 -nodes -days 30 \
    -subj "/CN=git.flatplan.invalid" \
    -addext "subjectAltName=DNS:git.flatplan.invalid" \
    -keyout "$TLS/key.pem" -out "$TLS/cert.pem" 2>"$WORK/openssl.log"; then
    cat "$WORK/openssl.log" >&2
    return 1
  fi
  # The servers run as the image's git user, which need not be the host
  # user. The key protects nothing but these throwaway servers.
  chmod 644 "$TLS/key.pem"
  fingerprint=$(openssl x509 -noout -fingerprint -sha256 -in "$TLS/cert.pem")
  fingerprint=${fingerprint#*=}
  echo "Certificate for git.flatplan.invalid, SHA-256 $fingerprint"
}

# Starts from scratch: a server kept from an earlier run already has the
# user, and still serves the old certificate.
start_servers() {
  step="start the servers"
  target=""
  started=true
  if ! compose down -v --remove-orphans >"$WORK/compose-down.log" 2>&1; then
    cat "$WORK/compose-down.log" >&2
    return 1
  fi
  rm -f "$SERVERS_JSON"
  # GitLab seeds root with this password when it first starts. It goes to
  # compose's environment alone, not to every command the script runs.
  local root_password="" nextcloud_admin_password=""
  if has_target gitlab; then
    root_password=$(openssl rand -hex 16)
    put password gitlab "$root_password"
  fi
  # Nextcloud installs itself with this admin password; the tests never
  # use the admin.
  if has_target nextcloud; then nextcloud_admin_password=$(openssl rand -hex 16); fi
  # shellcheck disable=SC2086 # the targets are validated words
  GITLAB_ROOT_PASSWORD=$root_password NEXTCLOUD_ADMIN_PASSWORD=$nextcloud_admin_password \
    compose up -d --quiet-pull $docker_targets
}

wait_until_ready() {
  local url wait code started deadline
  target=$1
  step="wait for the server"
  url="https://localhost:$(port_of "$target")$(ready_path_of "$target")"
  wait=$(wait_seconds_of "$target")
  started=$SECONDS
  deadline=$((started + wait))
  echo "$target: waiting up to $wait s for $url"
  while :; do
    code=$(curl -sk -o /dev/null -w '%{http_code}' --max-time 5 "$url" || true)
    if [ "$code" = 200 ]; then break; fi
    if [ "$SECONDS" -ge "$deadline" ]; then
      echo "run.sh: $target did not answer 200 at $url within $wait s (last answer: $code)." >&2
      return 1
    fi
    sleep 2
  done
  echo "$target: up at https://localhost:$(port_of "$target") after $((SECONDS - started)) s"
}

# Sets REPLY to a new token of the user with only [scope].
create_token() {
  local cli=$1 name=$2 scope=$3 output
  output=$(compose exec -T -u git "$target" "$cli" admin user generate-access-token \
    --username "$USERNAME" --token-name "$name" --scopes "$scope" --raw)
  output=$(printf '%s\n' "$output" | tail -n 1 | tr -d '\r')
  # The output is not echoed on failure: it may hold a token after all.
  if ! [[ $output =~ ^[0-9a-f]{40}$ ]]; then
    echo "run.sh: $target: the CLI did not print a 40-character token." >&2
    return 1
  fi
  REPLY=$output
}

# Gitea and Forgejo: the user, a write:repository and a read:repository
# token, all through the server's admin CLI.
provision_gitea() {
  local cli password
  step="find the server CLI"
  cli=$(compose exec -T -u git "$target" sh -c 'command -v forgejo || command -v gitea')

  step="create the user"
  password=$(openssl rand -hex 16)
  compose exec -T -u git "$target" "$cli" admin user create --username "$USERNAME" --password "$password" \
    --email "$EMAIL" --must-change-password=false >/dev/null
  put password "$target" "$password"

  step="create the write:repository token"
  create_token "$cli" flatplan-write write:repository
  put token "$target" "$REPLY"

  step="create the read:repository token"
  create_token "$cli" flatplan-read read:repository
  put read_only_token "$target" "$REPLY"

  echo "$target: user $USERNAME with a write:repository and a read:repository token"
}

# Gives root a personal access token with the api scope that expires in 7
# days. The token's value comes from stdin, so it never shows in a process
# list, and the script prints nothing of it.
GITLAB_TOKEN_RUBY="
token = User.find_by_username!('root').personal_access_tokens.build(
  name: 'flatplan', scopes: ['api'], expires_at: 7.days.from_now.to_date)
token.set_token(STDIN.read.strip)
token.save!
"

# GitLab: root, seeded with the password start_servers chose, and an api
# token made with gitlab-rails runner.
provision_gitlab() {
  local token code
  step="create the api token"
  token="glpat-$(openssl rand -hex 20)"
  if ! printf '%s' "$token" | compose exec -T "$target" gitlab-rails runner "$GITLAB_TOKEN_RUBY" \
    >"$WORK/gitlab-token.log" 2>&1; then
    cat "$WORK/gitlab-token.log" >&2
    return 1
  fi

  step="check the api token"
  code=$(printf 'PRIVATE-TOKEN: %s\n' "$token" | curl -sk -o /dev/null -w '%{http_code}' --max-time 10 -H @- \
    "https://localhost:$(port_of "$target")/api/v4/personal_access_tokens/self" || true)
  if [ "$code" != 200 ]; then
    echo "run.sh: $target: the new token was not accepted (answer: $code)." >&2
    return 1
  fi
  put token "$target" "$token"

  echo "$target: user root with an api token that expires in 7 days"
}

# Nextcloud: the user flat with an app password, the way the form asks for
# one, and the user other, whose root flat must not reach. Passwords reach
# occ through the environment, never a command line.
provision_nextcloud() {
  local password other output app_password
  step="turn off the brute-force protection"
  # The tests send wrong passwords on purpose; the protection would then
  # slow every later request down.
  compose exec -T -u www-data "$target" php occ config:system:set \
    auth.bruteforce.protection.enabled --value=false --type=boolean >/dev/null

  step="create the users"
  password=$(openssl rand -hex 16)
  OC_PASS=$password compose exec -T -u www-data -e OC_PASS "$target" php occ user:add \
    --password-from-env "$USERNAME" >/dev/null
  other=$(openssl rand -hex 16)
  OC_PASS=$other compose exec -T -u www-data -e OC_PASS "$target" php occ user:add \
    --password-from-env other >/dev/null

  step="create the app password"
  output=$(NC_PASS=$password compose exec -T -u www-data -e NC_PASS "$target" php occ \
    user:add-app-password --password-from-env "$USERNAME")
  app_password=$(printf '%s\n' "$output" | tail -n 1 | tr -d '\r')
  # The output is not echoed on failure: it may hold a password after all.
  if ! [[ $app_password =~ ^[A-Za-z0-9-]{20,}$ ]]; then
    echo "run.sh: $target: occ did not print an app password." >&2
    return 1
  fi
  put password "$target" "$app_password"
  put token "$target" ""
  put other_username "$target" other

  echo "$target: user $USERNAME with an app password, and the user other"
}

# Adds Apache user $1 with password $2, given to htpasswd on stdin. Its
# "Adding password" note is shown only when it fails.
add_dav_user() {
  local out
  if ! out=$(printf '%s' "$2" | compose exec -T "$target" htpasswd -i /var/lib/dav/users "$1" 2>&1); then
    echo "$out" >&2
    return 1
  fi
}

# Apache: the users flat (read and write) and reader (read only, by
# webdav/httpd.conf).
provision_apache() {
  local password reader
  step="create the users"
  password=$(openssl rand -hex 16)
  add_dav_user "$USERNAME" "$password"
  reader=$(openssl rand -hex 16)
  add_dav_user reader "$reader"
  put password "$target" "$password"
  put token "$target" ""
  put read_only_password "$target" "$reader"

  echo "$target: user $USERNAME, and the read-only user reader"
}

provision() {
  target=$1
  case $(kind_of "$target") in
    gitea) provision_gitea ;;
    gitlab) provision_gitlab ;;
    webdav)
      case $target in
        nextcloud) provision_nextcloud ;;
        apache) provision_apache ;;
      esac
      ;;
  esac
}

write_servers_json() {
  local t sep=""
  step="write servers.json"
  target=""
  (
    umask 077
    {
      printf '{\n  "fingerprint": "%s",\n  "servers": [' "$fingerprint"
      for t in $docker_targets; do
        printf '%s\n    {"target": "%s", "kind": "%s", "base_url": "https://localhost:%s%s", "username": "%s", "password": "%s", "token": "%s"' \
          "$sep" "$t" "$(kind_of "$t")" "$(port_of "$t")" "$(dav_root_of "$t")" "$(user_of "$t")" \
          "$(get password "$t")" "$(get token "$t")"
        # GitLab has no read-only token.
        if [ "$(kind_of "$t")" = gitea ]; then
          printf ', "read_only_token": "%s"' "$(get read_only_token "$t")"
        fi
        case $t in
          apache) printf ', "read_only_username": "reader", "read_only_password": "%s"' "$(get read_only_password "$t")" ;;
          nextcloud) printf ', "other_username": "%s"' "$(get other_username "$t")" ;;
        esac
        printf '}'
        sep=","
      done
      printf '\n  ]\n}\n'
    } >"$SERVERS_JSON"
  )
}

# Each variable is set, empty when its targets were not chosen, so one left
# in the developer's shell cannot add tests to the run.
run_tests() {
  local servers="" github_env="" s3_servers=""
  step="run the integration tests"
  target=""
  if [ -n "$docker_targets" ]; then servers=$SERVERS_JSON; fi
  if has_target github; then github_env=$GITHUB_ENV_FILE; fi
  if [ -n "$s3_targets" ]; then s3_servers=$S3_SERVERS_JSON; fi
  (cd "$ROOT" && FLATPLAN_INTEGRATION_SERVERS="$servers" FLATPLAN_GITHUB_ENV="$github_env" \
    FLATPLAN_INTEGRATION_S3="$s3_servers" flutter test --tags integration test/integration)
}

print_kept_servers() {
  local t
  echo
  echo "The servers are still running (--keep). They present the certificate"
  echo "$TLS/cert.pem, SHA-256 $fingerprint"
  for t in $docker_targets; do
    echo
    echo "$t"
    echo "  URL:      https://localhost:$(port_of "$t")$(dav_root_of "$t")"
    echo "  user:     $(user_of "$t")"
    echo "  password: $(get password "$t")"
    if [ "$(kind_of "$t")" != webdav ]; then echo "  token:    $(get token "$t")"; fi
  done
  echo
  echo "Run the tests again:"
  echo "  FLATPLAN_INTEGRATION_SERVERS=$SERVERS_JSON flutter test --tags integration test/integration"
  echo "Stop the servers: docker compose -p $PROJECT down -v"
}

stop_servers() {
  step="stop the servers"
  target=""
  compose down -v
  rm -f "$SERVERS_JSON"
}

main() {
  local t
  parse_args "$@"
  trap on_exit EXIT
  check_prerequisites
  if has_target github; then check_github_env; fi
  # github alone starts nothing: no certificate, servers or servers.json.
  if [ -n "$docker_targets" ]; then
    make_certificate
    start_servers
    for t in $docker_targets; do wait_until_ready "$t"; done
    for t in $docker_targets; do provision "$t"; done
    write_servers_json
  fi
  if [ -n "$s3_targets" ]; then
    s3_make_certificate
    s3_start_servers "$s3_targets"
    for t in $s3_targets; do s3_provision "$t"; done
    s3_write_servers_json "$s3_targets"
  fi
  run_tests
  if [ -n "$docker_targets" ]; then
    if $keep; then print_kept_servers; else stop_servers; fi
  fi
  if [ -n "$s3_targets" ]; then
    if $keep; then s3_print_kept_servers "$s3_targets"; else s3_stop_servers; fi
  fi
}

# shellcheck source=tool/integration/s3.sh
. "$ROOT/tool/integration/s3.sh"

main "$@"
