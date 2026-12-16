#!/usr/bin/env bash
# LUME-CSRF-01 runtime test 3a: HTTP API-driven shared-directory write.
#
# T3a-1 (default): create a temporary world-writable host directory. This
#   checks VirtioFS write capability only.
# T3a-2 (--restricted <dir>): use an existing directory owned by a disposable
#   macOS test user with normal restrictive permissions (not world-writable).
#   This is stronger evidence for host integrity impact. Do not use your
#   primary account or home directory.
#
# Starts lume serve if needed, sends POST /lume/vms/<name>/run with a
# text/plain body containing sharedDirectories, expects HTTP 202, waits for
# SSH, writes a marker from the guest, and checks the marker on the host.
#
# macOS only. Run with a STOPPED disposable VM. Not executed by the pack author.
#
# Usage: ./guest-write-api-test.sh <disposable-vm-name> [port] [--restricted <existing-test-dir>]
set -euo pipefail

VM="${1:-}"
PORT="${2:-7777}"
RESTRICTED_DIR=""
if [ "${3:-}" = "--restricted" ]; then
  RESTRICTED_DIR="${4:-}"
  if [ -z "$RESTRICTED_DIR" ]; then
    echo "usage: $0 <disposable-vm-name> [port] --restricted <existing-test-dir>" >&2
    exit 2
  fi
elif [ -n "${3:-}" ]; then
  echo "usage: $0 <disposable-vm-name> [port] [--restricted <existing-test-dir>]" >&2
  exit 2
fi
if [ -z "$VM" ]; then
  echo "usage: $0 <disposable-vm-name> [port] [--restricted <existing-test-dir>]" >&2
  exit 2
fi
for cmd in lume curl; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "FAIL: $cmd not found in PATH" >&2
    exit 2
  fi
done

if [ -n "$RESTRICTED_DIR" ]; then
  if [ ! -d "$RESTRICTED_DIR" ]; then
    echo "FAIL: restricted directory does not exist: $RESTRICTED_DIR" >&2
    exit 2
  fi
  if find "$RESTRICTED_DIR" -prune -perm -0002 | grep -q .; then
    echo "FAIL: restricted directory is world-writable; use a normal-permission test-user directory" >&2
    exit 2
  fi
  HOST_DIR="$RESTRICTED_DIR"
  TEST_MODE="T3a-2 restricted test-user directory"
else
  HOST_DIR="$(mktemp -d /tmp/lume-csrf-api-write-test.XXXXXX)"
  chmod 777 "$HOST_DIR"
  TEST_MODE="T3a-1 world-writable temp directory"
fi

MARKER="$HOST_DIR/lume-write-test.txt"
if [ -e "$MARKER" ]; then
  echo "FAIL: marker already exists: $MARKER (use an empty test directory)" >&2
  exit 2
fi

# Record who owns the directory and whether this Lume execution user can write.
DIR_META="$(stat -f '%Su %Sg %Sp' "$HOST_DIR")"
if ! test -w "$HOST_DIR"; then
  echo "FAIL: Lume execution user cannot write to test directory" >&2
  echo "directory owner/group/mode: $DIR_META" >&2
  echo "effective user: $(id)" >&2
  exit 2
fi

API="http://127.0.0.1:${PORT}"
SERVER_PID=""
SERVER_LOG="$(mktemp /tmp/lume-csrf-serve.XXXXXX.log)"
RESP="$(mktemp /tmp/lume-csrf-api-resp.XXXXXX.json)"

check_api() {
  curl -fsS --max-time 2 -o /dev/null "${API}/lume/vms"
}

cleanup() {
  lume stop "$VM" >/dev/null 2>&1 || true
  if [ -n "$SERVER_PID" ]; then
    kill "$SERVER_PID" >/dev/null 2>&1 || true
  fi
}
trap cleanup EXIT

if ! check_api; then
  echo "starting lume serve --port ${PORT} (log: ${SERVER_LOG}) ..."
  lume serve --port "$PORT" >"$SERVER_LOG" 2>&1 &
  SERVER_PID=$!
  up=0
  for _ in $(seq 1 20); do
    if check_api; then
      up=1
      break
    fi
    sleep 1
  done
  if [ "$up" -ne 1 ]; then
    echo "FAIL: lume serve did not become reachable at ${API}"
    tail -40 "$SERVER_LOG" 2>/dev/null || true
    exit 1
  fi
fi

echo "mode: ${TEST_MODE}"
echo "VM: ${VM}"
echo "host share dir: ${HOST_DIR}"
echo "directory owner/group/mode: ${DIR_META}"
echo "effective user running this script/lume serve: $(id)"
ls -ld "$HOST_DIR"
echo "sending POST ${API}/lume/vms/${VM}/run with text/plain body ..."
BODY="$(printf '{"sharedDirectories":[{"hostPath":"%s","readOnly":false}],"noDisplay":true,"vnc":"disabled"}' "$HOST_DIR")"
CODE="$(curl -sS -o "$RESP" -w '%{http_code}' -X POST "${API}/lume/vms/${VM}/run" \
  -H 'Host: 127.0.0.1:'"${PORT}" \
  -H 'Origin: http://evil.example' \
  -H 'Content-Type: text/plain' \
  --data "$BODY")" || CODE="000"
echo "HTTP ${CODE}"
cat "$RESP" 2>/dev/null || true
echo
if [ "$CODE" != "202" ] && [ "$CODE" != "200" ]; then
  echo "FAIL: expected 202 (VM start initiated), got ${CODE}"
  echo "check that the disposable VM exists, is stopped, and has SSH access"
  echo "host share dir kept for inspection: ${HOST_DIR}"
  echo "server log: ${SERVER_LOG}"
  exit 1
fi

ready=0
for _ in $(seq 1 60); do
  if lume ssh "$VM" -- true >/dev/null 2>&1; then
    ready=1
    break
  fi
  sleep 2
done
if [ "$ready" -ne 1 ]; then
  echo "FAIL: SSH did not become ready (VM may still be booting or has no SSH)"
  echo "host share dir kept for inspection: ${HOST_DIR}"
  echo "server log: ${SERVER_LOG}"
  exit 1
fi

echo "guest view of /Volumes/My Shared Files/:"
lume ssh "$VM" -- 'ls -la "/Volumes/My Shared Files/"' || true

echo "writing marker from guest ..."
if ! lume ssh "$VM" -- 'printf "lume-csrf-api-guest-write\n" > "/Volumes/My Shared Files/lume-write-test.txt"'; then
  echo "FAIL: guest write command failed"
  echo "host share dir kept for inspection: ${HOST_DIR}"
  echo "server log: ${SERVER_LOG}"
  exit 1
fi

if [ -f "$MARKER" ]; then
  echo "PASS: HTTP API started the VM with the share; guest wrote the marker on the host"
  ls -l "$MARKER"
  cat "$MARKER"
  echo "evidence: save this output, the host file listing and the full server log"
  echo "server log: ${SERVER_LOG}"
  echo "host share dir: ${HOST_DIR} (left in place; remove it after saving evidence)"
  exit 0
fi

echo "FAIL: marker not found at ${MARKER}"
echo "host share dir kept for inspection: ${HOST_DIR}"
echo "server log: ${SERVER_LOG}"
exit 1
