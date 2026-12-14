---
name: wpscan
description: WordPress security auditor for identifying core version, installed plugins/themes, exposed endpoints, and known WordPress CVEs.
when_to_use: Auditing an authorized site after whatweb or httpx confirms it is running WordPress.
compatibility: Linux/Kali
mcps: browser
---

# WPScan — WordPress Security Auditing

**Binary:** `/usr/bin/wpscan`

## Scope & Guardrails
- Start with **passive/mixed enumeration** (`--detection-mode mixed` or `passive`) and keep concurrency modest (`--max-threads 5 --throttle 200`).
- Do **not** run password brute-forcing (`-P`) unless explicitly authorized in the task goal.
- If `WPSCAN_API_TOKEN` is set in the environment, pass `--api-token "$WPSCAN_API_TOKEN"` for live vulnerability correlation; otherwise use version findings to cross-check locally.

## Core Commands

```bash
# Safe WordPress core, vulnerable plugins/themes, config backups, and user enumeration
wpscan --url https://wp.example.com \
  --enumerate vp,vt,cb,dbe,u \
  --plugins-detection mixed --max-threads 5 --throttle 200 \
  --no-banner --format json -o recon/wpscan.json

# Extract core version, plugins, themes, and exposed users concisely
jq -r '{
  version: .version.number,
  users: (.users // {} | keys),
  plugins: (.plugins // {} | to_entries | map("\(.key)@\(.value.version.number // "unknown")")),
  themes: (.themes // {} | to_entries | map("\(.key)@\(.value.version.number // "unknown")"))
}' recon/wpscan.json
```

## ARTEX Reporting
- Register WordPress endpoints (`/wp-json/`, `/xmlrpc.php`, `/wp-login.php`) via `insert_assets`.
- Record plugin/theme versions, exposed user lists, and debug/backup files via `record_fact`, and verify any CVE before calling `report_finding`.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_wpscan.py`
  ```bash
  python3 skills/wpscan/scripts/run_wpscan.py run --target "https://wp.example.com" --dry-run
  python3 skills/wpscan/scripts/run_wpscan.py run --target "https://wp.example.com" --outdir recon/wpscan
  ```
