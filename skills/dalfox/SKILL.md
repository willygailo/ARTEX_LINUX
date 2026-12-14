---
name: dalfox
description: Parameter reflection and output-encoding analyzer for checking whether query inputs are safely HTML-encoded on authorized web endpoints.
when_to_use: Auditing parameterized web URLs for unencoded input reflection and missing Content-Security-Policy controls in an authorized scope.
compatibility: Linux/Kali
---

# Dalfox — Parameter Reflection & Encoding Analysis

**Binary:** `~/go/bin/dalfox`

## Scope & Guardrails
- Run only against authorized, isolated test URLs with confirmed query parameters.
- Start in **discovery/reflection-only mode (`--only-discovery`)** to check how parameters are reflected and encoded before any deeper review.
- Keep worker count and timeout tight (`-w 5 --timeout 10 --delay 200`) so requests stay polite and finish inside ARTEX's 120s limit.
- Always write structured JSON (`--format json -o recon/dalfox.json`).

## Core Commands

```bash
# Safe reflection and encoding check on a single parameterized URL
dalfox url "https://app.example.com/search?q=test" \
  --only-discovery --skip-bav --skip-grepping \
  -w 5 --timeout 10 --delay 200 --silence \
  --format json -o recon/dalfox_check.json

# Check reflection across a small curated list of live parameterized URLs
head -n 20 recon/katana_params.txt | dalfox pipe \
  --only-discovery --skip-bav --skip-grepping \
  -w 5 --timeout 10 --delay 200 --silence \
  --format json -o recon/dalfox_batch.json
```

## Remediation Checklist
- Confirm context-aware output encoding (HTML entity, attribute, JS, URL encoding) is applied on all reflected parameters.
- Verify a strict `Content-Security-Policy` header is enforced.

## ARTEX Reporting
- Record reflected parameters, reflection context (HTML body/attribute/script), and missing CSP headers via `record_fact` / `report_finding` with remediation recommendations.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_dalfox.py`
  ```bash
  python3 skills/dalfox/scripts/run_dalfox.py run --target "https://app.example.com/search?q=test" --dry-run
  python3 skills/dalfox/scripts/run_dalfox.py run --target "https://app.example.com/search?q=test" --outdir recon/dalfox
  ```
