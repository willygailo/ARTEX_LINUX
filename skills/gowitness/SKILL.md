---
name: gowitness
description: Headless Chromium web screenshot and visual triage utility for rapidly inspecting live web portals and login surfaces.
when_to_use: Capturing visual screenshots and HTTP metadata across multiple live authorized web URLs to identify admin consoles, dashboards, and default pages.
compatibility: Linux/Kali
---

# GoWitness — Visual Web Triage & Screenshots

**Binary:** `~/go/bin/gowitness`

## Scope & Guardrails
- Headless Chromium consumes significant RAM—always cap threads (`-t 3` or `-t 4`) and per-page timeout (`--timeout 15`) to stay safely inside ARTEX's 2048 MiB memory and 120s time limits.
- Limit batches to ~20–30 live URLs per invocation (already verified live via `httpx`).
- Store screenshots and SQLite/JSONL outputs inside `recon/gowitness/`.

## Core Commands

```bash
# Capture screenshots from a curated list of live URLs (low concurrency for RAM safety)
mkdir -p recon/gowitness
gowitness scan file -f recon/live_urls.txt \
  --threads 3 --timeout 15 \
  --screenshot-path recon/gowitness/shots \
  --write-jsonl --write-jsonl-file recon/gowitness/results.jsonl

# Capture a single target URL quickly
gowitness scan single -u https://app.example.com \
  --timeout 15 --screenshot-path recon/gowitness/shots

# Summarize captured pages by status code and title
jq -r '"[\(.response_code)] \(.url) — \(.title // "no title") -> \(.file_name)"' recon/gowitness/results.jsonl | head -n 40
```

## ARTEX Reporting
- Use captured page titles, status codes, and visual triage clues to prioritize login portals, dashboards, and default web interfaces via `record_fact`.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_gowitness.py`
  ```bash
  python3 skills/gowitness/scripts/run_gowitness.py run --target "https://app.example.com" --dry-run
  python3 skills/gowitness/scripts/run_gowitness.py run --target "https://app.example.com" --outdir recon/gowitness
  ```
