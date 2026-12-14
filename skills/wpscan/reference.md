# WPScan — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`wpscan`** (`wpscan`).

---

## 1. Helper Script (`scripts/run_wpscan.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `100s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Authorized WordPress site URL (e.g. https://wp.example.com) |
| `--outdir recon/wpscan` | Destination directory for raw output (`wpscan.json`) and `summary.json` |
| `--timeout 100` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 5` | Rate / thread / concurrency ceiling (where supported by `wpscan`) |
| `--dry-run` | Print the resolved command JSON without executing `wpscan` |
| `parse --input <FILE>` | Convert raw `wpscan.json` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/wpscan/scripts/run_wpscan.py run --target "https://wp.example.com" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/wpscan/summary.json
python3 skills/wpscan/scripts/run_wpscan.py run --target "https://wp.example.com" --outdir recon/wpscan

# Parse an existing raw output file offline
python3 skills/wpscan/scripts/run_wpscan.py parse --input recon/wpscan/wpscan.json --output recon/wpscan/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `--enumerate vp,vt,cb,dbe,u` | Safe enumeration of vulnerable plugins/themes, config backups, DB exports, and users |
| `--plugins-detection mixed` | Balanced passive + light active plugin version detection |
| `--max-threads 5 --throttle 200` | Polite concurrency and 200ms request pacing |
| `--format json -o <file>` | Structured JSON output |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/wpscan/wpscan.json` (`parser: json`)
- **Normalized Summary:** `recon/wpscan/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Summarize WordPress core, users, plugins, and themes
```bash
jq -r '{version: .version.number, users: (.users // {} | keys), plugins: (.plugins // {} | to_entries | map("\(.key)@\(.value.version.number // "?")")), themes: (.themes // {} | to_entries | map("\(.key)@\(.value.version.number // "?")"))}' recon/wpscan/wpscan.json
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** WordPress sites identified by `whatweb` or `httpx`.
- **Downstream Handoff:** `cvemap` / `nuclei -tags wordpress` for version verification.
- **ARTEX Graph Actions:**
  - `insert_assets`: Register WordPress routes (`/wp-json/`, `/xmlrpc.php`, `/wp-login.php`).
  - `record_fact`: Log core/plugin/theme versions, exposed user lists, and config backup artifacts.
  - `report_finding`: Verify any plugin/theme vulnerability against exact installed version before reporting.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Exit code `5` returned | WPScan returns `5` when target has findings (`run_wpscan.py` accepts exit codes `0` and `5`). |
| No CVE data shown | Set `WPSCAN_API_TOKEN` in environment for live WPVulnDB correlation or cross-check versions with `cvemap`. |
