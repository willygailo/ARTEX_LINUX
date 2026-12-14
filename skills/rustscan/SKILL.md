---
name: rustscan
description: Ultra-fast single-host full-port TCP sweep that automatically forwards discovered ports to nmap.
when_to_use: Performing a rapid all-65535 TCP port sweep on a single authorized host or small IP set when fast full-port coverage is needed.
compatibility: Linux/Kali
mcps: browser
---

# RustScan — Rapid Full-Port TCP Sweep

**Binary:** `/usr/bin/rustscan`

## Scope & Guardrails
- Use only on authorized single hosts or very small IP sets (1–5 IPs); aggressive batch sizes can trigger IDS/rate-limits or drop packets on congested links.
- Keep `-b 500` to `1500` and `-t 1500` (ms) for accurate results without overwhelming file descriptors (`ulimit -n`).
- Use `--greppable` when you only want the port list, or pass `-- -sV -sC --host-timeout 90s` to chain into Nmap.

## Core Commands

```bash
# Fast all-port sweep (ports only, greppable)
rustscan -a 203.0.113.10 -b 1000 -t 1500 --greppable | tee recon/rustscan_ports.txt

# Sweep all 65535 ports and automatically fingerprint discovered ports with Nmap
rustscan -a 203.0.113.10 -b 1000 -t 1500 -- -sT -sV -sC --host-timeout 90s -oA recon/rustscan_nmap

# Custom port range (e.g., high/ephemeral management ports)
rustscan -a 203.0.113.10 -r 8000-10000 -b 500 --greppable
```

## Reliability Tips
- If RustScan reports too many open ports (firewall/tarpit) or misses ports over high-latency links, drop batch size to `-b 300 -t 3000` or fall back to `naabu` / `nmap`.

## ARTEX Reporting
- Record every confirmed open port and Nmap-identified service via `insert_assets`.
- Log unexpected high-numbered services (e.g., debug servers, admin panels, container APIs) with `record_fact`.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_rustscan.py`
  ```bash
  python3 skills/rustscan/scripts/run_rustscan.py run --target "203.0.113.10" --dry-run
  python3 skills/rustscan/scripts/run_rustscan.py run --target "203.0.113.10" --outdir recon/rustscan
  ```
