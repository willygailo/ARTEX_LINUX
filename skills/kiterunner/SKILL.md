---
name: kiterunner
description: Context-aware REST and OpenAPI route discovery tool (kr) that tests realistic HTTP methods, paths, and API conventions.
when_to_use: Discovering undocumented REST API routes and HTTP methods (GET/POST/PUT/DELETE) on authorized API hosts where standard wordlists fall short.
compatibility: Linux/Kali
mcps: browser
---

# Kiterunner (kr) — REST & API Route Discovery

**Binary:** `/usr/local/bin/kr`  
**Wordlists:** `/usr/share/seclists/Discovery/Web-Content/api/` or Kiterunner `.kite` datasets

## Scope & Guardrails
- Prefer `kr brute` with focused API wordlists or `kr scan` with small `.kite` wordlists; large `.kite` sets can exceed ARTEX's 120s timeout unless bounded with `-x 5 -j 20`.
- Avoid destructive HTTP methods on production-like state-changing endpoints; stick to discovery and inspect non-404 status codes carefully.
- Always run with `--fail-status-codes 400,404,429,502,503` and `--timeout 5s`.

## Core Commands

```bash
# Fast API route discovery using SecLists API wordlist
kr brute https://api.example.com \
  -w /usr/share/seclists/Discovery/Web-Content/api/api-endpoints.txt \
  -x 5 -j 20 --fail-status-codes 400,404,429,502,503 \
  --timeout 5s -o json > recon/kr_api.json

# Scan using an Assetnote .kite dataset (if downloaded locally)
kr scan https://api.example.com \
  -w ~/wordlists/routes-small.kite \
  -x 5 -j 20 --fail-status-codes 400,404,429 \
  --timeout 5s -o json > recon/kr_kite.json

# View discovered routes concisely
head -n 40 recon/kr_api.json
```

## ARTEX Reporting
- Register verified API routes and allowed HTTP methods via `insert_assets` (`endpoint`).
- Pair with `api-recon` (for JS bundle analysis) and `arjun` (for hidden parameter discovery on newly found API endpoints).

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_kiterunner.py`
  ```bash
  python3 skills/kiterunner/scripts/run_kiterunner.py run --target "https://api.example.com" --dry-run
  python3 skills/kiterunner/scripts/run_kiterunner.py run --target "https://api.example.com" --outdir recon/kiterunner
  ```
