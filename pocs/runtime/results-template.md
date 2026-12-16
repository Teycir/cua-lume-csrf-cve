# LUME-CSRF-01 runtime results template (v0.5)

Copy this file to `evidence/runtime/results.md` and fill it from saved raw
logs. Do not enter a result from memory. Replace "not run" only after the raw
output is saved.

Environment:
- macOS version:
- Lume version / commit:
- Audit host: Linux; no macOS host available at pack creation
- Test user: disposable test account? yes/no
- Disposable VM name:
- Date (UTC):

## T1 — browser connectivity (GET /lume/vms)

Use an HTTPS origin with a valid certificate. Test Chrome, Firefox and Safari
separately. For each browser, record one of the three outcomes:
1. blocked before reaching Lume;
2. delivered after local-network permission is granted;
3. delivered without a permission prompt.

| Browser / version | Prompt seen? | Permission state | Outcome (1/2/3/blocked) | Lume log shows GET /lume/vms? | Raw log path |
|---|---|---|---|---|---|
| Chrome | not run | not run | not run | not run | — |
| Firefox | not run | not run | not run | not run | — |
| Safari | not run | not run | not run | not run | — |

Notes: a browser local-network permission grant is not approval of a VM
operation.

## T2 — unauthorized VM operation (POST /lume/vms/<test-vm>/stop)

Harness type: manual validation harness (tester clicks Send and confirms the
dialog). Not a drive-by exploit.

| Browser / version | Prompt seen? | Permission state | VM state before | VM state after | VM stopped? | Raw log path |
|---|---|---|---|---|---|---|
| Chrome | not run | not run | not run | not run | not run | — |
| Firefox | not run | not run | not run | not run | not run | — |
| Safari | not run | not run | not run | not run | not run | — |

## T3a-1 — HTTP API shared-directory write, world-writable temp dir

- Command: not run
- HTTP status:
- Guest marker write:
- Host marker present:
- Raw log path:
- Result: not run

## T3a-2 — HTTP API shared-directory write, restricted test-user dir

- Test directory and permissions (not world-writable):
- Directory owner, group, mode (`stat -f '%Su %Sg %Sp'`):
- Effective UID/user running `lume serve` (`id`):
- Write check result (`test -w`):
- Command:
- HTTP status:
- Guest marker write:
- Host marker present:
- Raw log path:
- Result: not run

Do not use your primary account for T3a-2.

## T3b — optional CLI baseline

- Command: not run
- Host marker present:
- Raw log path:
- Result: not run

## T4 — optional LaunchAgent execution

- Test account/host isolated? yes/no:
- plist written from guest:
- `plutil -lint` result:
- marker file `/tmp/lume-csrf-launchagent-ran` present?:
- Cleanup done?:
- Result: not run

## CVSS reassessment after tests

- Current proposed score: 8.3 `CVSS:3.1/AV:N/AC:L/PR:N/UI:R/S:U/C:H/I:H/A:L` (provisional)
- C:H justified? (what sensitive data was read?):
- I:H justified? (what important data was modified?):
- A:L justified? (what VM disruption happened?):
- UI:R + browser permission requirement:
- Proposed changes (only after evidence):
