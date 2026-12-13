# Disclosure contact log — cua / lume LUME-CSRF-01

Target: `trycua/cua` @ `038143fb22025186d2c14a57c6571b1c99c15d10` (Lume 0.11.0).
Channel: GitHub private vulnerability reporting, per `trycua/cua/.github/SECURITY.md`
(no security email is published; public issues are not allowed for reports).

| # | Contact | Address | Purpose | Status | Date (UTC) | Reference |
|---|---------|---------|---------|--------|------------|-----------|
| 1 | VulnCheck (CVE request) | VulnCheck portal | CVE assignment request: LUME-CSRF-01 | sent | 2026-12-13 | Submission ID `cf87db06-b00c-4309-9112-02c7450beaee` |
| 2 | trycua GitHub security | `github.com/trycua/cua/security/advisories/new` | Private advisory: LUME-CSRF-01 | submitted | 2026-12-12 (time not recorded) | **GHSA-3xhw-9fm8-65mm** — <https://github.com/trycua/cua/security/advisories/GHSA-3xhw-9fm8-65mm>. Fields: severity High, CVSS 9.5 `AV:N/AC:L/PR:N/UI:R/S:C/C:H/I:H/A:L` as submitted (correct score 9.6; see README), CWE-352/306/346/73, affected `<= 0.11.0`. The page returned HTTP 404 to an unauthenticated fetch when this pack was written, so the advisory is most likely still private. |
| 3 | — | — | Vendor acknowledgement | awaiting | — | — |

## Sent package

- Text: [`../cve-submission/advisory.md`](../cve-submission/advisory.md)
- Full report: [`../cve-submission/report.md`](../cve-submission/report.md)
- Evidence: [`../evidence/source_snippets.txt`](../evidence/source_snippets.txt),
  [`../evidence/environment.txt`](../evidence/environment.txt)

## Vendor expectations

- `SECURITY.md` names GitHub private reporting as the channel. Nothing else is
  published, so no email was sent.
- No acknowledgement window is defined by the project. Timing stays flexible
  and goes to the vendor.

## Watch items

- [ ] Vendor acknowledgement on GHSA-3xhw-9fm8-65mm
- [ ] Advisory published, CVE ID assigned (vendor decision)
- [ ] Fix release — re-read `Server.swift` and the request types, then update
      this pack
- [ ] Runtime PoC on a macOS host: header check, CSRF page, rebinding page
- [ ] Disclosure timing — defer to the vendor; no fixed-day embargo
