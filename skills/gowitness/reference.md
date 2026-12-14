# GoWitness — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`gowitness`** (`gowitness`).

---

## 1. Helper Script (`scripts/run_gowitness.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `90s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Single URL (https://...) or path to a file of live URLs |
| `--outdir recon/gowitness` | Destination directory for raw output (`gowitness.jsonl`) and `summary.json` |
| `--timeout 90` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 3` | Rate / thread / concurrency ceiling (where supported by `gowitness`) |
| `--dry-run` | Print the resolved command JSON without executing `gowitness` |
| `parse --input <FILE>` | Convert raw `gowitness.jsonl` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/gowitness/scripts/run_gowitness.py run --target "https://app.example.com" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/gowitness/summary.json
python3 skills/gowitness/scripts/run_gowitness.py run --target "https://app.example.com" --outdir recon/gowitness

# Parse an existing raw output file offline
python3 skills/gowitness/scripts/run_gowitness.py parse --input recon/gowitness/gowitness.jsonl --output recon/gowitness/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `scan single -u <url>` | Screenshot a single live web page |
| `scan file -f <file>` | Batch screenshot a curated list of live URLs |
| `--threads 3` | Low Chromium concurrency to respect ARTEX's 2048 MiB RAM cap |
| `--timeout 15` | Per-page render timeout in seconds |
| `--write-jsonl --write-jsonl-file` | Structured JSONL metadata (status, title, headers, screenshot filename) |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/gowitness/gowitness.jsonl` (`parser: jsonl`)
- **Normalized Summary:** `recon/gowitness/summary.json` (`count`, `preview[0..39]`, `truncated`)

### List captured pages with HTTP status and title
```bash
jq -r '"[\(.response_code)] \(.url) — \(.title // "untitled") -> \(.file_name)"' recon/gowitness/gowitness.jsonl | head -n 40
```

### Find login portals and admin dashboards by title
```bash
jq -r 'select((.title // "") | test("login|admin|dashboard|jenkins|grafana|kibana|swagger"; "i")) | "\(.url) [\(.title)]"' recon/gowitness/gowitness.jsonl
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Live web URLs from `httpx`.
- **Downstream Handoff:** Manual/agent review of high-value portals (`api-recon`, `nuclei`, `playwright-cli`).
- **ARTEX Graph Actions:**
  - `insert_assets`: Enrich `app` / `service` entries with page titles and login portal flags.
  - `record_fact`: Record exposed dashboards, default pages, and authentication portals discovered visually.
  - `report_finding`: Report unauthenticated exposed admin/monitoring dashboards after confirming access.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| OOM or slow headless Chromium | Keep `--threads 2` or `3` and cap batches to <= 25 URLs per command. |
| Blank screenshots on heavy SPAs | Use `--delay 3` for JS-heavy apps. |
