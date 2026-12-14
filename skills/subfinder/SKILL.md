---
name: subfinder
description: Fast passive subdomain enumeration across public OSINT and certificate sources without touching target infrastructure.
when_to_use: Starting authorized external domain recon to expand root domains into candidate subdomains before DNS resolution and HTTP probing.
compatibility: Linux/Kali
mcps: browser
---

# Subfinder — Passive Subdomain Discovery

**Binary:** `~/go/bin/subfinder`

## Scope & Guardrails
- Run only against authorized root domains in the active task scope.
- Passive by default (no direct traffic to the target). Pipe outputs into `dnsx` / `httpx` before reporting live assets.
- Always write results to the task workspace (`recon/subdomains.txt`) and inspect counts with `wc -l` rather than dumping hundreds of lines into context.

## Core Commands

```bash
# Single root domain (silent, clean hostnames only)
subfinder -d example.com -silent -o recon/subfinder.txt

# Multiple root domains from a file with source metadata (JSONL)
subfinder -dL recon/roots.txt -all -silent -json -o recon/subfinder.jsonl

# Deduplicate and combine with other passive sources
subfinder -d example.com -all -silent | anew recon/subdomains_raw.txt | wc -l
```

## Useful Flags
- `-all`: Use all configured passive sources (slower, higher recall; keep `-timeout 30 -max-time 2`).
- `-recursive`: Only use sources that handle recursive subdomain discovery.
- `-match` / `-filter`: Restrict or exclude regex patterns (e.g., `-filter 'dev|staging'` or out-of-scope subdomains).
- `-max-time 2`: Cap runtime in minutes to stay safely inside ARTEX's 120s command budget.

## Recommended Pipeline
```bash
subfinder -d example.com -silent -max-time 2 \
  | dnsx -silent -a -cname -resp -o recon/resolved.txt
```

## ARTEX Reporting
- Verify live DNS resolution (`dnsx`) before bulk calling `insert_assets` (`subdomain`).
- Record discovery counts and interesting naming patterns (e.g., `admin.*`, `api.*`, `staging.*`) with `record_fact`.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_subfinder.py`
  ```bash
  python3 skills/subfinder/scripts/run_subfinder.py run --target "example.com" --dry-run
  python3 skills/subfinder/scripts/run_subfinder.py run --target "example.com" --outdir recon/subfinder
  ```
