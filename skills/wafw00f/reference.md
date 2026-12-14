# wafw00f — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`wafw00f`** (`wafw00f`).

---

## 1. Helper Script (`scripts/run_wafw00f.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `60s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Single live URL (https://...) or path to live URLs file |
| `--outdir recon/wafw00f` | Destination directory for raw output (`wafw00f.json`) and `summary.json` |
| `--timeout 60` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 10` | Rate / thread / concurrency ceiling (where supported by `wafw00f`) |
| `--dry-run` | Print the resolved command JSON without executing `wafw00f` |
| `parse --input <FILE>` | Convert raw `wafw00f.json` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/wafw00f/scripts/run_wafw00f.py run --target "https://app.example.com" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/wafw00f/summary.json
python3 skills/wafw00f/scripts/run_wafw00f.py run --target "https://app.example.com" --outdir recon/wafw00f

# Parse an existing raw output file offline
python3 skills/wafw00f/scripts/run_wafw00f.py parse --input recon/wafw00f/wafw00f.json --output recon/wafw00f/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `-a` | Test all WAF signatures rather than stopping at first match |
| `-i <file>` | Batch check a file of live URLs |
| `-f json -o <file>` | Structured JSON report (`url`, `detected`, `firewall`, `manufacturer`) |
| `-p <proxy>` | Route probes through an HTTP/SOCKS proxy |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/wafw00f/wafw00f.json` (`parser: json`)
- **Normalized Summary:** `recon/wafw00f/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Print detected WAF per target URL
```bash
jq -r '.[] | "\(.url) -> detected=\(.detected) waf=\(.firewall // "none") (\(.manufacturer // "-"))"' recon/wafw00f/wafw00f.json
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Live web URLs from `httpx`.
- **Downstream Handoff:** Rate-limit calibration for `ffuf`, `feroxbuster`, `nuclei`, `katana`.
- **ARTEX Graph Actions:**
  - `insert_assets`: Annotate `app`/`service` metadata with WAF vendor.
  - `record_fact`: Record detected WAF/CDN vendor so all worker intents lower request rates accordingly.
  - `report_finding`: Informational posture signal—not a vulnerability.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| `Generic Detection` reported | Treat as rate-limited/protected and keep downstream tools <= 15 req/s with auto-calibration. |
