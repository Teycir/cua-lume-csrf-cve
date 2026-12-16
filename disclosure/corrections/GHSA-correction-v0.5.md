# Draft correction to GHSA-3xhw-9fm8-65mm (v0.5)

Status: **draft — not sent.** Use only after the reporter chooses to send it,
and only after reviewing the final runtime evidence. Original submission:
2026-12-12. Keep the original history; this is a correction, not a
replacement.

---

Subject: LUME-CSRF-01 correction and evidence update

Hello,

I am writing to correct two values in my original report for LUME-CSRF-01
(submitted 2026-12-12) and to clarify what is source-confirmed versus
runtime-unverified.

Original submission:
- Affected version: `lume <= 0.11.0`
- CVSS: 9.6 `CVSS:3.1/AV:N/AC:L/PR:N/UI:R/S:C/C:H/I:H/A:L`
- Evidence: static source audit of Lume 0.11.0, commit `038143f`

Corrections in v0.5 of the report:
- Affected version wording: **fully audited version: Lume 0.11.0** (commit
  `038143f`). The same relevant code pattern was also observed in selected
  nightly builds (0.10.1 and 0.7.3 tags); the complete affected-version range
  has not been established.
- Proposed CVSS: **8.3** `CVSS:3.1/AV:N/AC:L/PR:N/UI:R/S:U/C:H/I:H/A:L`.
  The original `S:C` score is withdrawn as the proposed score because Lume and
  the host files run under the user's authority; a scope boundary is not
  established. The 8.3 score is provisional; no CVSS revision should be
  treated as final until runtime tests show the impact.
- Title wording: "Lume HTTP API lacks authentication and browser-origin
  protections, potentially enabling cross-origin VM control."
- CWE: CWE-306 (missing authentication) is the primary candidate; CWE-346 is
  the browser-origin validation weakness; CWE-352 is kept as the potential
  browser attack mechanism; CWE-73 covers the host path control.
- Source-confirmed: `lume serve` listens on `127.0.0.1:7777` with no
  authentication requirement, and its HTTP layer does not check `Host`,
  `Origin`, `Referer`, `Sec-Fetch-Site` or `Content-Type`. `RunVMRequest`
  accepts any existing directory for `sharedDirectories`, with `readOnly`
  false by default.
- Not runtime-verified: browser delivery of a cross-origin request, DNS
  rebinding, guest-to-host filesystem writes, and host code execution via a
  LaunchAgent. The audit host is Linux and no macOS host was available.
- Browser changes: current Chrome (Local Network Access, Chrome 142+) and
  Firefox (Local Network Access defaults, Firefox 153+) can require a user
  permission prompt before a public page reaches loopback. The permission
  needs a secure context (HTTPS with a trusted certificate). Safari must be
  tested separately. This may change the practical attack preconditions and
  the user-interaction assessment.
- Test correction: the safe browser connectivity test (T1) uses read-only
  `GET /lume/vms`. `POST /lume/vms` is the VM creation endpoint and is not a
  safe probe. T2 uses `POST /lume/vms/<test-vm>/stop` on a disposable VM.
  Filesystem tests cover a world-writable temp directory (T3a-1) and a
  restricted test-user directory (T3a-2). The browser page is a manual
  validation harness, not a drive-by exploit.

The updated pack is at https://github.com/Teycir/cua-lume-csrf-cve. The original
GHSA remains private and in triage. No CVE ID is assigned. Disclosure timing
is still deferred to you.

Thank you.

Teycir
