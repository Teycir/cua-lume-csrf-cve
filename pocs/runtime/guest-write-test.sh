#!/usr/bin/env bash
# LUME-CSRF-01 runtime test 3b (optional CLI baseline): guest-to-host write
# through a read-write share started with `lume run --shared-dir`.
# The primary HTTP API test is guest-write-api-test.sh.
# macOS only. Run with a STOPPED disposable VM. Not executed by the pack author.
#
# Usage: ./guest-write-test.sh <disposable-vm-name>
set -euo pipefail

VM="${1:-}"
if [ -z "$VM" ]; then
  echo "usage: $0 <disposable-vm-name>" >&2
  exit 2
fi
if ! command -v lume >/dev/null 2>&1; then
  echo "FAIL: lume not found in PATH" >&2
  exit 2
fi

HOST_DIR="$(mktemp -d /tmp/lume-csrf-write-test.XXXXXX)"
chmod 777 "$HOST_DIR"
echo "host share dir: $HOST_DIR"
echo "starting disposable VM '$VM' with read-write share ..."
lume run "$VM" --detach --no-display --shared-dir "$HOST_DIR:rw"

cleanup() {
  lume stop "$VM" >/dev/null 2>&1 || true
}
trap cleanup EXIT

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
  echo "host share dir kept for inspection: $HOST_DIR"
  exit 1
fi

echo "guest view of /Volumes/My Shared Files/:"
lume ssh "$VM" -- 'ls -la "/Volumes/My Shared Files/"' || true

echo "writing marker from guest ..."
if ! lume ssh "$VM" -- 'printf "lume-csrf-guest-write\n" > "/Volumes/My Shared Files/lume-write-test.txt"'; then
  echo "FAIL: guest write command failed"
  echo "host share dir kept for inspection: $HOST_DIR"
  exit 1
fi

if [ -f "$HOST_DIR/lume-write-test.txt" ]; then
  echo "PASS: guest wrote the marker to the host share"
  ls -l "$HOST_DIR/lume-write-test.txt"
  cat "$HOST_DIR/lume-write-test.txt"
  echo "evidence: save this output and the host file listing"
  exit 0
fi

echo "FAIL: marker not found in $HOST_DIR"
echo "host share dir kept for inspection: $HOST_DIR"
exit 1
