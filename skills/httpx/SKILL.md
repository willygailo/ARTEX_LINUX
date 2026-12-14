---
name: httpx
description: Fast multi-purpose HTTP prober for verifying live web services, status codes, page titles, tech stacks, and CDN/TLS metadata.
when_to_use: Probing resolved subdomains or open ports to identify live HTTP/HTTPS services, detect frameworks/CDNs, and prioritize targets.
compatibility: Linux/Kali
mcps: browser
---

# httpx — HTTP Probing & Tech Fingerprinting

**Binary:** `~/go/bin/httpx`

## Scope & Guardrails
- Probe only authorized hosts and resolved subdomains.
- Use conservative concurrency (`-t 30 -rl 50`) and `-timeout 10` to stay polite and avoid WAF blocks.
- Save structured JSONL (`-json -o recon/httpx.jsonl`) so downstream steps can filter with `jq` instead of re-probing.

## Core Commands

```bash
# Standard probe with status code, title, content-length, tech stack, and web server
httpx -l recon/live_subs.txt -silent -sc -title -cl -td -server -cdn -t 30 -rl 50 \
  -o recon/httpx.txt

# Structured JSONL output including redirect locations, IP, CNAME, and favicon hash
httpx -l recon/live_subs.txt -silent -sc -title -cl -td -ip -cname -location -favicon -json \
  -o recon/httpx.jsonl

# Filter live URLs returning 200/301/302/401/403 for follow-up inspection
jq -r 'select(.status_code == 200 or .status_code == 401 or .status_code == 403) | "\(.url) [\(.status_code)] \(.title // "")"' recon/httpx.jsonl | head -n 40
```

## Proxy Integration
- Pass `-http-proxy http://127.0.0.1:8788` for small targeted probes when you want full HTTP traffic recorded in ARTEX's traffic log.

## ARTEX Reporting
- Register live web apps/services with `insert_assets` (`service` / `app`).
- Record detected frameworks, admin panels (401/403), unusual titles, and CDN bypass candidates via `record_fact`.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_httpx.py`
  ```bash
  python3 skills/httpx/scripts/run_httpx.py run --target "recon/live_subs.txt" --dry-run
  python3 skills/httpx/scripts/run_httpx.py run --target "recon/live_subs.txt" --outdir recon/httpx
  ```
