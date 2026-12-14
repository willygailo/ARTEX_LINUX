---
name: nuclei
description: Template-driven vulnerability, misconfiguration, and exposure scanner using local ~/nuclei-templates.
when_to_use: Checking authorized web services or hosts for known CVEs, exposed panels, misconfigurations, and missing security controls after fingerprinting.
compatibility: Linux/Kali
mcps: browser
---

# Nuclei — Template-Based Security Auditing

**Binary:** `~/go/bin/nuclei`  
**Templates:** `/home/willygailo/nuclei-templates`

## Scope & Guardrails
- Always scope templates to the detected stack (`-tags` or specific template folders) instead of running all templates blindly—full unguided scans exceed ARTEX's 120s timeout and generate noise.
- Always exclude intrusive/DoS checks (`-etags dos,fuzz,intrusive`) and throttle (`-rl 30 -c 10 -timeout 8`).
- Write structured JSONL (`-jsonl -o recon/nuclei.jsonl`) and manually verify any medium/high/critical match before reporting.

## Core Commands

```bash
# Targeted misconfiguration, exposure, and tech-specific scan
nuclei -u https://app.example.com \
  -t ~/nuclei-templates/http/misconfiguration \
  -t ~/nuclei-templates/http/exposures \
  -severity low,medium,high,critical \
  -etags dos,fuzz,intrusive -rl 30 -c 10 -silent \
  -jsonl -o recon/nuclei_misconfig.jsonl

# Stack-specific CVE check (e.g., nginx, spring, wordpress, jenkins, graphql)
nuclei -l recon/live_urls.txt -tags nginx,spring -severity medium,high,critical \
  -etags dos,intrusive -rl 30 -c 10 -silent \
  -jsonl -o recon/nuclei_cves.jsonl

# Summarize matches cleanly
jq -r '"[\(.info.severity)] \(.["template-id"]) -> \(.["matched-at"])"' recon/nuclei_misconfig.jsonl | sort -u | head -n 40
```

## ARTEX Reporting
- Validate template hits manually (e.g., via `curl` through `127.0.0.1:8788` so traffic evidence is captured) before calling `report_finding`.
- Record informational findings (headers, panels, version disclosures) with `record_fact`.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_nuclei.py`
  ```bash
  python3 skills/nuclei/scripts/run_nuclei.py run --target "https://app.example.com" --dry-run
  python3 skills/nuclei/scripts/run_nuclei.py run --target "https://app.example.com" --outdir recon/nuclei
  ```
