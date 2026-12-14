# Cloudlist — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`cloudlist`** (`cloudlist`).

---

## 1. Helper Script (`scripts/run_cloudlist.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `90s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Provider filter (e.g. 'all', 'aws', 'gcp', 'cloudflare') |
| `--outdir recon/cloudlist` | Destination directory for raw output (`cloudlist.jsonl`) and `summary.json` |
| `--timeout 90` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 10` | Rate / thread / concurrency ceiling (where supported by `cloudlist`) |
| `--dry-run` | Print the resolved command JSON without executing `cloudlist` |
| `parse --input <FILE>` | Convert raw `cloudlist.jsonl` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/cloudlist/scripts/run_cloudlist.py run --target "all" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/cloudlist/summary.json
python3 skills/cloudlist/scripts/run_cloudlist.py run --target "all" --outdir recon/cloudlist

# Parse an existing raw output file offline
python3 skills/cloudlist/scripts/run_cloudlist.py parse --input recon/cloudlist/cloudlist.jsonl --output recon/cloudlist/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `-p aws,gcp,cloudflare` | Restrict inventory to specific configured cloud providers |
| `-host / -ip` | Export only hostnames or only IP addresses |
| `-json -o <file>` | Structured JSONL records (`provider`, `service`, `hostname`, `ip`) |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/cloudlist/cloudlist.jsonl` (`parser: jsonl`)
- **Normalized Summary:** `recon/cloudlist/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Group discovered cloud assets by provider and service
```bash
jq -r '"\(.provider) | \(.service) | \(.hostname // .ip)"' recon/cloudlist/cloudlist.jsonl | sort -u | head -n 50
```

### Extract cloud hostnames for httpx liveness check
```bash
jq -r 'select(.hostname) | .hostname' recon/cloudlist/cloudlist.jsonl | sort -u > recon/cloud_hosts.txt
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Configured read-only provider credentials in `~/.config/cloudlist/provider-config.yaml`.
- **Downstream Handoff:** `dnsx` and `httpx` to spot orphaned or misconfigured public endpoints.
- **ARTEX Graph Actions:**
  - `insert_assets`: Register verified in-scope cloud hostnames and public `ip` assets.
  - `record_fact`: Document cloud footprint across providers, DNS zones, and orphaned load balancers.
  - `report_finding`: Escalate verified dangling cloud DNS or unintentionally public services after live confirmation.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Empty output | Check that `~/.config/cloudlist/provider-config.yaml` exists and has read-only credentials (never print its contents). |
