# ParamSpider — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`paramspider`** (`paramspider`).

---

## 1. Helper Script (`scripts/run_paramspider.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `90s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Authorized root domain (e.g. example.com) |
| `--outdir recon/paramspider` | Destination directory for raw output (`paramspider.txt`) and `summary.json` |
| `--timeout 90` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 5` | Rate / thread / concurrency ceiling (where supported by `paramspider`) |
| `--dry-run` | Print the resolved command JSON without executing `paramspider` |
| `parse --input <FILE>` | Convert raw `paramspider.txt` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/paramspider/scripts/run_paramspider.py run --target "example.com" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/paramspider/summary.json
python3 skills/paramspider/scripts/run_paramspider.py run --target "example.com" --outdir recon/paramspider

# Parse an existing raw output file offline
python3 skills/paramspider/scripts/run_paramspider.py parse --input recon/paramspider/paramspider.txt --output recon/paramspider/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `-d <domain>` | Mine archived parameterized URLs from Wayback Machine passively |
| `-l <file>` | Batch mine multiple authorized domains |
| `-s` | Stream discovered URLs to stdout (also saves `results/<domain>.txt`) |
| `--proxy <url>` | Optional proxy for outbound archive queries |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/paramspider/paramspider.txt` (`parser: lines`)
- **Normalized Summary:** `recon/paramspider/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Deduplicate mined parameterized URLs with uro
```bash
uro -i results/example.com.txt -o recon/paramspider/clean.txt && wc -l recon/paramspider/clean.txt
```

### Verify which historical parameterized URLs are still live
```bash
head -n 100 recon/paramspider/clean.txt | httpx -silent -sc -cl -title -rl 30 -o recon/paramspider/live.txt
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Authorized root domains.
- **Downstream Handoff:** `uro` → `httpx` (liveness check) → `dalfox` (safe reflection check) / manual validation.
- **ARTEX Graph Actions:**
  - `insert_assets`: Register only live-verified parameterized `endpoint` URLs.
  - `record_fact`: Document recurring historical parameter names (`id`, `url`, `next`, `file`, `q`).
  - `report_finding`: Confirm live endpoint behavior before reporting any validation flaw.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Wayback archive returns empty or times out | Supplement with `gau` and `katana`. |
