# Runtime validation protocol — LUME-CSRF-01 (v0.5)

These tests are independent. Run them on a **disposable macOS host or test
user account** with a **disposable VM**. The audit host is Linux, and no
macOS host was available, so none of these tests has been run by the pack
author. Do not change the report status for a test from
"not runtime-verified" to "verified" until the output is saved.

Record for each test: macOS version, Lume version, browser and version, exact
commands, **complete raw logs** (do not truncate), screenshots or screen
recordings, and the UTC time. Save them in a local `evidence/runtime/` folder.
Use `results-template.md` to record results from the raw logs.

## Endpoint map (v0.4 correction)

| Test | Method | Endpoint | Purpose |
|---|---|---|---|
| T1 | GET | `/lume/vms` | Read-only browser connectivity check |
| T2 | POST | `/lume/vms/<disposable-vm>/stop` | Unauthorized VM operation |
| T3a | POST | `/lume/vms/<disposable-vm>/run` | Writable host share test |
| T3b | CLI | `lume run --shared-dir` | Optional VirtioFS baseline |

**Do not use `POST /lume/vms` as a probe.** In the audited source,
`POST /lume/vms` is the **VM creation** endpoint (`handleCreateVM`), not a
harmless connectivity test. T1 uses the read-only `GET /lume/vms` endpoint.

## Browser behavior (read before T1 and T2)

Use current browsers and test each one separately:

- **Chrome:** Local Network Access (LNA) restrictions gate requests from a
  public website to local addresses or loopback behind a permission prompt.
  The permission is restricted to secure contexts. A page served over plain
  HTTP from a public host cannot get the prompt; the request fails.
- **Firefox:** Starting in Firefox 153, Local Network Access protections are
  enabled by default for desktop users. Firefox asks for permission before a
  public website accesses apps or services on the user's computer.
- **Safari:** Do not assume Safari behaves like Chrome or Firefox. Test the
  actual Safari and macOS version separately.

A browser permission prompt for local-network access is **not** approval of a
VM operation. Record the browser prompt state separately from whether Lume
acted on the request.

For each browser, record **one of three outcomes** for T1:
1. request blocked before reaching Lume;
2. request delivered after local-network permission is granted;
3. request delivered without a permission prompt.

See `evidence/browser-behavior-20261216.txt` for the sources reviewed.

## HTTPS test origin (required)

Serve the test page from an **HTTPS origin with a valid certificate that the
browser trusts**. Plain HTTP is not enough: Chrome requires a secure context
for the LNA permission, and other browsers may block or differ. Use a public
hostname with a valid CA certificate that points to your test server (for
example through a reverse proxy or a test tunnel). A self-signed certificate
may not count as a secure context unless the browser trusts it.

Do not use a plain `python3 -m http.server` URL as the browser origin for T1
or T2. You may use a local static server only as the backend behind an HTTPS
reverse proxy that has a trusted certificate.

For each browser, use a separate clean profile or clear site permissions
between runs. Test both permission states: denied and granted. Save complete
browser console output and Lume server logs.

## T1 — browser-to-API connectivity (critical)

Goal: show whether a real browser can deliver a **safe, read-only** request to
`lume serve`.

1. On the Mac, start Lume and keep its full log:

   ```bash
   lume serve --port 7777 2>&1 | tee /tmp/lume-serve-t1.log
   ```

2. Put this pack behind an HTTPS origin with a valid certificate. Open
   `https://<attacker-host>/pocs/runtime/csrf-browser-test.html` in Chrome,
   Firefox and Safari. Record each browser version.
3. In each browser, test once with local-network permission denied and once
   with it granted. Keep the default: **method GET**, path `/lume/vms`. Click
   **Send request**.
4. Check `/tmp/lume-serve-t1.log` for `Received request` with `GET` and
   `/lume/vms`.

Pass: the Lume log shows the GET request reached the handler from the browser
origin. Record which of the three outcomes occurred. If the browser blocks the
request or the permission is denied and the request does not reach Lume,
record that result. The page cannot read the reply because it uses
`mode: 'no-cors'`.

## T2 — unauthorized VM operation (critical)

Goal: show whether a browser can change a disposable VM without Lume
credentials or application-level approval of the VM operation.

**Manual validation harness:** the browser page in this pack is a controlled
test harness, not a fully weaponized drive-by exploit. The tester must open
the page, set the request, click **Send request**, and confirm the JavaScript
dialog for state-changing paths. Keep these safety controls. Do not claim a
drive-by attack from this harness alone.

Use only a disposable VM. Create one for this test (for example
`lume create lume-csrf-test --ipsw latest --unattended sequoia`, or clone an
existing disposable test VM). Start it with `lume run lume-csrf-test`.

1. On the same HTTPS browser test page, set the method to **POST**, path to
   `/lume/vms/lume-csrf-test/stop`, and a JSON body such as `{}`. Confirm the
   state-changing request.
2. Test with local-network permission denied, then granted, in each browser.
3. Verify the state with `lume ls` and the Lume log.

Pass: the VM stops (or otherwise changes state) after the page sends the
request, with no Lume credentials and no application-level confirmation of the
VM operation. A browser local-network permission grant is not VM approval;
record it separately. Save the before/after `lume ls` output. Do not test this
against a VM you keep.

## T3 — guest-to-host filesystem write

Goal: show whether the vulnerable HTTP API can start a VM with a host folder
shared read-write and the guest can write a file there. Run both T3a tests if
possible.

### T3a-1 — world-writable temp directory (VirtioFS check)

Run `guest-write-api-test.sh` with a stopped disposable VM:

```bash
./pocs/runtime/guest-write-api-test.sh lume-csrf-test 7777
```

The script starts `lume serve` if it is not already reachable, sends
`POST /lume/vms/lume-csrf-test/run` with a `text/plain` body containing
`sharedDirectories` pointing at a temporary host directory, expects HTTP 202,
waits for SSH, writes a marker from the guest to
`/Volumes/My Shared Files/`, and checks the host directory. It stops the VM
and stops the server only if it started the server.

Pass: the request gets 202, the guest listing shows
`/Volumes/My Shared Files/`, and the marker exists in the host directory.
This test uses a world-writable directory, so it shows VirtioFS write
capability only. It does not show write access to a protected user folder.

### T3a-2 — restricted test-user directory (host integrity check)

Run the script with an existing directory owned by a **disposable macOS test
user**, with normal restrictive permissions (not world-writable). Do not use
your primary account, home directory, or LaunchAgents directory.

```bash
mkdir -p ~/lume-csrf-shared-test
ls -ld ~/lume-csrf-shared-test
./pocs/runtime/guest-write-api-test.sh lume-csrf-test 7777 --restricted ~/lume-csrf-shared-test
```

The script refuses a world-writable directory and does not change its
permissions. It records the directory owner, group and mode with
`stat -f '%Su %Sg %Sp' "$HOST_DIR"`, prints `id`, and checks
`test -w "$HOST_DIR"` before sending the request. It sends the same HTTP 202
`run` request with that directory, writes the marker from the guest, and
checks the host file.

If `test -w` fails, the test stops with exit 2: the Lume execution user cannot
write to the directory, so the test would fail for permission reasons unrelated
to the vulnerability. Use a directory owned by the disposable test user that
runs `lume serve`. If `lume serve` was already running as a different user,
record that process user and use the same test user for the directory.

Pass: HTTP 202, guest write succeeds, and the marker exists in the restricted
test-user directory. Record the directory owner, group, mode, effective UID
running `lume serve`, the write check result, and the marker file ownership
(`ls -l`). This is stronger evidence for host integrity impact than T3a-1. A
failure here does not cancel T3a-1.

Record the HTTP status, response body, full server log, `lume ssh` output, host
`ls -l`, and marker content. If the guest cannot see the mount or cannot
write, record the exact error.

### T3b — CLI baseline (optional)

`guest-write-test.sh` starts the VM with `lume run --shared-dir <dir>:rw`
instead of the HTTP API:

```bash
./pocs/runtime/guest-write-test.sh lume-csrf-test
```

This only checks the underlying VirtioFS share behavior. It does not test the
vulnerable HTTP endpoint. Use it only as a separate baseline.

## T4 — LaunchAgent execution (optional for the CVE)

Goal: show whether a file written through the share can become host code
execution. Run this only on a **disposable macOS host or test user**, after
T3 passes. Never install a test LaunchAgent in your main account.

1. In the guest, write a harmless marker plist through the shared test
   user's home folder to
   `~/Library/LaunchAgents/com.lume.csrf.test.plist`:

   ```xml
   <?xml version="1.0" encoding="UTF-8"?>
   <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
     "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
   <plist version="1.0">
   <dict>
     <key>Label</key><string>com.lume.csrf.test</string>
     <key>ProgramArguments</key>
     <array>
       <string>/bin/sh</string>
       <string>-c</string>
       <string>date -u &gt; /tmp/lume-csrf-launchagent-ran</string>
     </array>
     <key>RunAtLoad</key><true/>
   </dict>
   </plist>
   ```

2. On the host, check the file with `plutil -lint
   ~/Library/LaunchAgents/com.lume.csrf.test.plist`.
3. Trigger it by logging out and back in as the test user, or run
   `launchctl bootstrap gui/$(id -u)
   ~/Library/LaunchAgents/com.lume.csrf.test.plist`.
4. Check whether `/tmp/lume-csrf-launchagent-ran` exists.
5. Clean up: `launchctl bootout gui/$(id -u) ~/Library/LaunchAgents/com.lume.csrf.test.plist`
   and delete the plist and marker file.

Pass: macOS accepts the plist and runs the marker command. If macOS rejects
the plist or does not run it, record the error. A failure here does not
invalidate T1–T3; those still show browser-driven VM control and host file
write if they pass.

## After the tests

- Add the raw outputs to `evidence/runtime/` and fill in
  `pocs/runtime/results-template.md`.
- Update the status table in `README.md`, `advisory.json`, and the submission
  documents.
- Re-score CVSS only after the tests that support each metric pass. The
  provisional v0.5 score is 8.3 with `S:U`. A successful T2 does not
  automatically justify `C:H` or `I:H`; match the score to what was shown.
  Record if browser local-network permission is required when assessing
  `UI:R`; the permission is not approval of the VM operation.
- Do not submit a CVSS revision or the correction messages until the final
  evidence is reviewed.
- Keep the tests independent in the report. Do not describe T4 as proven
  unless the marker file is observed on the host.
- Do not treat a browser local-network permission prompt as VM approval.
