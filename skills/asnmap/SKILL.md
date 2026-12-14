---
name: asnmap
description: Passive ASN, organization, and CIDR range mapper for discovering in-scope IP blocks from domains, IPs, or organization names.
when_to_use: Expanding authorized root domains or organization names into ASN numbers and IPv4/IPv6 CIDR blocks during external attack-surface mapping.
compatibility: Linux/Kali
---

# ASNMap — ASN & CIDR Surface Mapping

**Binary:** `~/go/bin/asnmap`

## Scope & Guardrails
- Passive lookup against public ASN databases (sends zero packets to target hosts).
- Always verify every discovered CIDR block belongs strictly to the authorized target organization before scanning any IP range.
- Output structured JSON (`-json`) or clean CIDR lists (`-silent`) into `recon/`.

## Core Commands

```bash
# Map a domain or IP to its ASN and announced CIDR ranges
asnmap -d example.com -silent -o recon/asn_cidrs.txt
asnmap -i 203.0.113.10 -json | jq .

# Map an organization name to its ASNs and CIDR ranges
asnmap -org "Example Corp" -json -o recon/asn_org.jsonl

# Batch lookup a list of resolved IPs to group by ASN / cloud provider
asnmap -f recon/ips.txt -json -o recon/asn_ips.jsonl
jq -r '"\(.as_number) | \(.as_name) | \(.as_range // [] | join(", "))"' recon/asn_ips.jsonl | sort -u | head -n 40
```

## ARTEX Reporting
- Register verified in-scope IP ranges and cloud/hosting ownership details via `record_fact`.
- Hand off confirmed non-CDN IP blocks to `cdncheck` and `naabu` for further scoping.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_asnmap.py`
  ```bash
  python3 skills/asnmap/scripts/run_asnmap.py run --target "example.com" --dry-run
  python3 skills/asnmap/scripts/run_asnmap.py run --target "example.com" --outdir recon/asnmap
  ```
