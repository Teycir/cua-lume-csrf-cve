# submission/vulncheck — LUME-CSRF-01

CVE request package for VulnCheck.

- **Report repo:** https://github.com/Teycir/cua-lume-csrf-cve (**private** —
  flip public at coordinated disclosure; VulnCheck can be given access or the
  repo made public after vendor acknowledgement)
- **Vendor advisory:** GHSA `GHSA-3xhw-9fm8-65mm` (trycua/cua, submitted
  2026-12-12, private/triage)
- **Status:** awaiting VulnCheck/CNA outcome and vendor acknowledgement

## Files

- `form-answers.md` — paste-ready value for every web-form field
- `details-LUME-CSRF-01.md` — Vulnerability Details body (severity, repro, PoC)
- `timeline.md` — UTC disclosure timeline
- `SHA256SUMS` — integrity of this directory

## Send gate

Vendor contact is done (GHSA, 2026-12-12). No acknowledgement window has been
stated; timing is deferred to the vendor — no fixed-day embargo is proposed.
Important honesty note carried into every VulnCheck field: this is a **static
source-audit finding** — no runtime PoC was executed (Lume needs macOS; audit
host was Linux). Do not let VulnCheck or the vendor believe otherwise.
