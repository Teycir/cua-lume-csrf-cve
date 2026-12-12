# submission/vulncheck — LUME-CSRF-01

CVE request package for VulnCheck.

- **VulnCheck submission:** `cf87db06-b00c-4309-9112-02c7450beaee`, sent **2026-12-13**

- **Report repo:** https://github.com/Teycir/cua-lume-csrf-cve (**public**
  since 2026-12-13 — linked from the VulnCheck submission)
- **Vendor advisory:** GHSA `GHSA-3xhw-9fm8-65mm` (trycua/cua, submitted
  2026-12-12, private/triage)
- **Status:** VulnCheck request sent; awaiting CNA outcome and vendor
  acknowledgement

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
