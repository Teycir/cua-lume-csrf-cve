# Disclosure contact log — cua / lume LUME-CSRF-01

Target: `trycua/cua` @ `038143fb22025186d2c14a57c6571b1c99c15d10` (Lume 0.11.0).
Channel: GitHub private vulnerability reporting, per `trycua/cua/.github/SECURITY.md`
(no security email is published; public issues are not allowed for reports).

| # | Contact | Address | Purpose | Status | Date (UTC) | Reference |
|---|---------|---------|---------|--------|------------|-----------|
| 1 | VulnCheck (CVE request) | VulnCheck portal | CVE assignment request: LUME-CSRF-01 | sent | 2026-12-13 | Submission ID `cf87db06-b00c-4309-9112-02c7450beaee` |
| 2 | trycua GitHub security | `github.com/trycua/cua/security/advisories/new` | Private advisory: LUME-CSRF-01 | submitted | 2026-12-12 (time not recorded) | **GHSA-3xhw-9fm8-65mm** — <https://github.com/trycua/cua/security/advisories/GHSA-3xhw-9fm8-65mm>. Fields as submitted: severity High, CVSS 9.5 `AV:N/AC:L/PR:N/UI:R/S:C/C:H/I:H/A:L` (GitHub API shows critical, score 9.6 for the `S:C` vector), CWE-352/306/346/73, affected `<= 0.11.0`. The page returned HTTP 404 to an unauthenticated fetch when this pack was written, so the advisory is not public. |
| 3 | — | — | Vendor acknowledgement | awaiting | — | — |

## Status re-check (2026-12-16)

- GitHub advisory API for `GHSA-3xhw-9fm8-65mm`: state `triage`, severity
  `critical`, score 9.6, vector
  `CVSS:3.1/AV:N/AC:L/PR:N/UI:R/S:C/C:H/I:H/A:L`, `cve_id` null, 0 comments,
  `updated_at` 2026-12-12T22:41:29Z. No vendor acknowledgement yet.
- VulnCheck submission `cf87db06-b00c-4309-9112-02c7450beaee`: no outcome
  recorded as of this check.
- Upstream `main` = `65c84a97cd518173aab66e9f4b4189cd1a353f92`
  (2026-12-15T08:28:41Z): no `Host`/`Origin`/`Referer`/`Sec-Fetch` check; the
  `sharedDirectories` parse is unchanged; 26 routes; bind `127.0.0.1`.
- Nightly tag `nightly-lume-v0.11.1-nightly.20261213.49068277320`
  (2026-12-13): same result. It is a nightly, not a stable security fix.
  Latest stable release remains `lume-v0.11.0`.
- Pack v0.2–v0.5 corrections (provisional CVSS 8.3 with `S:U`; affected version
  wording; browser Local Network Access update; T1 endpoint correction;
  CWE-306 primary/title update) have **not** been sent to the vendor or
  VulnCheck yet. Drafts are in
  [`corrections/GHSA-correction-v0.5.md`](corrections/GHSA-correction-v0.5.md)
  and
  [`corrections/VULNCHECK-correction-v0.5.md`](corrections/VULNCHECK-correction-v0.5.md).
  Review the final runtime evidence before sending them.

## Sent package

- Text: [`../cve-submission/advisory.md`](../cve-submission/advisory.md)
  (v0.3 revision; the submitted 2026-12-12 text used 9.6 and `<= 0.11.0`)
- Full report: [`../cve-submission/report.md`](../cve-submission/report.md)
- Evidence: [`../evidence/source_snippets.txt`](../evidence/source_snippets.txt),
  [`../evidence/environment.txt`](../evidence/environment.txt)
- Browser notes: [`../evidence/browser-behavior-20261216.txt`](../evidence/browser-behavior-20261216.txt)
- Runtime validation plan (not executed): [`../pocs/runtime/README.md`](../pocs/runtime/README.md)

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
- [ ] Runtime PoC on a macOS host: T1 read-only `GET /lume/vms` over HTTPS
      (Chrome, Firefox, Safari; record blocked / delivered after grant /
      delivered without prompt), T2 `POST /lume/vms/<test-vm>/stop`,
      T3a-1 world-writable temp dir, T3a-2 restricted test-user dir, T3b CLI
      baseline, T4 LaunchAgent; DNS rebinding read test as secondary path
- [ ] Send v0.5 correction to GHSA and VulnCheck (drafts prepared, not sent;
      review final evidence first)
- [ ] Re-score CVSS after T1–T3; lower `C:H`/`I:H` if impact is not shown;
      reassess `UI:R` if browser permission is required
- [ ] Disclosure timing — defer to the vendor; no fixed-day embargo
