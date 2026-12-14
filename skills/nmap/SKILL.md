---
name: nmap
description: Authoritative port scanning, service/version fingerprinting, OS detection, and safe NSE script auditing.
when_to_use: Confirming open ports, identifying exact service banners/versions, or running targeted safe NSE scripts on authorized hosts.
compatibility: Linux/Kali
mcps: browser
---

# Nmap — Service Fingerprinting & NSE Auditing

**Binary:** `/usr/bin/nmap`

## Scope & Guardrails
- Always restrict scans to authorized IPs/hosts and avoid `-p-` on large ranges directly (use `naabu` or `rustscan` first to find open ports, then run targeted `nmap -sV`).
- Use `--host-timeout 90s` and `--max-retries 2` so scans never exceed ARTEX's 120s command timeout.
- Stick to `-sC` or `--script "safe and not broadcast"` unless a specific non-destructive NSE verification script is needed. Never run `dos` or `exploit` NSE categories blindly.

## Core Commands

```bash
# Fast top-1000 TCP scan with service version detection (unprivileged connect scan)
nmap -sT -sV --version-intensity 5 --top-ports 1000 -T4 --max-retries 2 --host-timeout 90s \
  -oA recon/nmap_top 203.0.113.10

# Targeted deep fingerprint on ports already discovered by naabu/rustscan
nmap -sT -sV -sC -p 22,80,443,8080,8443 --host-timeout 90s \
  -oA recon/nmap_targeted 203.0.113.10

# Targeted non-destructive NSE checks (e.g., HTTP headers, SSL certs, SMB info)
nmap -sT -p 443 --script ssl-cert,ssl-enum-ciphers,http-headers,http-title 203.0.113.10

# Quick top-20 UDP check (requires root/CAP_NET_RAW; skip if unprivileged)
nmap -sU --top-ports 20 -T4 --max-retries 1 --host-timeout 60s 203.0.113.10
```

## Output Parsing
```bash
# Compact open-port summary from grepable output
grep '/open/' recon/nmap_targeted.gnmap | head -n 30
```

## ARTEX Reporting
- Register every open service (`ip` + `port` + `service` + `version`) via `insert_assets`.
- Log outdated versions, exposed admin/database ports (Redis, Elasticsearch, MongoDB, Postgres, SMB), and banner disclosures via `record_fact`.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_nmap.py`
  ```bash
  python3 skills/nmap/scripts/run_nmap.py run --target "203.0.113.10" --dry-run
  python3 skills/nmap/scripts/run_nmap.py run --target "203.0.113.10" --outdir recon/nmap
  ```
