---
name: uncover
description: Multi-engine passive exposed-host search CLI querying Shodan, Censys, FOFA, Quake, and Hunter APIs without touching targets.
when_to_use: Passively discovering internet-facing hosts, ports, SSL certificates, or exposed services for an authorized organization when search API keys are configured.
compatibility: Linux/Kali
---

# Uncover — Multi-Engine Passive Surface Search

**Binary:** `~/go/bin/uncover`

## Scope & Guardrails
- Completely passive—queries third-party internet scan engines, sending zero packets to the target.
- Requires API keys configured in `~/.config/uncover/provider-config.yaml` (or env vars such as `SHODAN_API_KEY`, `CENSYS_API_ID`/`CENSYS_API_SECRET`). Check availability before running large queries.
- Always cap result volume (`-l 100`) and verify returned hosts are strictly in scope before active probing.

## Core Commands

```bash
# Query configured engines by SSL/hostname/org query and save JSONL
uncover -q 'ssl:"example.com"' -l 100 -silent -json -o recon/uncover.jsonl

# Query specific engine(s) only (e.g., shodan or censys)
uncover -e shodan -q 'hostname:example.com' -l 100 -silent -o recon/uncover_hosts.txt

# Summarize unique host:port pairs discovered passively
jq -r '"\(.ip):\(.port) (\(.host // "no-host")) [\(.source)]"' recon/uncover.jsonl | sort -u | head -n 50
```

## ARTEX Reporting
- Verify passive results against active DNS/HTTP (`dnsx` / `httpx`) before adding live assets via `insert_assets`.
- Log newly surfaced IPs, shadow subdomains, and non-standard exposed ports via `record_fact`.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_uncover.py`
  ```bash
  python3 skills/uncover/scripts/run_uncover.py run --target "ssl:"example.com"" --dry-run
  python3 skills/uncover/scripts/run_uncover.py run --target "ssl:"example.com"" --outdir recon/uncover
  ```
