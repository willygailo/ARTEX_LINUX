# theHarvester — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`theharvester`** (`theHarvester`).

---

## 1. Helper Script (`scripts/run_theharvester.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `90s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Authorized root domain (e.g. example.com) |
| `--outdir recon/theharvester` | Destination directory for raw output (`harvester.json`) and `summary.json` |
| `--timeout 90` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 20` | Rate / thread / concurrency ceiling (where supported by `theHarvester`) |
| `--dry-run` | Print the resolved command JSON without executing `theHarvester` |
| `parse --input <FILE>` | Convert raw `harvester.json` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/theharvester/scripts/run_theharvester.py run --target "example.com" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/theharvester/summary.json
python3 skills/theharvester/scripts/run_theharvester.py run --target "example.com" --outdir recon/theharvester

# Parse an existing raw output file offline
python3 skills/theharvester/scripts/run_theharvester.py parse --input recon/theharvester/harvester.json --output recon/theharvester/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `-d <domain>` | Target root domain |
| `-b <sources>` | Comma-separated passive sources (prefer API-free reliable ones) |
| `-l 200` | Cap result count to finish cleanly under 90s |
| `-f <prefix>` | Writes `<prefix>.json` and `<prefix>.xml` |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/theharvester/harvester.json` (`parser: json`)
- **Normalized Summary:** `recon/theharvester/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Extract unique discovered hostnames from JSON
```bash
jq -r '.hosts[]?' recon/theharvester/harvester.json | cut -d: -f1 | sort -u > recon/harvester_hosts.txt
```

### Summary counts (hosts, IPs, emails)
```bash
jq '{hosts: (.hosts//[]|length), ips: (.ips//[]|length), emails: (.emails//[]|length)}' recon/theharvester/harvester.json
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Authorized root domains.
- **Downstream Handoff:** `dnsx` (verify hostnames), `subfinder`/`amass` merge.
- **ARTEX Graph Actions:**
  - `insert_assets`: Register verified live `subdomain` and `ip` nodes after `dnsx`.
  - `record_fact`: Document OSINT footprint, public email naming patterns, and newly discovered hosts.
  - `report_finding`: Informational OSINT—never use harvested emails for unauthorized phishing or login attempts.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Some engines fail or rate-limit | Stick to `crtsh,hackertarget,rapiddns,urlscan,subdomaincenter` when no extra API keys are configured. |
