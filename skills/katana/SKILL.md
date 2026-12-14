---
name: katana
description: Fast active web crawler supporting standard HTTP and headless JavaScript rendering to extract URLs, forms, and API endpoints.
when_to_use: Crawling authorized web applications to discover reachable pages, JavaScript bundles, forms, and query parameters.
compatibility: Linux/Kali
mcps: browser
---

# Katana — Web & JavaScript Crawler

**Binary:** `~/go/bin/katana`

## Scope & Guardrails
- Always enforce scope with `-fs fqdn` (or `-fs rdn` when subdomains are in scope) so the crawler never follows links onto third-party domains.
- Bound crawl depth (`-d 3`), duration (`-ct 90s`), and rate (`-rl 30 -c 10`) to stay within ARTEX's 120s timeout and 2048 MiB memory cap.
- Exclude logout/destructive paths (`-ef css,png,jpg,jpeg,gif,svg,woff,woff2,ico` and `-filter-regex 'logout|signout|delete'`).

## Core Commands

```bash
# Fast standard crawl with JS parsing (-jc) and strict FQDN scope
katana -u https://app.example.com -d 3 -jc -kf all -fs fqdn -c 10 -rl 30 -ct 90s \
  -ef css,png,jpg,jpeg,gif,svg,woff,woff2,ico -silent -o recon/katana_urls.txt

# Headless browser crawl for SPAs (React/Vue/Angular) — heavier, use on single targets
katana -u https://app.example.com -hl -d 2 -jc -fs fqdn -c 5 -rl 15 -ct 90s \
  -silent -o recon/katana_spa.txt

# Extract only parameterized URLs and deduplicate with uro
grep '?' recon/katana_urls.txt | uro > recon/katana_params.txt
wc -l recon/katana_urls.txt recon/katana_params.txt
```

## ARTEX Reporting
- Register discovered API routes and application endpoints with `insert_assets` (`endpoint`).
- Feed JS endpoints into `api-recon`, parameterized URLs into `arjun`/`dalfox`, and notable routes (e.g., `/swagger`, `/graphql`, `/admin`) into `record_fact`.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_katana.py`
  ```bash
  python3 skills/katana/scripts/run_katana.py run --target "https://app.example.com" --dry-run
  python3 skills/katana/scripts/run_katana.py run --target "https://app.example.com" --outdir recon/katana
  ```
