---
name: whatweb
description: Web technology, CMS, server framework, header, and JavaScript library fingerprinter.
when_to_use: Quickly identifying CMS platforms (WordPress, Drupal, Joomla), web servers, security headers, cookies, and frontend/backend libraries on authorized URLs.
compatibility: Linux/Kali
mcps: browser
---

# WhatWeb — Web Stack Fingerprinting

**Binary:** `/usr/bin/whatweb`

## Scope & Guardrails
- Default to **aggression level 1 (`-a 1`, stealthy)** — sends only 1 HTTP request per target and follows redirects cleanly.
- Avoid `-a 3` or `-a 4` unless explicitly needed, as higher aggression levels send hundreds of extra probe requests per host.

## Core Commands

```bash
# Stealthy fingerprint of a single URL (verbose readable breakdown)
whatweb -a 1 -v https://app.example.com | head -n 80

# Batch scan live web URLs and output clean JSON
whatweb -a 1 -i recon/live_urls.txt --log-json=recon/whatweb.json --no-errors

# Summarize detected plugins/technologies from JSON
jq -r '.[] | "\(.target) [\(.http_status)] -> \(.plugins | keys | join(", "))"' recon/whatweb.json | head -n 40
```

## Follow-Up Routing
- **WordPress detected** → load the `wpscan` skill.
- **GraphQL / Swagger / REST framework detected** → load `graphql-cop`, `kiterunner`, or `api-recon`.
- **Specific server/framework version detected** → run targeted `nuclei -tags <tech>`.

## ARTEX Reporting
- Update service/application metadata via `insert_assets` and log exact software versions, missing security headers, and cookie flags (`HttpOnly`, `Secure`, `SameSite`) via `record_fact`.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_whatweb.py`
  ```bash
  python3 skills/whatweb/scripts/run_whatweb.py run --target "https://app.example.com" --dry-run
  python3 skills/whatweb/scripts/run_whatweb.py run --target "https://app.example.com" --outdir recon/whatweb
  ```
