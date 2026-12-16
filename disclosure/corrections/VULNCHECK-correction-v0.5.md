# Draft correction to VulnCheck submission cf87db06-b00c-4309-9112-02c7450beaee (v0.5)

Status: **draft — not sent.** Use only after the reporter chooses to send it,
and only after reviewing the final runtime evidence. Original request:
2026-12-13. Keep the original submission history.

---

Subject: LUME-CSRF-01 correction for submission cf87db06-b00c-4309-9112-02c7450beaee

Hello,

I am submitting a correction for my CVE request for LUME-CSRF-01 (submission
`cf87db06-b00c-4309-9112-02c7450beaee`, sent 2026-12-13).

The original request used:
- Affected version: `lume <= 0.11.0`
- CVSS: 9.6 `CVSS:3.1/AV:N/AC:L/PR:N/UI:R/S:C/C:H/I:H/A:L`
- Evidence: static source audit of Lume 0.11.0, commit `038143f`

Updated values in v0.5:
- Affected version wording: **fully audited version: Lume 0.11.0** (commit
  `038143f`). The same relevant code pattern was also observed in selected
  nightly builds (0.10.1 and 0.7.3 tags); the complete affected-version range
  has not been established.
- Proposed CVSS: **8.3** `CVSS:3.1/AV:N/AC:L/PR:N/UI:R/S:U/C:H/I:H/A:L`.
  This is provisional; do not treat it as final until runtime tests show the
  impact. The original `S:C` score is not recommended because Lume and host
  files share the user's authority. Confidentiality and integrity impact
  metrics remain worst-case assumptions until runtime tests are done.
- Title wording: "Lume HTTP API lacks authentication and browser-origin
  protections, potentially enabling cross-origin VM control."
- CWE: CWE-306 (missing authentication) is the primary candidate; CWE-346 is
  the browser-origin validation weakness; CWE-352 is kept as the potential
  browser attack mechanism; CWE-73 covers the host path control.
- Evidence boundary: the missing `Host`/`Origin`/`Content-Type` checks,
  missing authentication, and acceptance of arbitrary existing directories in
  `sharedDirectories` are source-confirmed. Browser CSRF, DNS rebinding,
  guest-to-host write and host code execution are **not runtime-verified**.
  The audit host was Linux; no macOS host was available.
- Browser precondition update: Chrome 142+ and Firefox 153+ have Local
  Network Access permission controls for public pages reaching loopback, and
  need a secure context (HTTPS with a trusted certificate). Safari must be
  tested separately. A browser local-network permission prompt is not approval
  of a VM operation.
- Test correction: T1 uses read-only `GET /lume/vms`; `POST /lume/vms` is the
  VM creation endpoint and is not a safe probe. T2 uses
  `POST /lume/vms/<test-vm>/stop` on a disposable VM. Filesystem tests cover a
  world-writable temp directory (T3a-1) and a restricted test-user directory
  (T3a-2). The browser page is a manual validation harness, not a drive-by
  exploit.
- Disclosure status: vendor advisory `GHSA-3xhw-9fm8-65mm` is still in triage
  with no comments and no CVE ID. No stable upstream fix is known as of
  2026-12-16; `main` `65c84a9` and the 0.11.1 nightly still have the pattern.

Updated pack: https://github.com/Teycir/cua-lume-csrf-cve

Thank you.

Teycir
