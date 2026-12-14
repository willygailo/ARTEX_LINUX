# Nuclei — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`nuclei`** (`nuclei`).

---

## 1. Helper Script (`scripts/run_nuclei.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `100s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Single live URL (https://...) or path to live URLs file |
| `--outdir recon/nuclei` | Destination directory for raw output (`nuclei.jsonl`) and `summary.json` |
| `--timeout 100` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 30` | Rate / thread / concurrency ceiling (where supported by `nuclei`) |
| `--dry-run` | Print the resolved command JSON without executing `nuclei` |
| `parse --input <FILE>` | Convert raw `nuclei.jsonl` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/nuclei/scripts/run_nuclei.py run --target "https://app.example.com" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/nuclei/summary.json
python3 skills/nuclei/scripts/run_nuclei.py run --target "https://app.example.com" --outdir recon/nuclei

# Parse an existing raw output file offline
python3 skills/nuclei/scripts/run_nuclei.py parse --input recon/nuclei/nuclei.jsonl --output recon/nuclei/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `-t <template-dir> / -tags <tech>` | Scope templates strictly to detected stack or misconfiguration/exposure folders |
| `-etags dos,fuzz,intrusive` | Always exclude intrusive and denial-of-service templates |
| `-rl 30 -c 10 -timeout 8` | Conservative rate limit and concurrency for ARTEX |
| `-jsonl -o <file>` | Structured JSONL findings (`template-id`, `info.severity`, `matched-at`) |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/nuclei/nuclei.jsonl` (`parser: jsonl`)
- **Normalized Summary:** `recon/nuclei/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Summarize matched templates by severity and URL
```bash
jq -r '"[\(.info.severity)] \(.["template-id"]) -> \(.["matched-at"])"' recon/nuclei/nuclei.jsonl | sort -u | head -n 40
```

### Stack-specific CVE check by tag
```bash
nuclei -l recon/live_urls.txt -tags nginx,spring -severity medium,high,critical -etags dos,intrusive -rl 30 -c 10 -silent -jsonl -o recon/nuclei/cves.jsonl
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Fingerprinted live web URLs from `httpx` and `whatweb`.
- **Downstream Handoff:** Direct manual `curl` confirmation through `127.0.0.1:8788` before reporting.
- **ARTEX Graph Actions:**
  - `insert_assets`: Register newly surfaced exposed endpoints via `insert_assets`.
  - `record_fact`: Log informational exposure templates, panel detections, and header/config checks.
  - `report_finding`: Always verify medium/high/critical matches manually with HTTP proof before calling `report_finding`.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Scan exceeds 100s timeout | Never run all templates at once; filter by `-tags <detected-stack>` or a single template subfolder. |
