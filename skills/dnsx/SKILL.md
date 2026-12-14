---
name: dnsx
description: Fast multi-record DNS resolver, wildcard filter, and reverse PTR lookup tool.
when_to_use: Resolving candidate subdomains into live IPs/CNAMEs, filtering NXDOMAIN/wildcards, or inspecting TXT/MX/NS/SPF records.
compatibility: Linux/Kali
mcps: browser
---

# dnsx — Fast DNS Resolution & Record Analysis

**Binary:** `~/go/bin/dnsx`

## Scope & Guardrails
- Always resolve passive subdomain lists with `dnsx` before port scanning or HTTP probing to eliminate dead hosts.
- Check for wildcard DNS (`-wd example.com`) so wildcard catch-alls don't pollute the asset graph.
- Cap concurrency (`-t 50 -rl 100`) to avoid saturating local or upstream DNS resolvers.

## Core Commands

```bash
# Resolve subdomains and print A + CNAME records
dnsx -l recon/subdomains_raw.txt -silent -a -cname -resp -t 50 -o recon/dns_resolved.txt

# Output only live hostnames (ready for httpx / naabu)
dnsx -l recon/subdomains_raw.txt -silent -wd example.com -o recon/live_subs.txt

# Full DNS hygiene inspection (TXT/SPF/DMARC, MX, NS, SOA, AAAA)
dnsx -l recon/roots.txt -silent -a -aaaa -cname -mx -ns -txt -resp -json -o recon/dns_records.jsonl

# Reverse PTR lookup for an in-scope IP list or CIDR
dnsx -l recon/ips.txt -ptr -resp -silent -o recon/ptr.txt
```

## High-Signal Checks
- **CNAME targets**: Inspect `jq -r 'select(.cname) | "\(.host) -> \(.cname[])"' recon/dns_records.jsonl` for dangling cloud services (S3, GitHub Pages, Azure, Heroku).
- **TXT records**: Look for internal SaaS integrations, verification tokens, SPF `include:` ranges, and DMARC policy (`p=none` vs `p=reject`).

## ARTEX Reporting
- Register live subdomains and resolved IPs with `insert_assets`.
- Record dangling CNAME candidates, internal IP leaks in public DNS (RFC1918), or missing DMARC/SPF controls via `record_fact`.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_dnsx.py`
  ```bash
  python3 skills/dnsx/scripts/run_dnsx.py run --target "recon/subdomains_raw.txt" --dry-run
  python3 skills/dnsx/scripts/run_dnsx.py run --target "recon/subdomains_raw.txt" --outdir recon/dnsx
  ```
