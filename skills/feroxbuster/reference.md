# Feroxbuster — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`feroxbuster`** (`feroxbuster`).

---

## 1. Helper Script (`scripts/run_feroxbuster.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `100s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Live base URL (e.g. https://app.example.com) |
| `--outdir recon/feroxbuster` | Destination directory for raw output (`feroxbuster.jsonl`) and `summary.json` |
| `--timeout 100` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 30` | Rate / thread / concurrency ceiling (where supported by `feroxbuster`) |
| `--dry-run` | Print the resolved command JSON without executing `feroxbuster` |
| `parse --input <FILE>` | Convert raw `feroxbuster.jsonl` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/feroxbuster/scripts/run_feroxbuster.py run --target "https://app.example.com" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/feroxbuster/summary.json
python3 skills/feroxbuster/scripts/run_feroxbuster.py run --target "https://app.example.com" --outdir recon/feroxbuster

# Parse an existing raw output file offline
python3 skills/feroxbuster/scripts/run_feroxbuster.py parse --input recon/feroxbuster/feroxbuster.jsonl --output recon/feroxbuster/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `-d 2` | Cap recursion depth to 2 levels to prevent runaway scans |
| `--auto-tune --auto-bail` | Automatically slow down on 429s and bail on persistent WAF blocks |
| `--time-limit 85s` | Strict wall-clock cap inside ARTEX's 120s limit |
| `-x json,yaml,txt,bak` | Optional extension list tailored to detected tech stack |
| `--json -o <file>` | JSONL output containing response entries and metadata |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/feroxbuster/feroxbuster.jsonl` (`parser: jsonl`)
- **Normalized Summary:** `recon/feroxbuster/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Filter response records from JSONL
```bash
jq -r 'select(.type=="response") | "[\(.status)] \(.content_length)B \(.url)"' recon/feroxbuster/feroxbuster.jsonl | sort -u | head -n 40
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Live web URLs from `httpx`.
- **Downstream Handoff:** `arjun`, `api-recon`, or targeted `nuclei` checks.
- **ARTEX Graph Actions:**
  - `insert_assets`: Register verified nested `endpoint` paths.
  - `record_fact`: Document discovered nested directories, config files, and status/admin trees.
  - `report_finding`: Validate exposed sensitive files via direct HTTP request before reporting.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Creates `.state` resume files in CWD | Always pass `--no-state` to keep workspace tidy. |
| Hits WAF block mid-scan | `--auto-bail` stops safely; review partial JSONL and lower `--rate 10`. |
