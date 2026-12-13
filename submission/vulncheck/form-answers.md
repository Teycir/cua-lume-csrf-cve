# VulnCheck web form — field values (LUME-CSRF-01)

Source: <https://vulncheck.com/advisories/report>. Values are ready to paste.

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
| Tested versions | Lume 0.11.0, commit `038143fb22025186d2c14a57c6571b1c99c15d10` (2026-12-12); same `sharedDirectories` parse present at nightly tags for 0.10.1 and 0.7.3 |
| Coordinate disclosure | Yes — vendor already contacted via GHSA; timing flexible, deferred to vendor |
| Already reported to supplier? | Yes — GitHub private advisory `GHSA-3xhw-9fm8-65mm` submitted 2026-12-12 (private, no acknowledgement yet) |
| Previously requested CVE from MITRE without response | No |
| Already publicly disclosed? | Yes — the report repo is public: https://github.com/Teycir/cua-lume-csrf-cve (made public 2026-12-13); the vulnerability itself is only in a private GHSA |
| Generated with AI? | Yes — LLM assistant used for source analysis and report drafting; reporter performed the static audit and code-path tracing |
| Validated on production code? | **No** — static source audit only. Lume requires macOS + Apple Virtualization.framework; audit host was Linux, so no runtime PoC was executed. All claims are code-verified at `038143f`. |
| Shodan / Fofa query | N/A — loopback-only local service, no internet-facing fingerprint |
| Plan to publish on/after coordinated date? | Yes — report repo already public (2026-12-13); full disclosure follows the coordinated date |

## Request 1 — LUME-CSRF-01

- **VulnCheck submission ID:** `cf87db06-b00c-4309-9112-02c7450beaee` (submitted 2026-12-13)
- **Title:** `lume serve` loopback API has no Host/Origin/Content-Type check — CSRF and DNS rebinding drive VM control and host file write
- **Severity:** High, CVSS 3.1 9.6 `CVSS:3.1/AV:N/AC:L/PR:N/UI:R/S:C/C:H/I:H/A:L` — the submission page carried 9.5; the correct score is 9.6 (rounding). `S:U` gives 8.3, `A:H` still 9.6.
- **CWE:** CWE-352 (CSRF, primary), CWE-306, CWE-346, CWE-73
- **Affected component:** `libs/lume/src/Server/Server.swift` (`HTTPChannelHandler` `:24-70`, routes `:197-431`, bind `:478`), `libs/lume/src/Server/Requests.swift:47-66`, `libs/lume/src/Server/Handlers.swift:555,688,762`
- **Privileges:** none — any web page the user visits while `lume serve` runs (HTTP API on `127.0.0.1:7777`)
- **Details:** paste `details-LUME-CSRF-01.md`

## Vendor-contact wording

"Reported to the vendor on 2026-12-12 via GitHub private vulnerability
reporting — GHSA `GHSA-3xhw-9fm8-65mm` (still private/triage). No
acknowledgement window is defined by the project; timing is flexible and
deferred to the vendor's remediation capacity."

Do not claim an elapsed window — none exists yet.
