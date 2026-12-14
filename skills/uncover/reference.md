# Uncover — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`uncover`** (`uncover`).

---

## 1. Helper Script (`scripts/run_uncover.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `60s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Search query (e.g. 'ssl:"example.com"') or file of queries |
| `--outdir recon/uncover` | Destination directory for raw output (`uncover.jsonl`) and `summary.json` |
| `--timeout 60` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 20` | Rate / thread / concurrency ceiling (where supported by `uncover`) |
| `--dry-run` | Print the resolved command JSON without executing `uncover` |
| `parse --input <FILE>` | Convert raw `uncover.jsonl` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/uncover/scripts/run_uncover.py run --target "ssl:"example.com"" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/uncover/summary.json
python3 skills/uncover/scripts/run_uncover.py run --target "ssl:"example.com"" --outdir recon/uncover

# Parse an existing raw output file offline
python3 skills/uncover/scripts/run_uncover.py parse --input recon/uncover/uncover.jsonl --output recon/uncover/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `-q <query>` | Search query across configured internet search engines |
| `-e <engine>` | Restrict to specific engines (`shodan,censys,fofa,quake,hunter`) |
| `-l <limit>` | Cap maximum results returned (default 100) |
| `-json -o <file>` | Structured JSONL records (`ip`, `port`, `host`, `source`) |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/uncover/uncover.jsonl` (`parser: jsonl`)
- **Normalized Summary:** `recon/uncover/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Extract unique ip:port candidates
```bash
jq -r '"\(.ip):\(.port)"' recon/uncover/uncover.jsonl | sort -u > recon/uncover_ports.txt
```

### Breakdown by search engine source
```bash
jq -r '.source' recon/uncover/uncover.jsonl | sort | uniq -c
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Authorized domain/org names and SSL CN/favicon hashes from `httpx`.
- **Downstream Handoff:** `httpx` / `nmap` (live verification of passive leads).
- **ARTEX Graph Actions:**
  - `insert_assets`: Register verified live hosts/ports after confirming scope and reachability.
  - `record_fact`: Log passively exposed hosts, non-standard ports, and shadow infrastructure.
  - `report_finding`: Always verify passively found services live before creating a finding.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Zero results returned | Verify engine API keys in `~/.config/uncover/provider-config.yaml`. |
| Out-of-scope CDN/shared hosts | Cross-check IP ownership with `asnmap`/`cdncheck` before active probing. |
