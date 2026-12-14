---
name: amass
description: Deep passive attack-surface, ASN, CIDR, and subdomain discovery using OWASP Amass.
when_to_use: When subfinder alone is insufficient and you need ASN/organization mapping, certificate/WHOIS linkages, or deeper passive domain graphs.
compatibility: Linux/Kali
mcps: browser
---

# OWASP Amass — Attack Surface & ASN Enumeration

**Binary:** `/usr/bin/amass`

## Scope & Guardrails
- Prefer **passive mode** (`-passive`) first; active brute-forcing easily exceeds ARTEX's 120s timeout and 2048 MiB memory ceiling.
- Always cap execution with `-timeout <minutes>` (use `1` or `2` minutes per invocation) and store outputs in `recon/`.
- Verify every discovered ASN/CIDR/subdomain is within authorized scope before probing.

## Core Commands

```bash
# Passive subdomain enumeration with strict 1-minute cap
amass enum -passive -d example.com -timeout 1 -o recon/amass_subs.txt

# Organization / ASN intelligence (discover related root domains or netblocks)
amass intel -org "Example Corp" -timeout 1 -o recon/amass_asn.txt

# Reverse WHOIS / domain intel by ASN
amass intel -asn 15169 -timeout 1 -o recon/amass_asn_domains.txt

# Extract clean hostnames and merge into master list
grep -Eo '([a-zA-Z0-9_-]+\.)+example\.com' recon/amass_subs.txt | sort -u | anew recon/subdomains_raw.txt
```

## Resource & Reliability Tips
- Amass v4 outputs relationship lines (`fqdn --> a_record --> ip`) rather than bare hostnames; always parse with `grep` or `awk` before piping to `dnsx` or `httpx`.
- Avoid `-brute` inside Amass—use `puredns` + `massdns` instead for faster, wildcard-safe DNS bruteforcing.

## ARTEX Reporting
- Feed confirmed in-scope domains/subdomains and IPs into `insert_assets`.
- Log discovered ASNs, netblocks, and third-party CNAME targets (potential dangling DNS) via `record_fact`.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_amass.py`
  ```bash
  python3 skills/amass/scripts/run_amass.py run --target "example.com" --dry-run
  python3 skills/amass/scripts/run_amass.py run --target "example.com" --outdir recon/amass
  ```
