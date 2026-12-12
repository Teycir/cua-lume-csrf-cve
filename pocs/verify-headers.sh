#!/usr/bin/env bash
# LUME-CSRF-01 header check. Non-destructive: reads the VM list and sends a
# POST body that the handler must reject on its own (400). It never stops,
# deletes, pulls or runs anything.
#
# Exits 0 only if BOTH checks show that lume serve ignores Host, Origin and
# Content-Type. Exits 1 otherwise.
#
# Usage: ./verify-headers.sh [port]
set -u
PORT="${1:-7777}"
BASE="http://127.0.0.1:${PORT}"
FAIL=0

say() { printf '%s\n' "$*"; }

say "target: $BASE"

# --- Check 1: GET with a foreign Host and Origin must be served ---------------
tmp="$(mktemp)"
code="$(curl -sS -o "$tmp" -w '%{http_code}' \
  -H 'Host: evil.example:7777' \
  -H 'Origin: http://evil.example:7777' \
  -H 'Sec-Fetch-Site: cross-site' \
  "$BASE/lume/vms" 2>/dev/null)" || code="000"
body="$(head -c 200 "$tmp" 2>/dev/null)"
rm -f "$tmp"

if [ "$code" = "200" ] && printf '%s' "$body" | grep -qE '^[[:space:]]*[\[{]'; then
  say "PASS 1: foreign Host/Origin/Sec-Fetch-Site, GET /lume/vms -> $code JSON"
else
  say "FAIL 1: GET /lume/vms -> $code  body: $body"
  FAIL=1
fi

# --- Check 2: POST with text/plain and a foreign Origin reaches the handler --
tmp="$(mktemp)"
code="$(curl -sS -o "$tmp" -w '%{http_code}' \
  -X POST "$BASE/lume/vms" \
  -H 'Host: evil.example:7777' \
  -H 'Origin: http://evil.example:7777' \
  -H 'Sec-Fetch-Site: cross-site' \
  -H 'Content-Type: text/plain' \
  --data '{"name":"lume-csrf-check"}' 2>/dev/null)" || code="000"
body="$(head -c 200 "$tmp" 2>/dev/null)"
rm -f "$tmp"

# 400 means: route matched, body decoded, fields missing. No 401/403/415.
if [ "$code" = "400" ]; then
  say "PASS 2: text/plain POST with foreign Host/Origin reached the handler -> 400"
else
  say "FAIL 2: text/plain POST -> $code  body: $body (want 400, no auth/CSRF refusal)"
  FAIL=1
fi

if [ "$FAIL" -eq 0 ]; then
  say "RESULT: lume serve has no Host, Origin or Content-Type guard (LUME-CSRF-01)"
  exit 0
fi
say "RESULT: the guard exists or the server is not reachable; finding not shown"
exit 1
