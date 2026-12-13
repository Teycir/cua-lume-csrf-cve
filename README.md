# cua-lume-csrf-cve — LUME-CSRF-01 proof pack

CVE submission pack for a confirmed design flaw in
[trycua/cua](https://github.com/trycua/cua) `libs/lume`: the `lume serve`
HTTP API on `127.0.0.1:7777` has no authentication and no `Host`, `Origin`
or `Content-Type` check. Any web page the user visits can drive it (CSRF),
and DNS rebinding lets that page read the answers.

Code-verified against `trycua/cua` @ `038143fb22025186d2c14a57c6571b1c99c15d10`
(2026-12-12, Lume 0.11.0). **No runtime test**: Lume needs macOS and Apple's
Virtualization framework, and the audit host runs Linux. Every claim below
comes from reading the source, not from running the server.

## Contents

- [Contents](#contents)
- [Timeline](#timeline)
- [Vulnerabilities found](#vulnerabilities-found)
- [The bug, simply](#the-bug-simply)
- [Attack path](#attack-path)
- [Potential harm](#potential-harm)
- [Affected](#affected)
- [Severity](#severity)
- [What is proven (0.11.0 source)](#what-is-proven-0110-source)
- [What is not proven](#what-is-not-proven)
- [Repo layout](#repo-layout)
- [Reproduce](#reproduce)
- [Report metadata](#report-metadata)
- [Disclosure status](#disclosure-status)
- [Evidence](#evidence)
- [License](#license)

## Timeline

| UTC | Event | Proof |
|---|---|---|
| 2026-12-12 | Clone of `trycua/cua` at `038143f` (Lume 0.11.0). Static audit of the loopback listeners: `cua-daemon`, `cua-spacesd`, relay viewer, signed file URLs found sound; `lume serve` found without a browser guard. | [`evidence/environment.txt`](evidence/environment.txt) · [`evidence/source_snippets.txt`](evidence/source_snippets.txt) |
| 2026-12-12 | Run route, pull route, push route and `sharedDirectories` parse traced end to end; code excerpts captured. | [`evidence/source_snippets.txt`](evidence/source_snippets.txt) |
| 2026-12-12 | Full report written; GitHub private advisory text prepared. | [`cve-submission/report.md`](cve-submission/report.md) · [`cve-submission/advisory.md`](cve-submission/advisory.md) |
| 2026-12-12 (time not recorded) | Submitted through GitHub private vulnerability reporting: **GHSA-3xhw-9fm8-65mm**. The page still returned HTTP 404 to an unauthenticated fetch on 2026-12-13, so the advisory is not visible publicly. | <https://github.com/trycua/cua/security/advisories/GHSA-3xhw-9fm8-65mm> · [`disclosure/contact-log.md`](disclosure/contact-log.md) |
| 2026-12-13 | Report repo made public; VulnCheck CVE request submitted — `cf87db06-b00c-4309-9112-02c7450beaee`. | [`submission/vulncheck/timeline.md`](submission/vulncheck/timeline.md) |
| 2026-12-13 | Upstream re-check: `main` = `35a52b1` still has no `Origin`/`Host`/`Sec-Fetch` check, the `sharedDirectories` parse is unchanged, 26 routes. A `0.11.1` nightly exists; no stable fix. Static check only. | [`evidence/upstream_status_20261213.txt`](evidence/upstream_status_20261213.txt) |

## Vulnerabilities found

| ID | Vulnerability | Severity | CVSS 3.1 | Status |
|---|---|---|---|---|
| LUME-CSRF-01 | `lume serve` loopback API: no auth, no `Host`/`Origin`/`Content-Type` check → CSRF and DNS rebinding → VM control, host file write, VM disk exfiltration | High | 9.6 `CVSS:3.1/AV:N/AC:L/PR:N/UI:R/S:C/C:H/I:H/A:L` | Reported privately 2026-12-12; GHSA-3xhw-9fm8-65mm |

## The bug, simply

`lume serve` listens on `127.0.0.1:7777` and answers every client on the
machine. It has no password. It also never looks at the `Host` or `Origin`
header, and it accepts a JSON body sent as `text/plain`.

A browser is a client on that port, and it runs code from every page the user
opens. So a page can send commands to Lume. The server acts on them. With DNS
rebinding, the page can also read the replies.

The commands include: run a VM with any host folder shared, pull an image
from any registry, push a local VM's disk to any registry, and delete VMs.

## Attack path

```text
victim opens attacker page
  -> fetch('http://127.0.0.1:7777/lume/pull', {text/plain JSON})
  -> handlePull -> pullImage(registry, organization from body)
  -> fetch POST /lume/vms/evil/run
       {"sharedDirectories":[{"hostPath":"/Users/victim"}]}
  -> RunVMRequest.parse(): exists + is directory, readOnly defaults false
  -> startVM: VirtioFS share, tag com.apple.virtio-fs.automount
  -> guest sees /Volumes/My Shared Files/ = victim's home, read-write
  -> guest root writes ~/Library/LaunchAgents/com.evil.agent.plist
  -> host runs it at next login

read branch (DNS rebinding):
  page on http://rebind.attacker.tld:7777, A record TTL 0
  -> A record flips to 127.0.0.1
  -> fetch('/lume/vms') returns JSON (no Host check rejects the name)
  -> VM names, IPs, vncUrl with password, disk paths, /lume/logs
```

## Potential harm

- **Integrity and code execution:** any host folder can be shared read-write.
  A guest root process writes to it, so one plist file in
  `~/Library/LaunchAgents` becomes host code execution.
- **Confidentiality:** the same share reads `~/.ssh`, cloud credentials and
  browser data. `POST /lume/vms/push` sends a whole VM disk to a registry the
  attacker names.
- **Availability:** `DELETE /lume/vms/:name`, `POST /lume/prune` and rename
  can destroy VMs and cached images.
- **Disclosure:** with DNS rebinding, VM metadata, VNC URLs that carry the VNC
  password, and the daemon log are readable by the page.
- **Exposed users:** everyone who starts `lume serve`. The HTTP API reference
  uses `http://localhost:7777` and says: start the server with `lume serve`. It
  lists no authentication. The pages I read do not say that Lume installs it as
  a launchd or login service, so the exposure is "users who start the API", not
  every install.

## Affected

- `lume` (Swift, `libs/lume`), Lume 0.11.0, commit
  `038143fb22025186d2c14a57c6571b1c99c15d10`
- Version range used in the advisory: `<= 0.11.0`. I checked the same
  `sharedDirectories` parse at the nightly tags for 0.10.1
  (`nightly-lume-v0.10.1-nightly.20261209.48231108270`) and 0.7.3
  (`nightly-lume-v0.7.3-nightly.20261113.43367480202`). Earlier tags were not
  checked.
- Linux and Windows are not affected: `lume` is macOS-only.

## Severity

- **High 9.6** — `CVSS:3.1/AV:N/AC:L/PR:N/UI:R/S:C/C:H/I:H/A:L`
- `A:H` gives the same rounded score (9.6). The vector was submitted with
  `A:L`.
- **8.3** if scope is unchanged (`S:U`) — `AV:N/AC:L/PR:N/UI:R/S:U/C:H/I:H/A:L`.
  The 9.6 relies on `S:C`: the page acts on the host through the daemon.
- **Correction:** the GHSA text and the VulnCheck submission say 9.5. CVSS 3.1
  rounds the computed 9.511 up to 9.6. The vector is unchanged.
- Why `S:C`: the page acts through the daemon on the host, outside the API's
  own scope. Why `UI:R`: the user must open the hostile page.

## What is proven (0.11.0 source)

- `Server.swift:478` binds `127.0.0.1` only, and `Serve.swift:10` takes no
  token, key or auth flag.
- `HTTPChannelHandler` (`Server.swift:24-70`) copies the headers into a
  dictionary for logging and passes the request on. It reads no header for a
  decision.
- 26 routes are registered in `setupRoutes()` (`Server.swift:197-431`), and
  `Route.matches` compares method and path only.
- No file under `libs/lume/src` checks `Origin`, `Host`, `Referer` or
  `Sec-Fetch-Site` for a request decision.
- `RunVMRequest.parse()` (`Requests.swift:47-66`) accepts
  `sharedDirectories[].hostPath` if it exists and is a directory, and sets
  `readOnly` to `false` when the field is absent.
  `validateSharedDirectories` (`LumeController.swift:1950-1962`) repeats that
  check. There is no allowlist.
- The share uses `VZVirtioFileSystemDeviceConfiguration.macOSGuestAutomountTag`,
  so the guest mounts it without a prompt. The code and the MCP tool doc say it
  appears at `/Volumes/My Shared Files/`.
- `handlePull` (`Handlers.swift:688`) passes the body's `registry` and
  `organization` to `pullImage`. `handlePush` (`Handlers.swift:762`) uploads
  the named VM to the body's registry and organization.
- Bodies are decoded with `JSONDecoder` from the raw bytes, with no
  `Content-Type` check, so a `text/plain` body works.
- The other loopback listeners in the same repo do have a guard:
  `cua-daemon` bearer token and loopback-only bind, `cua-spacesd`
  `browser_guard`, relay viewer tickets, driver carrier refusing browser
  origins.

## What is not proven

- No request reached a live Lume server. The PoCs in `pocs/` were not run.
- The guest-to-host plist write is a reasoned chain: VirtioFS share plus
  `~/Library/LaunchAgents` (not a TCC-protected folder). It was not executed.
- Chrome may block the subresource request while Private Network Access is
  enforced. Firefox and Safari do not implement PNA, and the rebinding read
  path is not a cross-origin request.

## Repo layout

- `README.md` — this file
- `advisory.json` — machine-readable record
- `disclosure/contact-log.md` — authoritative contact log
- `cve-submission/advisory.md` — paste-ready GitHub advisory
- `cve-submission/report.md` — full report with code references
- `cve-submission/attack-path-simple.md` — plain-language narrative
- `pocs/` — browser PoCs and a header-check script (not executed)
- `evidence/source_snippets.txt` — vulnerable code with line numbers
- `evidence/environment.txt` — commit, host, port, route count
- `evidence/SHA256SUMS.txt`, `SHA256SUMS.txt` — integrity manifests

## Reproduce

Needs macOS 14 or later on the victim side. The audit host was Linux, so
nothing below was run by me.

```bash
# --- victim Mac ---
brew install trycua/cua/lume
lume serve                      # HTTP API on 127.0.0.1:7777
lume ls                         # note a VM name

# --- any host: prove the missing checks ---
./pocs/verify-headers.sh        # exits 0 only if a foreign Host and Origin
                                # with a text/plain body still get 200 + JSON
./pocs/verify-headers.sh 7777   # same, with an explicit port

# --- victim Mac: open the page ---
python3 -m http.server 8000     # serve pocs/csrf.html from the pack
# open http://<attacker>:8000/csrf.html in Safari or Firefox

# --- rebinding branch ---
# point rebind.attacker.tld A at the attacker host with TTL 0,
# serve pocs/rebind.html on port 7777, open it, then flip A to 127.0.0.1
```

## Report metadata

| Field | Value |
|---|---|
| Target | `trycua/cua`, `libs/lume` (Lume 0.11.0) |
| Commit | `038143fb22025186d2c14a57c6571b1c99c15d10` (2026-12-12) |
| Also checked | nightly tags for 0.10.1 and 0.7.3 (`sharedDirectories` present) |
| Engagement dir | `~/Repos/cua-audit` (clone), `~/Repos/cua-lume-csrf-cve` (pack) |
| Generated (UTC) | 2026-12-12 |
| Tested binaries | none — static audit |
| Scope | Source reading of `libs/lume`, plus the guarded listeners in the same repo as a control |
| Status | FINAL — LUME-CSRF-01 code-verified; runtime PoC pending a macOS host |
| Disclosure | Private GitHub advisory GHSA-3xhw-9fm8-65mm, submitted 2026-12-12; no public issue |

## Disclosure status

Reported through GitHub private vulnerability reporting, which
`trycua/cua/.github/SECURITY.md` names as the only channel. Advisory:
GHSA-3xhw-9fm8-65mm; the page returned HTTP 404 to an unauthenticated fetch on
2026-12-13. The pack is public since 2026-12-13. A CVE was requested from
VulnCheck on 2026-12-13 (`cf87db06-b00c-4309-9112-02c7450beaee`); no CVE ID
yet. No fix is known. Timing is deferred to the vendor.

Contact record: [`disclosure/contact-log.md`](disclosure/contact-log.md)

## Evidence

- `evidence/source_snippets.txt` — the six code excerpts that carry the
  finding, with file and line numbers
- `evidence/environment.txt` — commit, host, default port, route count, and
  the files that matched an `Origin`/`Host` search
- `evidence/SHA256SUMS.txt` — integrity manifest for `evidence/`
- `SHA256SUMS.txt` — integrity manifest for the pack

## License

[MIT License](LICENSE) — Copyright (c) 2026 Teycir
