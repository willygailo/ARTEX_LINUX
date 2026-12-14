# Nikto — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`nikto`** (`nikto`).

---

## 1. Helper Script (`scripts/run_nikto.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `100s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Authorized web URL (e.g. https://app.example.com) |
| `--outdir recon/nikto` | Destination directory for raw output (`nikto.json`) and `summary.json` |
| `--timeout 100` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 10` | Rate / thread / concurrency ceiling (where supported by `nikto`) |
| `--dry-run` | Print the resolved command JSON without executing `nikto` |
| `parse --input <FILE>` | Convert raw `nikto.json` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/nikto/scripts/run_nikto.py run --target "https://app.example.com" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/nikto/summary.json
python3 skills/nikto/scripts/run_nikto.py run --target "https://app.example.com" --outdir recon/nikto

# Parse an existing raw output file offline
python3 skills/nikto/scripts/run_nikto.py parse --input recon/nikto/nikto.json --output recon/nikto/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `-h <url>` | Target web server URL |
| `-Tuning 123b` | Non-intrusive checks: interesting files, misconfigs, info disclosure, software ID (excludes DoS) |
| `-maxtime 85s -nointeractive` | Safe time cap and non-interactive execution inside ARTEX |
| `-Format json -o <file>` | Structured JSON output of detected server issues |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/nikto/nikto.json` (`parser: json`)
- **Normalized Summary:** `recon/nikto/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Extract vulnerability entries from Nikto JSON
```bash
jq -r '.vulnerabilities[]? | "[\(.id)] \(.method) \(.url) — \(.msg)"' recon/nikto/nikto.json | head -n 40
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Live legacy web servers (Apache/Nginx/IIS) from `httpx` / `whatweb`.
- **Downstream Handoff:** Manual `curl` confirmation through `127.0.0.1:8788` for evidence.
- **ARTEX Graph Actions:**
  - `insert_assets`: Register verified exposed paths via `insert_assets`.
  - `record_fact`: Log missing security headers, server banners, and HTTP method configuration.
  - `report_finding`: Always confirm Nikto alerts manually—custom 200 error pages frequently trigger false positives.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Many false positives on SPA / custom 404 | Verify each flagged path with `curl -i` and compare body length against a random nonexistent path. |
