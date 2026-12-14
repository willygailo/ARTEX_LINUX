---
name: cvemap
description: Vulnerability intelligence CLI for looking up CVE details, CVSS/EPSS scores, CISA KEV status, and affected product/vendor versions.
when_to_use: Enriching fingerprinted software versions or CVE IDs with severity, EPSS exploitability probability, KEV status, and reference advisories.
compatibility: Linux/Kali
---

# cvemap — CVE, EPSS & KEV Intelligence

**Binary:** `~/go/bin/cvemap`

## Scope & Guardrails
- Passive intelligence lookup against ProjectDiscovery's vulnerability catalog (requires `PDCP_API_KEY` if rate-limited; sends zero traffic to target hosts).
- Never assume a CVE applies based purely on a product name—always compare the exact fingerprinted version and verify whether the vulnerable component/config is actually reachable.

## Core Commands

```bash
# Lookup detailed metadata for specific CVE ID(s) in JSON
cvemap -id CVE-2024-3094 -json | jq '.[] | {cve_id, severity, cvss_score, epss_score, is_kev, description}'

# Search high/critical CVEs for a fingerprinted product (e.g., nginx, jenkins, spring)
cvemap -p nginx -s high,critical -l 20 -json \
  | jq -r '.[] | "\(.cve_id) [CVSS \(.cvss_score // "n/a") | EPSS \(.epss_score // "n/a") | KEV=\(.is_kev)] \(.cve_description[0:100])"'

# Filter strictly for CISA Known Exploited Vulnerabilities (KEV) on a vendor/product
cvemap -p wordpress -kev -l 20 -silent
```

## ARTEX Reporting
- Use `cvemap` outputs to prioritize which `nuclei` templates or version checks to verify next, and cite verified CVSS/EPSS/KEV metrics in `record_fact` / `report_finding`.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_cvemap.py`
  ```bash
  python3 skills/cvemap/scripts/run_cvemap.py run --target "nginx" --dry-run
  python3 skills/cvemap/scripts/run_cvemap.py run --target "nginx" --outdir recon/cvemap
  ```
