# dnsx — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`dnsx`** (`dnsx`).

---

## 1. Helper Script (`scripts/run_dnsx.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `90s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Subdomain list file (e.g. recon/subdomains_raw.txt) or single hostname |
| `--outdir recon/dnsx` | Destination directory for raw output (`dnsx.jsonl`) and `summary.json` |
| `--timeout 90` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 100` | Rate / thread / concurrency ceiling (where supported by `dnsx`) |
| `--dry-run` | Print the resolved command JSON without executing `dnsx` |
| `parse --input <FILE>` | Convert raw `dnsx.jsonl` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/dnsx/scripts/run_dnsx.py run --target "recon/subdomains_raw.txt" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/dnsx/summary.json
python3 skills/dnsx/scripts/run_dnsx.py run --target "recon/subdomains_raw.txt" --outdir recon/dnsx

# Parse an existing raw output file offline
python3 skills/dnsx/scripts/run_dnsx.py parse --input recon/dnsx/dnsx.jsonl --output recon/dnsx/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `-l <file>` | Input list of candidate hostnames |
| `-a -aaaa -cname -mx -txt -ns` | Query multiple DNS record types in one pass |
| `-wd <domain>` | Enable wildcard DNS filtering for a root domain |
| `-ptr -resp` | Reverse PTR lookup on authorized IP addresses |
| `-rl <n> -t <n>` | Rate limit and concurrency caps to avoid resolver saturation |
| `-json -o <file>` | Structured JSONL output with resolved IPs, CNAMEs, and status codes |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/dnsx/dnsx.jsonl` (`parser: jsonl`)
- **Normalized Summary:** `recon/dnsx/summary.json` (`count`, `preview[0..39]`, `truncated`)

### List live hostnames only
```bash
jq -r '.host' recon/dnsx/dnsx.jsonl | sort -u > recon/live_subs.txt
```

### Extract unique resolved IPv4 addresses
```bash
jq -r '.a[]?' recon/dnsx/dnsx.jsonl | sort -u > recon/ips.txt
```

### Inspect CNAME chains for dangling cloud targets
```bash
jq -r 'select(.cname) | "\(.host) -> \(.cname | join(", "))"' recon/dnsx/dnsx.jsonl | head -n 40
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** `subfinder`, `amass`, `puredns`, `tlsx`, or `theharvester`.
- **Downstream Handoff:** `httpx` (HTTP probing), `cdncheck` / `asnmap` (IP triage), `naabu` (port discovery).
- **ARTEX Graph Actions:**
  - `insert_assets`: Register verified live `subdomain` and resolved `ip` nodes.
  - `record_fact`: Document CNAME targets, SPF/DMARC/TXT metadata, wildcard DNS behavior, and RFC1918 leaks.
  - `report_finding`: Report confirmed dangling DNS takeovers or exposed internal DNS zones with dig/HTTP proof.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Wildcard catch-all returns same IP for every name | Re-run with `-wd example.com` or deduplicate by resolved IP frequency. |
| Local resolver throttling | Lower `-rl 50 -t 25` or pass `-r 1.1.1.1,8.8.8.8`. |
