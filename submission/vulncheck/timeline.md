# Disclosure timeline — LUME-CSRF-01 (UTC)

| Date (UTC) | Event |
|---|---|
| 2026-12-12 | Clone of `trycua/cua` @ `038143fb22025186d2c14a57c6571b1c99c15d10` (Lume 0.11.0); static audit of loopback listeners; `lume serve` found without a browser guard |
| 2026-12-12 | `run`/`pull`/`push` routes and `sharedDirectories` parse traced end to end; code excerpts captured |
| 2026-12-12 | Report written; private advisory text prepared |
| 2026-12-12 (time not recorded) | Submitted to trycua via GitHub private vulnerability reporting — GHSA `GHSA-3xhw-9fm8-65mm` (still private/triage) |
| 2026-12-13 | VulnCheck CVE request submitted — ID `cf87db06-b00c-4309-9112-02c7450beaee` |
| 2026-12-16 | Upstream re-check: `main` `65c84a9` and 0.11.1 nightly still lack a browser guard; no stable fix. GHSA still `triage`, no comments, no CVE ID. Pack revised to v0.2. |
| 2026-12-16 | Pack revised to v0.3: browser Local Network Access assumptions updated; HTTPS test origin required; HTTP API-driven T3 added; correction drafts prepared (not sent). |
| 2026-12-16 | Pack revised to v0.4: T1 corrected to read-only `GET /lume/vms` (`POST /lume/vms` is VM creation); browser page supports GET/POST; T3a split into T3a-1 world-writable and T3a-2 restricted test-user dir; results template added. |
| 2026-12-16 | Pack revised to v0.5: claim-safe titles; CWE-306 primary; T3a-2 permission checks (owner/group/mode, effective UID, `test -w`); browser PoC labelled manual validation harness; fully audited version wording. |
| — | Vendor acknowledgement — pending |
| — | CVE ID issued — pending |
| — | Runtime PoC on macOS host (T1–T4) — pending (static finding; audit host Linux, no macOS available) |

Timing is flexible and deferred to the vendor/CNA. No fixed-day embargo is
proposed.
