---
name: feroxbuster
description: Recursive web content discovery tool with automatic wildcard filtering, link extraction, and configurable recursion depth.
when_to_use: Exploring nested directory trees on authorized web applications when single-level enumeration misses deeper paths.
compatibility: Linux/Kali
mcps: browser
---

# Feroxbuster — Recursive Content Discovery

**Binary:** `/usr/bin/feroxbuster`  
**Wordlists:** `/usr/share/seclists/Discovery/Web-Content/`

## Scope & Guardrails
- Always bound recursion depth (`--depth 2`), rate (`--rate-limit 30`, `-t 15`), and total scan time (`--time-limit 90s`) to prevent runaway scans or timeouts.
- Use `--auto-tune` (backs off on `429`/errors) and `--auto-bail` (stops on WAF blocks) for safe operation.
- Use `--silent` and `--json -o recon/ferox.jsonl` to keep output compact and machine-readable.

## Core Commands

```bash
# Controlled recursive discovery (depth 2, 90s cap, auto-tune)
feroxbuster -u https://app.example.com \
  -w /usr/share/seclists/Discovery/Web-Content/common.txt \
  -d 2 -t 15 --rate-limit 30 --time-limit 90s \
  --auto-tune --auto-bail --no-state --silent \
  --json -o recon/ferox.jsonl

# Targeted extension scan (adjust extensions to detected stack)
feroxbuster -u https://app.example.com \
  -w /usr/share/seclists/Discovery/Web-Content/raft-small-files.txt \
  -x json,yaml,yml,txt,bak -d 1 -t 15 --rate-limit 30 --time-limit 90s \
  --auto-tune --no-state --silent --json -o recon/ferox_files.jsonl

# Parse discovered endpoints cleanly
jq -r 'select(.type=="response") | "[\(.status)] \(.content_length)B \(.url)"' recon/ferox.jsonl | sort -u | head -n 40
```

## ARTEX Reporting
- Register newly discovered nested directories and files via `insert_assets` (`endpoint`).
- Note exposed configuration, documentation, or administrative subtrees via `record_fact`.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_feroxbuster.py`
  ```bash
  python3 skills/feroxbuster/scripts/run_feroxbuster.py run --target "https://app.example.com" --dry-run
  python3 skills/feroxbuster/scripts/run_feroxbuster.py run --target "https://app.example.com" --outdir recon/feroxbuster
  ```
