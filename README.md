# Lume HTTP API lacks authentication and browser-origin protections, potentially enabling cross-origin VM control

`cua-lume-csrf-cve` — LUME-CSRF-01 proof pack (v0.5)

CVE submission pack for a design flaw in
[trycua/cua](https://github.com/trycua/cua) `libs/lume`: the `lume serve`
HTTP API on `127.0.0.1:7777` has no authentication requirement and no `Host`,
`Origin` or `Content-Type` check.

Source confirms that the API accepts requests without authentication or
browser-origin validation. A cross-origin browser request using a
`text/plain` body is technically plausible. Actual delivery depends on
browser Local Network Access protections (see [Browser delivery](#browser-delivery)),
and successful unauthorized VM control remains subject to tests T1 and T2.

Code-verified against `trycua/cua` @ `038143fb22025186d2c14a57c6571b1c99c15d10`
(2026-12-12, Lume 0.11.0).

**Environment limit: the audit host is Linux, and no macOS host was
available.** Lume runs only on macOS with Apple's Virtualization framework,
so the server was not started and no runtime test was possible. Every claim
below comes from reading the source unless marked otherwise.

This is v0.5 (2026-12-16). It applies the v0.5 review corrections:

- uses a claim-safe title that says "potentially enabling";
- makes CWE-306 (missing authentication) primary and explains CWE-352 as the browser attack mechanism;
- strengthens T3a-2 permission checks (owner, group, mode, effective UID, writable check);
- labels the browser PoC as a manual validation harness, not a drive-by exploit;
- uses "fully audited version" wording for Lume 0.11.0; the complete affected range is not established;
- keeps CVSS 8.3 **provisional**; do not submit a CVSS revision or corrections before runtime evidence.

## Contents

- [Contents](#contents)
- [Timeline](#timeline)
- [Vulnerabilities found](#vulnerabilities-found)
- [The bug, simply](#the-bug-simply)
- [Browser delivery](#browser-delivery)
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
| 2026-12-13 | Upstream re-check: `main` = `35a52b1` still had no `Origin`/`Host`/`Sec-Fetch` check, the `sharedDirectories` parse was unchanged, 26 routes. A `0.11.1` nightly existed; no stable fix. Static check only. | [`evidence/upstream_status_20261213.txt`](evidence/upstream_status_20261213.txt) |
| 2026-12-16 | v0.2 revision: affected version narrowed to 0.11.0; proposed CVSS 8.3 (`S:U`); proven facts separated from hypotheses; runtime test kit added. | [`pocs/runtime/README.md`](pocs/runtime/README.md) |
| 2026-12-16 | Upstream re-check: `main` = `65c84a9` and tag `nightly-lume-v0.11.1-nightly.20261213.49068277320` still have no browser guard; no stable fix. GHSA still `triage`, no comments, no CVE ID. Static check only. | [`evidence/upstream_status_20261216.txt`](evidence/upstream_status_20261216.txt) |
| 2026-12-16 | v0.3 revision: browser Local Network Access assumptions updated; HTTPS test origin required; HTTP API-driven T3 test added; DNS rebinding marked secondary; provisional CVSS caveats added; correction drafts prepared (not sent). | [`evidence/browser-behavior-20261216.txt`](evidence/browser-behavior-20261216.txt) · [`disclosure/corrections/`](disclosure/corrections/) |
| 2026-12-16 | v0.4 revision: T1 corrected from `POST /lume/vms` (VM creation) to read-only `GET /lume/vms`; browser page supports GET/POST; T3a split into T3a-1 and T3a-2; results template added; CSRF probe is now non-destructive. | [`pocs/runtime/README.md`](pocs/runtime/README.md) · [`pocs/runtime/results-template.md`](pocs/runtime/results-template.md) |
| 2026-12-16 | v0.5 revision: claim-safe title; CWE-306 made primary with CWE role notes; T3a-2 permission checks added; browser PoC labelled as a manual validation harness; affected wording changed to "fully audited version" with range not established. | [`pocs/runtime/README.md`](pocs/runtime/README.md) · [`evidence/browser-behavior-20261216.txt`](evidence/browser-behavior-20261216.txt) |

## Vulnerabilities found

| ID | Vulnerability | Severity | CVSS 3.1 (provisional) | Status |
|---|---|---|---|---|
| LUME-CSRF-01 | `lume serve` loopback HTTP API lacks authentication and browser-origin protections, potentially enabling cross-origin VM control; browser CSRF and DNS rebinding are not runtime-verified; host file write and host code execution are potential | High (provisional) | 8.3 `CVSS:3.1/AV:N/AC:L/PR:N/UI:R/S:U/C:H/I:H/A:L` | Static finding; reported privately 2026-12-12; GHSA-3xhw-9fm8-65mm |

The original GHSA and VulnCheck submission used `S:C` and score 9.6
(`CVSS:3.1/AV:N/AC:L/PR:N/UI:R/S:C/C:H/I:H/A:L`). The 9.6 score is now
treated as a historical submission, not the recommended score; see
[Severity](#severity).

### CWE classification (v0.5)

| CWE | Role |
|---|---|
| CWE-306 | Primary candidate: missing authentication for a critical function. The API has no token or session requirement, and loopback binding is not authentication. |
| CWE-346 | Browser-origin validation weakness; the HTTP layer does not check `Origin`, `Sec-Fetch-Site` or `Host`. |
| CWE-352 | Potential attack mechanism (cross-site request forgery). The API does not rely on ambient browser session credentials, so a reviewer may not treat this as classic CSRF; keep it as the browser attack mechanism, not the only underlying weakness. |
| CWE-73 | External control of host path through `sharedDirectories`. |

## The bug, simply

`lume serve` listens on `127.0.0.1:7777` and answers every client on the
machine. It has no password requirement. It also never looks at the `Host` or
`Origin` header, and it accepts a JSON body sent as `text/plain`.

The browser is a client on that port. The source shows the server would act
on commands from a page if the browser delivers them. Current browsers may
ask for local-network permission first, so delivery is not guaranteed. With
DNS rebinding, the page could also read replies, but that is a secondary path
and is also unverified.

The commands include: run a VM with any host folder shared, pull an image
from any registry, push a local VM's disk to any registry, and delete VMs.

The source shows this path is open. It does not yet show that a specific
browser on macOS completes the cross-origin request or the rebinding step.

## Browser delivery

The v0.2 text said Firefox and Safari did not implement Private Network
Access (PNA). That is outdated. Update the assumptions before testing:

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
VM operation. The attacker page must also be served from an **HTTPS origin
with a valid certificate that the browser trusts**; plain HTTP is not a valid
test origin for current browsers. Delivery depends on the browser version,
the prompt state (denied, granted, or no prompt), and the browser's network
rules. For T1, record one of three outcomes for each browser: blocked before
reaching Lume; delivered after permission is granted; delivered without a
permission prompt. See [`evidence/browser-behavior-20261216.txt`](evidence/browser-behavior-20261216.txt).

**Manual validation harness, not a drive-by exploit:** the browser page in
this pack requires the tester to open the page, set the request, click
**Send request**, and confirm the JavaScript dialog for state-changing paths.
Keep these controls. Claiming a drive-by attack needs separate evidence that a
malicious page runs the request automatically when a victim visits it. Keep
these events separate: victim opens attacker page; browser grants local-network
permission if required; page initiates the API request; Lume performs the
operation.

## Attack path

Labels show what supports each step.

```text
[source-supported server path; browser delivery not runtime-verified]
victim opens attacker page on an HTTPS origin
  -> browser may ask local-network permission first
  -> fetch('http://127.0.0.1:7777/lume/pull', {text/plain JSON})
  -> handlePull -> pullImage(registry, organization from body)
  -> fetch POST /lume/vms/evil/run
       {"sharedDirectories":[{"hostPath":"/Users/victim"}]}
  -> RunVMRequest.parse(): exists + is directory, readOnly defaults false
  -> startVM: VirtioFS share, tag com.apple.virtio-fs.automount
  -> guest can see /Volumes/My Shared Files/ = victim's home

[hypothesized; not yet executed]
  -> guest writes ~/Library/LaunchAgents/com.evil.agent.plist
  -> host runs it at next login (host code execution)

[secondary path; unverified browser step]
read branch (DNS rebinding):
  page on http://rebind.attacker.tld:7777, A record TTL 0
  -> A record flips to 127.0.0.1 (browser DNS pinning and LNA may block)
  -> fetch('/lume/vms') returns JSON if the browser accepts the transition
  -> VM names, IPs, vncUrl with password, disk paths, /lume/logs
```

DNS rebinding is a secondary path. TTL 0 does not guarantee that the browser
re-resolves or accepts the loopback destination. Do not make the CVE depend on
DNS rebinding; test the simpler CSRF path first.

## Potential harm

These are potential consequences of the source-level flaw. The runtime chain
has not been demonstrated.

- **Host file access and modification (potential):** any host folder can be
  requested as a read-write share. Whether a guest can write through Apple's
  VirtioFS share is covered by runtime tests T3a-1, T3a-2 and T3b; it is not proven.
- **Host code execution (hypothesized):** the plist chain depends on three
  unverified steps: the attacker image runs its payload at startup, guest
  writes through VirtioFS succeed, and macOS accepts and runs the LaunchAgent.
  T4 is optional for the core finding.
- **Confidentiality (potential):** the share could read `~/.ssh`, cloud
  credentials and browser data. `POST /lume/vms/push` asks the server to send
  a whole VM disk to a registry the attacker names; submitting the request
  does not prove successful exfiltration.
- **Availability:** `DELETE /lume/vms/:name`, `POST /lume/prune` and rename
  could destroy VMs and cached images; this is source-supported but not
  runtime-tested in a browser.
- **Disclosure (potential, secondary):** with DNS rebinding, VM metadata, VNC
  URLs that carry the VNC password, and the daemon log could be readable by
  the page.
- **Exposed users:** everyone who starts `lume serve`. The HTTP API reference
  uses `http://localhost:7777` and says to start it with `lume serve`. It
  lists no authentication. The pages read do not say Lume installs it as a
  launchd or login service, so exposure is "users who start the API", not
  every install.

## Affected

- **Fully audited version: Lume 0.11.0**, commit
  `038143fb22025186d2c14a57c6571b1c99c15d10`. The complete affected-version
  range has not been established.
- The same relevant code pattern was also observed in selected nightly
  builds: the nightly tags for 0.10.1
  (`nightly-lume-v0.10.1-nightly.20261209.48231108270`) and 0.7.3
  (`nightly-lume-v0.7.3-nightly.20261113.43367480202`). Those are not full
  audits, and earlier tags were not checked. Do not claim `lume <= 0.11.0`
  without that extra verification.
- Upstream check on 2026-12-16 found the same pattern on `main` `65c84a9` and
  on the 0.11.1 nightly tag; no stable fix is available.
- Linux and Windows are not affected: `lume` is macOS-only.

## Severity

**Provisional score for v0.5:**

- **High 8.3** — `CVSS:3.1/AV:N/AC:L/PR:N/UI:R/S:U/C:H/I:H/A:L`

| Metric | Value | Reason |
|---|---|---|
| AV | N | Remote web page |
| AC | L | No special exploit conditions assumed |
| PR | N | No Lume credentials |
| UI | R | Victim must open the hostile page; a browser permission prompt may also appear |
| S | U | Lume and the host run with the user's authority; a scope boundary is not established |
| C | H | Potential access to sensitive host files; not demonstrated |
| I | H | Potential unauthorized host-file modification; not demonstrated |
| A | L | VM disruption and deletion |

This score is **not final**. Two caveats:

- **C:H and I:H are worst-case assumptions.** An accepted `push` request does
  not prove that data left the host, and an accepted VM-control request does
  not prove high integrity impact. If T2 succeeds but T3 fails, lower the
  impact metrics to match what was shown. For example, VM control alone may
  not justify `C:H`/`I:H`.
- **UI:R may need review.** If browser local-network permission is required,
  the victim must both open the page and grant permission (or the browser must
  allow the request without a prompt). Record that in T1 and T2, then reassess
  user interaction.

Why not 9.6: the original submission used `S:C`. A remote page causing an
action on the host does not by itself create a new security authority. `9.6`
becomes defensible only if a genuine scope boundary is shown. The original
GHSA and VulnCheck text is recorded as submitted (text said 9.5 from rounding;
GitHub API shows score 9.6 for the `S:C` vector).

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
- At `main` `65c84a9` (2026-12-16 check) the same guard is still absent; see
  [`evidence/upstream_status_20261216.txt`](evidence/upstream_status_20261216.txt).

## What is not proven

| Claim | Status |
|---|---|
| Missing `Host`, `Origin` and `Content-Type` checks | Source-supported |
| Missing authentication | Source-supported |
| Writable shared directory and `text/plain` JSON acceptance | Source-supported |
| Browser CSRF request on macOS | Not runtime-verified (T1, T2) |
| Unauthorized VM operation from a browser | Not runtime-verified (T2) |
| DNS rebinding read path | Not runtime-verified; secondary path |
| Browser delivery outcome under current Chrome/Firefox/Safari LNA rules | Not runtime-verified; record one of three outcomes per browser |
| Guest-to-host write through HTTP API, world-writable temp dir | Not runtime-verified (T3a-1) |
| Guest-to-host write through HTTP API, restricted test-user dir | Not runtime-verified (T3a-2) |
| Guest-to-host write through the CLI share | Not runtime-verified (T3b) |
| Host code execution through a LaunchAgent | Not runtime-verified (T4; optional) |

- No request reached a live Lume server. The PoCs in `pocs/` were not run.
- The audit host is Linux and no macOS host was available.
- Chrome and Firefox now use Local Network Access permission prompts; Safari
  must be tested separately. Plain HTTP is not a valid test origin.
- The guest-to-host plist write is a reasoned chain: VirtioFS share plus
  `~/Library/LaunchAgents` (not a TCC-protected folder). It was not executed.

## Repo layout

- `README.md` — this file
- `advisory.json` — machine-readable record
- `disclosure/contact-log.md` — authoritative contact log
- `disclosure/corrections/` — draft GHSA and VulnCheck corrections (not sent)
- `cve-submission/advisory.md` — revised paste-ready GitHub advisory (v0.5)
- `cve-submission/report.md` — full report with code references (v0.5)
- `cve-submission/attack-path-simple.md` — plain-language narrative
- `pocs/` — browser PoCs and a header-check script (not executed)
- `pocs/runtime/` — macOS runtime validation protocol and test files (not executed)
- `pocs/runtime/guest-write-api-test.sh` — HTTP API T3a tests (default T3a-1 world-writable; `--restricted` for T3a-2)
- `pocs/runtime/guest-write-test.sh` — CLI baseline T3b test
- `pocs/runtime/results-template.md` — results template for raw runtime logs
- `evidence/source_snippets.txt` — vulnerable code with line numbers
- `evidence/environment.txt` — commit, host, port, route count
- `evidence/browser-behavior-20261216.txt` — browser LNA notes and sources
- `evidence/upstream_status_20261213.txt`, `evidence/upstream_status_20261216.txt` — upstream checks
- `evidence/SHA256SUMS.txt`, `SHA256SUMS.txt` — integrity manifests

## Reproduce

**No macOS host was available.** The audit host is Linux. Lume needs macOS
14 or later with Apple's Virtualization framework, so nothing below was run
by me and this pack contains no runtime result.

```bash
# --- victim Mac ---
brew install trycua/cua/lume
lume serve                      # HTTP API on 127.0.0.1:7777
lume ls                         # note a VM name

# --- any host: prove the missing checks ---
./pocs/verify-headers.sh        # exits 0 only if a foreign Host and Origin
                                # with a text/plain body still get 200 + JSON
./pocs/verify-headers.sh 7777   # same, with an explicit port
```

`verify-headers.sh` uses `curl`; it proves server behavior, not browser
exploitability.

For browser tests, serve the test page from an **HTTPS origin with a valid
certificate that the browser trusts**, not plain HTTP. Test Chrome, Firefox
and Safari separately in current versions, and record the local-network
permission prompt state. The independent macOS runtime tests are in
[`pocs/runtime/README.md`](pocs/runtime/README.md): T1 read-only browser
`GET /lume/vms`, T2 unauthorized VM operation, T3a-1/T3a-2 HTTP API
guest-to-host write, T3b optional CLI baseline, and T4 optional LaunchAgent
execution. Record results from raw logs in
[`pocs/runtime/results-template.md`](pocs/runtime/results-template.md).

The older `pocs/csrf.html` and `pocs/rebind.html` are kept as unexecuted
sketches. DNS rebinding is a secondary path; TTL 0 does not guarantee the
browser transition.

## Report metadata

| Field | Value |
|---|---|
| Target | `trycua/cua`, `libs/lume` (Lume 0.11.0) |
| Commit | `038143fb22025186d2c14a57c6571b1c99c15d10` (2026-12-12) |
| Also checked | nightly tags for 0.10.1 and 0.7.3 (`sharedDirectories` present) |
| Engagement dir | `~/Repos/cua-audit` (clone), `~/Repos/cua-lume-csrf-cve` (pack) |
| Generated (UTC) | 2026-12-12; revised 2026-12-16 (v0.5) |
| Tested binaries | none — static audit |
| Host environment | Linux audit host; no macOS host available |
| Scope | Source reading of `libs/lume`, plus the guarded listeners in the same repo as a control |
| Status | v0.5 — LUME-CSRF-01 code-verified; runtime validation pending a macOS host |
| Disclosure | Private GitHub advisory GHSA-3xhw-9fm8-65mm, submitted 2026-12-12; no public issue |

## Disclosure status

Updated 2026-12-16.

- Reported through GitHub private vulnerability reporting, which
  `trycua/cua/.github/SECURITY.md` names as the only channel. Advisory:
  **GHSA-3xhw-9fm8-65mm**. GitHub API state: `triage`; 0 comments; no CVE ID;
  last update 2026-12-12T22:41:29Z. The advisory is not public.
- The pack is public since 2026-12-13.
- A CVE was requested from VulnCheck on 2026-12-13
  (`cf87db06-b00c-4309-9112-02c7450beaee`); no CVE ID yet.
- Upstream on 2026-12-16: `main` `65c84a9` and the 0.11.1 nightly still have
  the pattern. No stable fix is known. Timing is deferred to the vendor.
- The v0.2–v0.5 corrections (CVSS 8.3 provisional, affected version wording,
  browser LNA update, T1 endpoint correction, CWE/title update) have **not**
  been sent to the vendor or VulnCheck yet. Drafts are in [`disclosure/corrections/`](disclosure/corrections/).
  Review the final runtime evidence before sending them.

Contact record: [`disclosure/contact-log.md`](disclosure/contact-log.md)

## Evidence

- `evidence/source_snippets.txt` — the six code excerpts that carry the
  finding, with file and line numbers
- `evidence/environment.txt` — commit, host, default port, route count, and
  the files that matched an `Origin`/`Host` search
- `evidence/browser-behavior-20261216.txt` — current Chrome/Firefox/Safari
  Local Network Access notes and sources
- `evidence/upstream_status_20261213.txt`, `evidence/upstream_status_20261216.txt`
  — upstream re-checks
- `evidence/SHA256SUMS.txt` — integrity manifest for `evidence/`
- `SHA256SUMS.txt` — integrity manifest for the pack

## License

[MIT License](LICENSE) — Copyright (c) 2026 Teycir
