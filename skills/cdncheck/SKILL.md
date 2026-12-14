---
name: cdncheck
description: Fast IP and hostname classifier identifying CDN, WAF, and major cloud providers so scanners avoid wasting time on edge nodes.
when_to_use: Filtering resolved IPs or subdomains to separate CDN/WAF edge addresses from direct origin servers or cloud-hosted workloads.
compatibility: Linux/Kali
---

# cdncheck — CDN, WAF & Cloud Classification

**Binary:** `~/go/bin/cdncheck`

## Scope & Guardrails
- Offline CIDR/ASN matching against curated CDN/WAF/cloud ranges—fast and completely passive.
- Run before port scanning (`naabu`/`nmap`) so you skip CDN edge IPs and focus only on authorized origin infrastructure.

## Core Commands

```bash
# Classify a list of IPs/subdomains with provider metadata (JSONL)
cdncheck -i recon/ips.txt -resp -silent -jsonl -o recon/cdncheck.jsonl

# Output ONLY non-CDN / non-WAF IPs (candidates for direct port discovery)
cdncheck -i recon/ips.txt -e -silent -o recon/origin_ips.txt

# Separate CDN vs Cloud vs Direct hosts quickly
jq -r '"\(.input) | cdn=\(.cdn) waf=\(.waf) cloud=\(.cloud) provider=\(.cdn_name // .waf_name // .cloud_name // "direct")"' recon/cdncheck.jsonl | head -n 50
```

## ARTEX Reporting
- Record detected CDN/WAF/cloud providers (`Cloudflare`, `Akamai`, `CloudFront`, `Fastly`, `AWS`, `GCP`, `Azure`) via `record_fact`.
- Feed filtered non-CDN authorized IPs into `naabu` / `nmap` / `tlsx`.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_cdncheck.py`
  ```bash
  python3 skills/cdncheck/scripts/run_cdncheck.py run --target "recon/ips.txt" --dry-run
  python3 skills/cdncheck/scripts/run_cdncheck.py run --target "recon/ips.txt" --outdir recon/cdncheck
  ```
