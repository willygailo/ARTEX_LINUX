---
name: wafw00f
description: Web Application Firewall (WAF) and CDN protection fingerprinter used to adapt scan rates and interpret 403/429 responses.
when_to_use: Checking whether an authorized web target sits behind a WAF (Cloudflare, AWS WAF, Akamai, Imperva, ModSecurity) before running fuzzers or scanners.
compatibility: Linux/Kali
mcps: browser
---

# wafw00f — WAF Fingerprinting

**Binary:** `/usr/bin/wafw00f`

## Scope & Guardrails
- Lightweight diagnostic probe (sends a few benign + test-trigger HTTP requests to observe WAF signatures).
- Run once per target hostname to calibrate rate limits for downstream tools (`ffuf`, `feroxbuster`, `nuclei`, `katana`).

## Core Commands

```bash
# Identify WAF on a single URL (stops at first match)
wafw00f https://app.example.com

# Check against all signatures and save JSON output
wafw00f -a -f json -o recon/waf.json https://app.example.com

# Batch check a list of live web targets
wafw00f -i recon/live_urls.txt -f json -o recon/waf_batch.json
```

## Operational Guidance
- **WAF detected**: Lower concurrency on downstream tools (`-rate 10` to `25`, `-t 5` to `10`), enable auto-calibration (`ffuf -ac`), and expect `403`/`429` throttling.
- **No WAF detected**: Still respect sensible rate limits to keep target systems stable.

## ARTEX Reporting
- Record detected WAF/CDN vendor and protection behavior via `record_fact` so other workers automatically adapt their request rates.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_wafw00f.py`
  ```bash
  python3 skills/wafw00f/scripts/run_wafw00f.py run --target "https://app.example.com" --dry-run
  python3 skills/wafw00f/scripts/run_wafw00f.py run --target "https://app.example.com" --outdir recon/wafw00f
  ```
