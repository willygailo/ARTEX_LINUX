---
name: lynis
description: Local Linux host security hardening and compliance auditor checking kernel sysctls, SSH, file permissions, packages, and services.
when_to_use: Performing a local defensive hardening baseline audit on an authorized Linux server or lab VM.
compatibility: Linux/Kali
---

# Lynis — Linux Host Hardening Auditor

**Binary:** `/usr/sbin/lynis`

## Scope & Guardrails
- Strictly defensive local configuration audit—reads system configuration and reports hardening suggestions without modifying host state.
- Run with `--quick --no-colors --pentest` (when unprivileged) or `--quick --no-colors` (when root), and write logs/reports into `recon/` so execution finishes in ~30–60s without interactive pauses.

## Core Commands

```bash
# Non-interactive local host security audit (unprivileged mode)
lynis audit system --quick --no-colors --pentest \
  --logfile recon/lynis.log --report-file recon/lynis-report.dat >/dev/null

# Extract hardening score, warnings, and top suggestions
grep -E '^(hardening_index|warning\[\]|suggestion\[\])=' recon/lynis-report.dat | head -n 60

# Audit a specific category only (e.g., ssh, kernel, networking, authentication)
lynis audit system --quick --no-colors --pentest --tests-from-group ssh,authentication \
  --logfile recon/lynis_ssh.log --report-file recon/lynis_ssh.dat >/dev/null
```

## ARTEX Reporting
- Record the `hardening_index`, high-impact `warning[]` entries (SSH root login, weak sysctls, outdated kernel/packages, world-writable dirs), and prioritized remediation actions via `record_fact` / `report_finding`.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_lynis.py`
  ```bash
  python3 skills/lynis/scripts/run_lynis.py run --target "system" --dry-run
  python3 skills/lynis/scripts/run_lynis.py run --target "system" --outdir recon/lynis
  ```
