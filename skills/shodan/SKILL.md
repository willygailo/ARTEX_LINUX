---
name: shodan
description: Passive internet-wide host, open-port, service banner, SSL certificate, and CVE intelligence lookup via the Shodan CLI.
when_to_use: Gathering passive banner, open-port, ASN, and historical CVE data for authorized IPs or domains without sending active scan traffic.
compatibility: Linux/Kali
---

# Shodan CLI — Passive Host & Banner Intelligence

**Binary:** `~/.local/bin/shodan`

## Scope & Guardrails
- Passive intelligence lookup—requires an initialized Shodan API key (`shodan info` to verify credits and key status). Never print API keys in logs.
- Always cross-check passive Shodan data against live verification (`httpx`/`nmap`) before reporting a vulnerability, as internet-scan caches can be stale.

## Core Commands

```bash
# Check whether Shodan CLI is initialized and has query credits
shodan info

# Passive lookup for a single authorized IP (ports, banners, CVEs, hostnames)
shodan host 203.0.113.10 | head -n 80

# Search by hostname/org with bounded output fields
shodan search --limit 50 --fields ip_str,port,org,hostnames 'hostname:example.com' \
  > recon/shodan_hosts.txt
head -n 40 recon/shodan_hosts.txt

# Query Shodan DNS records for a domain (if plan supports it)
shodan domain example.com | head -n 60
```

## ARTEX Reporting
- Treat Shodan hits as passive leads—confirm liveness before `insert_assets` and confirm actual patch state before calling `report_finding`.
- Record open ports, service banners, and historical exposures via `record_fact`.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_shodan.py`
  ```bash
  python3 skills/shodan/scripts/run_shodan.py run --target "203.0.113.10" --dry-run
  python3 skills/shodan/scripts/run_shodan.py run --target "203.0.113.10" --outdir recon/shodan
  ```
