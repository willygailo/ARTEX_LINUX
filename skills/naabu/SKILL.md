---
name: naabu
description: High-speed TCP port discovery designed to pipe open host:port pairs directly into httpx and nmap.
when_to_use: Discovering open ports across multiple authorized subdomains or IPs quickly before running httpx or targeted nmap service detection.
compatibility: Linux/Kali
---

# Naabu — Fast Port Discovery

**Binary:** `~/go/bin/naabu`

## Scope & Guardrails
- Always throttle packet rate (`-rate 500` to `1000`) and exclude CDN IPs (`-ec` / `-exclude-cdn`) so you don't waste time scanning Cloudflare/Akamai edge ports.
- Running as non-root automatically uses TCP Connect (`-s c`); SYN scans (`-s s`) require root/CAP_NET_RAW.
- Limit port sets (`-top-ports 100` or `-top-ports 1000`) to finish reliably under ARTEX's 120s timeout.

## Core Commands

```bash
# Fast top-1000 port scan on live hosts, excluding CDN IPs
naabu -l recon/live_subs.txt -top-ports 1000 -ec -rate 800 -silent -o recon/naabu_ports.txt

# Common web & management ports across many targets
naabu -l recon/live_subs.txt -p 80,443,8000,8080,8443,8888,9000,9090,3000,5000 -ec -rate 1000 -silent -o recon/web_ports.txt

# Chain directly into httpx to discover live HTTP services on non-standard ports
naabu -host example.com -top-ports 1000 -ec -rate 800 -silent \
  | httpx -silent -sc -title -tech-detect -o recon/httpx_ports.txt
```

## Chaining to Nmap
```bash
# Extract unique open ports for a host and hand off to nmap -sV
PORTS=$(awk -F: '{print $2}' recon/naabu_ports.txt | sort -un | paste -sd,)
nmap -sT -sV -sC -p "$PORTS" example.com --host-timeout 90s -oA recon/nmap_services
```

## ARTEX Reporting
- Register discovered `ip` / `service` ports via `insert_assets`.
- Note non-standard exposed ports (e.g., `:8080`, `:9200`, `:2375`) as `record_fact` for follow-up intents.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_naabu.py`
  ```bash
  python3 skills/naabu/scripts/run_naabu.py run --target "recon/origin_ips.txt" --dry-run
  python3 skills/naabu/scripts/run_naabu.py run --target "recon/origin_ips.txt" --outdir recon/naabu
  ```
