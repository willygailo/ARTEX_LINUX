---
name: nikto
description: Classic web server baseline scanner for outdated server headers, default files, HTTP method exposure, and server misconfigurations.
when_to_use: Performing a quick baseline web server hygiene audit on an authorized HTTP/HTTPS host, especially legacy Apache, Nginx, or IIS servers.
compatibility: Linux/Kali
mcps: browser
---

# Nikto — Web Server Baseline Audit

**Binary:** `/usr/bin/nikto`

## Scope & Guardrails
- Always set `-maxtime 90s` and `-Tuning` to keep scans focused and well inside ARTEX's 120s command timeout.
- Exclude denial-of-service checks (`-Tuning x 6`) and avoid running Nikto against WAF-protected CDNs where it produces noisy false positives.
- Write structured JSON (`-Format json -o recon/nikto.json`) for clean parsing.

## Core Commands

```bash
# Focused non-intrusive baseline audit (misconfigs, headers, interesting files, no DoS)
nikto -h https://app.example.com -Tuning 123b -maxtime 90s -nointeractive \
  -Format json -o recon/nikto.json

# Quick summary of detected issues
jq -r '.vulnerabilities[]? | "[\(.id)] \(.method) \(.url) — \(.msg)"' recon/nikto.json | head -n 40
```

## Useful Tuning Codes
- `1`: Interesting files / seen in logs
- `2`: Misconfiguration / default files
- `3`: Information disclosure
- `b`: Software identification

## ARTEX Reporting
- Confirm non-trivial Nikto alerts with a direct HTTP check before calling `report_finding` (Nikto can false-positive on custom 200 error pages).
- Log missing security headers (`CSP`, `HSTS`, `X-Frame-Options`) and server version banners via `record_fact`.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_nikto.py`
  ```bash
  python3 skills/nikto/scripts/run_nikto.py run --target "https://app.example.com" --dry-run
  python3 skills/nikto/scripts/run_nikto.py run --target "https://app.example.com" --outdir recon/nikto
  ```
