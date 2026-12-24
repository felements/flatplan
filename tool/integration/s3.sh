# shellcheck shell=bash
# shellcheck disable=SC2034,SC2154 # step and target are run.sh's
# The S3 targets of run.sh: SeaweedFS over HTTPS and Garage over plain HTTP,
# each with a bucket, a read-write key and a read-only key, in a compose
# project of their own, with a certificate of their own: a git run's new
# certificate never changes what kept S3 servers present, nor the reverse.
# Sourced by run.sh, whose $WORK, $step, $target, put and get it uses. See
# README.md.

S3_COMPOSE_FILE="$ROOT/tool/integration/compose.s3.yaml"
S3_PROJECT=flatplan-it-s3
S3_SERVERS_JSON="$WORK/s3-servers.json"
SEAWEEDFS_IDENTITIES="$WORK/seaweedfs-identities.json"
S3_TARGETS="seaweedfs garage"
S3_TLS="$WORK/tls-s3"
s3_fingerprint=""
S3_BUCKET=flatplan
s3_started=false

s3_compose() { docker compose -p "$S3_PROJECT" -f "$S3_COMPOSE_FILE" "$@"; }

# SeaweedFS's certificate, for s3.flatplan.invalid only: the tests connect
# to localhost, so a pinned certificate is again proven for a server reached
# by an address it was not issued for.
s3_make_certificate() {
  step="generate the S3 certificate"
  target=""
  mkdir -p "$S3_TLS"
  if ! openssl req -x509 -newkey rsa:2048 -nodes -days 30 \
    -subj "/CN=s3.flatplan.invalid" \
    -addext "subjectAltName=DNS:s3.flatplan.invalid" \
    -keyout "$S3_TLS/key.pem" -out "$S3_TLS/cert.pem" 2>"$WORK/openssl-s3.log"; then
    cat "$WORK/openssl-s3.log" >&2
    return 1
  fi
  # SeaweedFS need not run as the host user. The key protects nothing but
  # this throwaway server.
  chmod 644 "$S3_TLS/key.pem"
  s3_fingerprint=$(openssl x509 -noout -fingerprint -sha256 -in "$S3_TLS/cert.pem")
  s3_fingerprint=${s3_fingerprint#*=}
  echo "Certificate for s3.flatplan.invalid, SHA-256 $s3_fingerprint"
}

is_s3_target() {
  case " $S3_TARGETS " in
    *" $1 "*) return 0 ;;
    *) return 1 ;;
  esac
}

s3_port_of() {
  case $1 in
    seaweedfs) echo 9443 ;;
    garage) echo 9444 ;;
  esac
}

s3_endpoint_of() {
  case $1 in
    seaweedfs) echo "https://localhost:9443" ;;
    garage) echo "http://localhost:9444" ;;
  esac
}

s3_region_of() {
  case $1 in
    seaweedfs) echo us-east-1 ;;
    garage) echo garage ;;
  esac
}

# An access key ID and its secret, as SeaweedFS takes them in its
# identities file.
s3_new_key() {
  REPLY="FP$(openssl rand -hex 9 | tr '[:lower:]' '[:upper:]')"
  REPLY2=$(openssl rand -hex 20)
}

# SeaweedFS reads its keys from a file at start: an admin identity that
# makes the bucket, one that may read, list and write it, and one that may
# only read and list it. The file holds only these throwaway servers'
# keys; it is readable by the container's user, as the TLS key is.
s3_write_seaweedfs_identities() {
  local admin_id admin_secret
  step="write the SeaweedFS identities"
  s3_new_key
  admin_id=$REPLY admin_secret=$REPLY2
  put s3_admin_id seaweedfs "$admin_id"
  put s3_admin_secret seaweedfs "$admin_secret"
  s3_new_key
  put s3_key_id seaweedfs "$REPLY"
  put s3_secret seaweedfs "$REPLY2"
  s3_new_key
  put s3_ro_key_id seaweedfs "$REPLY"
  put s3_ro_secret seaweedfs "$REPLY2"
  cat >"$SEAWEEDFS_IDENTITIES" <<EOF
{"identities": [
  {"name": "admin", "credentials": [{"accessKey": "$admin_id", "secretKey": "$admin_secret"}],
   "actions": ["Admin", "Read", "List", "Write", "Tagging"]},
  {"name": "flatplan-rw", "credentials": [{"accessKey": "$(get s3_key_id seaweedfs)", "secretKey": "$(get s3_secret seaweedfs)"}],
   "actions": ["Read:$S3_BUCKET", "List:$S3_BUCKET", "Write:$S3_BUCKET"]},
  {"name": "flatplan-ro", "credentials": [{"accessKey": "$(get s3_ro_key_id seaweedfs)", "secretKey": "$(get s3_ro_secret seaweedfs)"}],
   "actions": ["Read:$S3_BUCKET", "List:$S3_BUCKET"]}
]}
EOF
  chmod 644 "$SEAWEEDFS_IDENTITIES"
}

# Starts from scratch, as start_servers does for the git servers.
s3_start_servers() {
  local targets=$1
  step="start the S3 servers"
  target=""
  s3_started=true
  if ! s3_compose down -v --remove-orphans >"$WORK/compose-s3-down.log" 2>&1; then
    cat "$WORK/compose-s3-down.log" >&2
    return 1
  fi
  rm -f "$S3_SERVERS_JSON"
  case " $targets " in
    *" seaweedfs "*) s3_write_seaweedfs_identities ;;
  esac
  step="start the S3 servers"
  # shellcheck disable=SC2086 # the targets are validated words
  GARAGE_RPC_SECRET=$(openssl rand -hex 32) s3_compose up -d --quiet-pull $targets
}

# Waits until [check] succeeds, for up to [seconds].
s3_wait() {
  local what=$1 seconds=$2 deadline
  shift 2
  deadline=$((SECONDS + seconds))
  until "$@" >/dev/null 2>&1; do
    if [ "$SECONDS" -ge "$deadline" ]; then
      echo "run.sh: $target: $what within $seconds s failed." >&2
      return 1
    fi
    sleep 1
  done
}

garage_cli() { s3_compose exec -T garage /garage "$@"; }

# Garage: a one-node layout, the bucket, and the two keys, through its CLI;
# then its admin health endpoint, which answers 200 once the layout is
# live.
s3_provision_garage() {
  local node output
  step="wait for the Garage node"
  s3_wait "the node answering" 60 garage_cli status

  step="apply the Garage layout"
  node=$(garage_cli node id -q 2>/dev/null | tr -d '\r' | cut -d@ -f1)
  garage_cli layout assign -z dc1 -c 1G "$node" >/dev/null
  garage_cli layout apply --version 1 >/dev/null

  step="wait for Garage to be healthy"
  s3_wait "answering 200 at http://localhost:9445/health" 60 \
    curl -sf --max-time 5 -o /dev/null http://localhost:9445/health

  step="create the Garage bucket and keys"
  garage_cli bucket create "$S3_BUCKET" >/dev/null
  output=$(garage_cli key create flatplan-rw 2>/dev/null)
  put s3_key_id garage "$(printf '%s\n' "$output" | sed -n 's/^Key ID: *//p' | tr -d '\r')"
  put s3_secret garage "$(printf '%s\n' "$output" | sed -n 's/^Secret key: *//p' | tr -d '\r')"
  output=$(garage_cli key create flatplan-ro 2>/dev/null)
  put s3_ro_key_id garage "$(printf '%s\n' "$output" | sed -n 's/^Key ID: *//p' | tr -d '\r')"
  put s3_ro_secret garage "$(printf '%s\n' "$output" | sed -n 's/^Secret key: *//p' | tr -d '\r')"
  # The CLI's output is not echoed on failure: it holds the secrets.
  if ! [[ $(get s3_key_id garage) =~ ^GK[0-9a-f]+$ && $(get s3_ro_key_id garage) =~ ^GK[0-9a-f]+$ ]]; then
    echo "run.sh: garage: the CLI did not print the new keys." >&2
    return 1
  fi
  garage_cli bucket allow --read --write --owner "$S3_BUCKET" --key flatplan-rw >/dev/null
  garage_cli bucket allow --read "$S3_BUCKET" --key flatplan-ro >/dev/null
  echo "garage: up at $(s3_endpoint_of garage), bucket $S3_BUCKET with a read-write and a read-only key"
}

# SeaweedFS: its S3 port answers at all (an anonymous request gets 403,
# which counts as up); then the admin makes the bucket through weed shell.
# Any HTTP answer at all: an anonymous request gets 403.
seaweedfs_answers() {
  local code
  code=$(curl -sk -o /dev/null -w '%{http_code}' --max-time 5 https://localhost:9443/ || true)
  [ "$code" != 000 ]
}

# Makes the bucket through weed shell, and succeeds once the shell lists it.
seaweedfs_make_bucket() {
  echo "s3.bucket.create -name $S3_BUCKET" | s3_compose exec -T seaweedfs weed shell >/dev/null 2>&1 || true
  echo "s3.bucket.list" | s3_compose exec -T seaweedfs weed shell 2>/dev/null | grep -qw "$S3_BUCKET"
}

s3_provision_seaweedfs() {
  step="wait for SeaweedFS"
  s3_wait "answering on https://localhost:9443" 120 seaweedfs_answers

  step="create the SeaweedFS bucket"
  s3_wait "creating the bucket" 60 seaweedfs_make_bucket
  echo "seaweedfs: up at $(s3_endpoint_of seaweedfs), bucket $S3_BUCKET with a read-write and a read-only key"
}

s3_provision() {
  target=$1
  case $target in
    garage) s3_provision_garage ;;
    seaweedfs) s3_provision_seaweedfs ;;
  esac
}

s3_write_servers_json() {
  local targets=$1 t sep=""
  step="write s3-servers.json"
  target=""
  (
    umask 077
    {
      printf '{\n  "fingerprint": "%s",\n  "servers": [' "$s3_fingerprint"
      for t in $targets; do
        printf '%s\n    {"target": "%s", "endpoint": "%s", "region": "%s", "bucket": "%s", ' \
          "$sep" "$t" "$(s3_endpoint_of "$t")" "$(s3_region_of "$t")" "$S3_BUCKET"
        printf '"access_key_id": "%s", "secret_access_key": "%s", ' "$(get s3_key_id "$t")" "$(get s3_secret "$t")"
        printf '"read_only_access_key_id": "%s", "read_only_secret_access_key": "%s"' \
          "$(get s3_ro_key_id "$t")" "$(get s3_ro_secret "$t")"
        if [ "$t" = garage ]; then printf ', "virtual_host_domain": "s3.garage.localhost"'; fi
        printf '}'
        sep=","
      done
      printf '\n  ]\n}\n'
    } >"$S3_SERVERS_JSON"
  )
}

s3_print_kept_servers() {
  local targets=$1 t
  echo
  echo "The S3 servers are still running (--keep):"
  for t in $targets; do
    echo
    echo "$t"
    echo "  endpoint:       $(s3_endpoint_of "$t")"
    echo "  region:         $(s3_region_of "$t")"
    echo "  bucket:         $S3_BUCKET"
    echo "  access key ID:  $(get s3_key_id "$t")"
    echo "  secret key:     $(get s3_secret "$t")"
  done
  echo
  echo "Run the S3 tests again:"
  echo "  FLATPLAN_INTEGRATION_S3=$S3_SERVERS_JSON flutter test --tags integration test/integration"
  echo "Stop them: docker compose -p $S3_PROJECT down -v"
}

s3_failure_hint() {
  if ! $s3_started; then return; fi
  echo "The S3 containers are left running for inspection:" >&2
  echo "  docker compose -p $S3_PROJECT ps" >&2
  echo "  docker compose -p $S3_PROJECT logs <target>" >&2
  echo "Stop them: docker compose -p $S3_PROJECT down -v" >&2
}

s3_stop_servers() {
  step="stop the S3 servers"
  target=""
  s3_compose down -v
  rm -f "$S3_SERVERS_JSON" "$SEAWEEDFS_IDENTITIES"
}
