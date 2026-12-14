# Dalfox (Reflection & Encoding Analysis) — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`dalfox`** (`dalfox`).

---

## 1. Helper Script (`scripts/run_dalfox.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `90s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Single parameterized URL (or file of curated parameterized URLs) |
| `--outdir recon/dalfox` | Destination directory for raw output (`dalfox.json`) and `summary.json` |
| `--timeout 90` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 5` | Rate / thread / concurrency ceiling (where supported by `dalfox`) |
| `--dry-run` | Print the resolved command JSON without executing `dalfox` |
| `parse --input <FILE>` | Convert raw `dalfox.json` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/dalfox/scripts/run_dalfox.py run --target "https://app.example.com/search?q=test" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/dalfox/summary.json
python3 skills/dalfox/scripts/run_dalfox.py run --target "https://app.example.com/search?q=test" --outdir recon/dalfox

# Parse an existing raw output file offline
python3 skills/dalfox/scripts/run_dalfox.py parse --input recon/dalfox/dalfox.json --output recon/dalfox/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `--only-discovery` | Safe reflection & output-encoding check without active exploit verification |
| `--skip-bav --skip-grepping` | Disable noisy extra checks to keep output clean and polite |
| `-w 5 --delay 200 --timeout 10` | Low concurrency and 200ms pacing |
| `--format json -o <file>` | Structured JSON output of reflected parameters and contexts |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/dalfox/dalfox.json` (`parser: json`)
- **Normalized Summary:** `recon/dalfox/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Summarize reflected parameter contexts from JSON
```bash
python3 skills/dalfox/scripts/run_dalfox.py parse --input recon/dalfox/dalfox.json
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Live parameterized URLs from `katana`, `gau`, `paramspider`, or `arjun`.
- **Downstream Handoff:** Manual output-encoding & Content-Security-Policy (CSP) verification.
- **ARTEX Graph Actions:**
  - `insert_assets`: Annotate parameterized `endpoint` entries.
  - `record_fact`: Record reflected parameter names, HTML/attribute/JS context, and CSP header posture.
  - `report_finding`: Report confirmed missing context-aware output encoding or weak CSP with remediation guidance.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Large URL list times out | Cap input file to `head -n 20` high-signal live parameterized URLs per run. |
