---
name: paramspider
description: Passive URL parameter miner that extracts parameterized endpoints from web archives for a target domain.
when_to_use: Passively collecting historical URLs containing query parameters before active crawling or input validation auditing.
compatibility: Linux/Kali
mcps: browser
---

# ParamSpider — Passive Parameter Mining

**Binary:** `/usr/bin/paramspider`

## Scope & Guardrails
- Passive by default (queries Wayback Machine archives, sends no requests to the target).
- Always deduplicate results with `uro` and verify liveness with `httpx` before testing any archived URL.

## Core Commands

```bash
# Mine parameterized URLs for a single domain (outputs to results/<domain>.txt)
paramspider -d example.com

# Deduplicate mined URLs and count total candidates
uro -i results/example.com.txt -o recon/paramspider_clean.txt
wc -l recon/paramspider_clean.txt

# Check which archived parameterized endpoints are still live
head -n 100 recon/paramspider_clean.txt | httpx -silent -sc -cl -title -rl 30 -o recon/paramspider_live.txt
```

## ARTEX Reporting
- Register verified live endpoints via `insert_assets` (`endpoint`).
- Note recurring parameter patterns (IDs, redirect URLs, file/template selectors, filter keys) in `record_fact` for targeted code/validation review.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_paramspider.py`
  ```bash
  python3 skills/paramspider/scripts/run_paramspider.py run --target "example.com" --dry-run
  python3 skills/paramspider/scripts/run_paramspider.py run --target "example.com" --outdir recon/paramspider
  ```
