---
name: gau
description: Passive historical URL harvesting from Wayback Machine, Common Crawl, AlienVault OTX, and URLScan, paired with uro deduplication.
when_to_use: Collecting historical endpoints, legacy API paths, forgotten files, and query parameters passively before active crawling.
compatibility: Linux/Kali
mcps: browser
---

# gau — Historical URL Harvesting

**Binaries:** `~/go/bin/gau`, `~/go/bin/waybackurls`, `~/.local/bin/uro`, `~/go/bin/anew`

## Scope & Guardrails
- Passive collection only (queries public archive APIs, not the target directly).
- Always filter out static asset extensions (`--blacklist`) and deduplicate with `uro` before probing live URLs with `httpx`, so you never flood the target with stale noise.
- Cap runtime with `--timeout 30` and `--threads 5`.

## Core Commands

```bash
# Fetch historical URLs for a domain, exclude static files, deduplicate with uro
gau --threads 5 --timeout 30 \
  --blacklist png,jpg,jpeg,gif,svg,ico,css,woff,woff2,ttf,eot,mp4,mp3,pdf \
  example.com | uro > recon/gau_urls.txt

# Supplement with waybackurls and merge unique endpoints
echo "example.com" | waybackurls | uro | anew recon/gau_urls.txt | wc -l

# Filter high-signal endpoints (API paths, configs, docs, parameterized URLs)
grep -Ei '(\?|/api/|/v[0-9]+/|swagger|openapi|graphql|\.json|\.xml|\.bak|\.env)' recon/gau_urls.txt \
  | head -n 100 > recon/gau_interesting.txt

# Verify which interesting historical URLs are still live
httpx -l recon/gau_interesting.txt -silent -sc -cl -title -rl 30 -o recon/gau_live.txt
```

## ARTEX Reporting
- Only register **verified live** endpoints (confirmed via `httpx`) with `insert_assets`.
- Log exposed backup files, deprecated API versions (`/v1/`), or sensitive historical parameters with `record_fact`.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_gau.py`
  ```bash
  python3 skills/gau/scripts/run_gau.py run --target "example.com" --dry-run
  python3 skills/gau/scripts/run_gau.py run --target "example.com" --outdir recon/gau
  ```
