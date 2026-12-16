# VulnCheck web form — field values (LUME-CSRF-01, v0.5)

Source: <https://vulncheck.com/advisories/report>. The request submitted on
2026-12-13 carried CVSS 9.6 (`S:C`) and `lume <= 0.11.0`. These values are
updated for a follow-up or correction. Correction draft:
`disclosure/corrections/VULNCHECK-correction-v0.5.md` (not sent; review final
evidence before sending).

## Shared fields

| Field | Value |
|---|---|
| Your name / credit | Teycir |
| Contact email | teycir@users.noreply.github.com |
| GitHub Username | Teycir |
| Reporting on behalf of | No — I discovered this myself |
| Vendor | trycua |
| Product | lume (`libs/lume` in the `trycua/cua` monorepo) — `lume serve` HTTP API |
| Product URL | https://github.com/trycua/cua |
| Tested versions | Lume 0.11.0, commit `038143fb22025186d2c14a57c6571b1c99c15d10` (2026-12-12); same `sharedDirectories` parse spot-checked at nightly tags for 0.10.1 and 0.7.3; earlier tags not checked |
| Coordinate disclosure | Yes — vendor already contacted via GHSA; timing flexible, deferred to vendor |
| Already reported to supplier? | Yes — GitHub private advisory `GHSA-3xhw-9fm8-65mm` submitted 2026-12-12 (still `triage`, no comments, no acknowledgement as of 2026-12-16) |
| Previously requested CVE from MITRE without response | No |
| Already publicly disclosed? | Yes — the report repo is public: https://github.com/Teycir/cua-lume-csrf-cve (made public 2026-12-13); the vulnerability itself is only in a private GHSA |
| Generated with AI? | Yes — LLM assistant used for source analysis and report drafting; reporter performed the static audit and code-path tracing |
| Validated on production code? | **No** — static source audit only. Lume requires macOS + Apple Virtualization.framework; the audit host is Linux and no macOS host was available, so no runtime PoC was executed. All claims are code-verified at `038143f`. Browser CSRF, DNS rebinding, guest-to-host write and host code execution are not runtime-verified. |
| Shodan / Fofa query | N/A — loopback-only local service, no internet-facing fingerprint |
| Plan to publish on/after coordinated date? | Yes — report repo already public (2026-12-13); full disclosure follows the coordinated date |

## Request 1 — LUME-CSRF-01

- **VulnCheck submission ID:** `cf87db06-b00c-4309-9112-02c7450beaee` (submitted 2026-12-13)
- **Title:** Lume HTTP API lacks authentication and browser-origin protections, potentially enabling cross-origin VM control
- **Severity (proposed v0.5, provisional):** High, CVSS 3.1 8.3 `CVSS:3.1/AV:N/AC:L/PR:N/UI:R/S:U/C:H/I:H/A:L`. The submitted version used 9.6 `CVSS:3.1/AV:N/AC:L/PR:N/UI:R/S:C/C:H/I:H/A:L` (text carried 9.5 from rounding). `S:U` is proposed because Lume and host files share the user's authority. `C:H`/`I:H` are worst-case assumptions, not demonstrated.
- **CWE:** CWE-306 (primary: missing authentication), CWE-346 (browser-origin validation), CWE-352 (potential browser attack mechanism), CWE-73 (host path control)
- **Affected component:** `libs/lume/src/Server/Server.swift` (`HTTPChannelHandler` `:24-70`, routes `:197-431`, bind `:478`), `libs/lume/src/Server/Requests.swift:47-66`, `libs/lume/src/Server/Handlers.swift:555,688,762`
- **Fully audited version:** Lume 0.11.0. The same relevant code pattern was also observed in selected nightly builds; the complete affected-version range has not been established.
- **Privileges:** none — any web page the user visits while `lume serve` runs (HTTP API on `127.0.0.1:7777`); browser delivery not runtime-verified. Safe T1 connectivity test uses read-only `GET /lume/vms`; `POST /lume/vms` is the VM creation endpoint and must not be used as a probe. The browser PoC is a manual validation harness (tester clicks Send and confirms the dialog), not a drive-by exploit.
- **Browser notes:** Chrome 142+ and Firefox 153+ use Local Network Access permission prompts for public pages reaching loopback; the permission needs a secure context (HTTPS with a trusted certificate). Safari must be tested separately. A browser local-network permission prompt is not approval of a VM operation.
- **Details:** paste `details-LUME-CSRF-01.md`

## Vendor-contact wording

"Reported to the vendor on 2026-12-12 via GitHub private vulnerability
reporting — GHSA `GHSA-3xhw-9fm8-65mm` (still in triage as of 2026-12-16,
no comments, no CVE ID). No acknowledgement window is defined by the project;
timing is flexible and deferred to the vendor's remediation capacity."

Do not claim an elapsed window — none exists yet.

## Upstream status (2026-12-16)

`main` `65c84a97cd518173aab66e9f4b4189cd1a353f92` and nightly tag
`nightly-lume-v0.11.1-nightly.20261213.49068277320` still lack a browser
guard. Latest stable release is `lume-v0.11.0`; no stable fix is available.
