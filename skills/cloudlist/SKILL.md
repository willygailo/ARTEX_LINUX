---
name: cloudlist
description: Multi-cloud asset inventory tool for listing public IPs, DNS records, and hostnames across configured AWS, GCP, Azure, and Cloudflare accounts.
when_to_use: Enumerating authorized cloud-hosted IPs and DNS assets from configured read-only cloud credentials before external surface verification.
compatibility: Linux/Kali
---

# Cloudlist — Multi-Cloud Asset Inventory

**Binary:** `~/go/bin/cloudlist`

## Scope & Guardrails
- Read-only cloud API inventory—requires configured provider credentials in `~/.config/cloudlist/provider-config.yaml`.
- Never log or print `~/.config/cloudlist/provider-config.yaml` contents; verify configuration exists (`test -f`) before invoking.
- Scope queries by provider (`-p aws,gcp,cloudflare`) to keep results clean and auditable.

## Core Commands

```bash
# List all hostnames and IPs across configured providers (JSONL)
cloudlist -silent -json -o recon/cloudlist.jsonl

# Export only hostnames or only IP addresses for downstream probing
cloudlist -host -silent -o recon/cloud_hosts.txt
cloudlist -ip -silent -o recon/cloud_ips.txt

# Filter by specific cloud provider(s)
cloudlist -p aws,cloudflare -silent -json -o recon/cloudlist_aws_cf.jsonl
jq -r '"\(.provider) | \(.service) | \(.hostname // .ip)"' recon/cloudlist.jsonl | sort -u | head -n 50
```

## ARTEX Reporting
- Register discovered cloud domains and public IPs via `insert_assets`.
- Feed discovered cloud hostnames into `dnsx` and `httpx` to detect orphaned/unmonitored endpoints and log findings via `record_fact`.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_cloudlist.py`
  ```bash
  python3 skills/cloudlist/scripts/run_cloudlist.py run --target "all" --dry-run
  python3 skills/cloudlist/scripts/run_cloudlist.py run --target "all" --outdir recon/cloudlist
  ```
