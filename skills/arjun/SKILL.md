---
name: arjun
description: HTTP query, form, JSON, and XML parameter discovery tool for finding undocumented input fields on authorized endpoints.
when_to_use: Identifying undocumented GET, POST, or JSON parameters on API or web endpoints discovered during recon.
compatibility: Linux/Kali
mcps: browser
---

# Arjun — Hidden HTTP Parameter Discovery

**Binary:** `~/.local/bin/arjun`

## Scope & Guardrails
- Target only specific, already-verified live endpoints (`200`/`400`/`422`) rather than bulk scanning hundreds of URLs.
- Keep thread count modest (`-t 5`, `--stable`) and set `-T 10` (request timeout) so scans remain polite and finish well within ARTEX's 120s limit.
- Avoid running against state-mutating endpoints (`DELETE`, payment/order creation) unless explicitly isolated in a test environment.

## Core Commands

```bash
# Discover undocumented GET query parameters and save JSON
arjun -u https://api.example.com/v1/search -m GET -t 5 --stable -oJ recon/arjun_get.json

# Discover POST JSON body parameters with an authorization header
arjun -u https://api.example.com/v1/profile -m JSON -t 5 --stable \
  --headers "Authorization: Bearer <token>" -oJ recon/arjun_json.json

# Run against a short curated list of API endpoints
arjun -i recon/api_targets.txt -m GET -t 5 --stable -oJ recon/arjun_batch.json
```

## ARTEX Reporting
- Update discovered endpoint parameter schemas via `insert_assets` and document newly uncovered parameters (e.g., `debug`, `role`, `filter`, `callback`) with `record_fact`.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_arjun.py`
  ```bash
  python3 skills/arjun/scripts/run_arjun.py run --target "https://api.example.com/v1/search" --dry-run
  python3 skills/arjun/scripts/run_arjun.py run --target "https://api.example.com/v1/search" --outdir recon/arjun
  ```
