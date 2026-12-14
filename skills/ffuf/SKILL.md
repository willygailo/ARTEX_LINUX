---
name: ffuf
description: High-speed web path, virtual host, and endpoint discovery tool using SecLists wordlists with automatic response calibration.
when_to_use: Discovering unlinked directories, backup files, virtual hosts, or API routes on authorized web applications.
compatibility: Linux/Kali
mcps: browser
---

# ffuf — Fast Web Content & VHost Discovery

**Binary:** `/usr/bin/ffuf`  
**Wordlists:** `/usr/share/seclists/Discovery/Web-Content/` and `/usr/share/seclists/Discovery/DNS/`

## Scope & Guardrails
- Always enable auto-calibration (`-ac`) to filter soft-404 and catch-all responses automatically.
- Enforce polite rate limits (`-rate 30` to `50`, `-t 20`) and cap runtime (`-maxtime 90`) to fit within ARTEX's 120s command timeout.
- Start with compact high-signal wordlists (`raft-small-words.txt`, `common.txt`, `api/api-endpoints.txt`) before considering larger lists.

## Core Commands

```bash
# Standard directory & file discovery with auto-calibration
ffuf -u https://app.example.com/FUZZ \
  -w /usr/share/seclists/Discovery/Web-Content/common.txt \
  -ac -mc 200,204,301,302,307,401,403,405 \
  -t 20 -rate 40 -maxtime 90 -s -of json -o recon/ffuf_dirs.json

# Virtual host discovery against an authorized IP/host
ffuf -u https://example.com -H "Host: FUZZ.example.com" \
  -w /usr/share/seclists/Discovery/DNS/subdomains-top1million-5000.txt \
  -ac -t 20 -rate 40 -maxtime 90 -s -of json -o recon/ffuf_vhosts.json

# Summarize findings cleanly without flooding context
jq -r '.results[] | "[\(.status)] \(.length)B \(.words)W \(.url)"' recon/ffuf_dirs.json | head -n 40
```

## Proxy Integration
- Avoid routing bulk `ffuf` runs through ARTEX's recording proxy (`127.0.0.1:8788`); instead replay only the interesting discovered endpoints through the proxy.

## ARTEX Reporting
- Register confirmed live routes with `insert_assets` (`endpoint`).
- Record exposed status/metrics endpoints, documentation paths, or restricted (`401`/`403`) admin routes via `record_fact`.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_ffuf.py`
  ```bash
  python3 skills/ffuf/scripts/run_ffuf.py run --target "https://app.example.com/FUZZ" --dry-run
  python3 skills/ffuf/scripts/run_ffuf.py run --target "https://app.example.com/FUZZ" --outdir recon/ffuf
  ```
