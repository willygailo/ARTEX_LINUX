---
name: theharvester
description: Passive OSINT gatherer for collecting public subdomains, email naming conventions, and external host metadata for an authorized domain.
when_to_use: Gathering passive domain OSINT (certificate transparency, DNS, public search sources, and email format patterns) during early external recon.
compatibility: Linux/Kali
---

# theHarvester — Passive Domain & Org OSINT

**Binary:** `/usr/bin/theHarvester`

## Scope & Guardrails
- Stick to reliable, API-free passive sources (`crtsh`, `duckduckgo`, `hackertarget`, `rapiddns`, `subdomaincenter`, `urlscan`) unless API keys are configured in `/etc/theHarvester/api-keys.yaml`.
- Always cap results (`-l 200`) and write structured JSON (`-f recon/harvester`) so runs finish cleanly inside ARTEX's 120s command timeout.
- Do not use harvested email addresses for phishing or unauthorized login attempts; use them strictly to document public OSINT exposure and naming conventions.

## Core Commands

```bash
# Fast passive OSINT across reliable free sources with JSON output
theHarvester -d example.com -l 200 \
  -b crtsh,hackertarget,rapiddns,urlscan,subdomaincenter \
  -f recon/harvester

# Extract discovered hosts, IPs, and emails cleanly from JSON
jq '{
  hosts: (.hosts // [] | .[0:40]),
  ips: (.ips // [] | .[0:40]),
  emails_count: (.emails // [] | length)
}' recon/harvester.json
```

## ARTEX Reporting
- Merge discovered hostnames with `subfinder`/`amass` outputs and resolve with `dnsx` before calling `insert_assets`.
- Record public metadata exposure and domain footprint observations via `record_fact`.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_theharvester.py`
  ```bash
  python3 skills/theharvester/scripts/run_theharvester.py run --target "example.com" --dry-run
  python3 skills/theharvester/scripts/run_theharvester.py run --target "example.com" --outdir recon/theharvester
  ```
