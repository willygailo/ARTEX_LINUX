# Gitleaks — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`gitleaks`** (`gitleaks`).

---

## 1. Helper Script (`scripts/run_gitleaks.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `90s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Path to local git repository or directory (e.g. ./recon/js) |
| `--outdir recon/gitleaks` | Destination directory for raw output (`gitleaks.json`) and `summary.json` |
| `--timeout 90` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 1` | Rate / thread / concurrency ceiling (where supported by `gitleaks`) |
| `--dry-run` | Print the resolved command JSON without executing `gitleaks` |
| `parse --input <FILE>` | Convert raw `gitleaks.json` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/gitleaks/scripts/run_gitleaks.py run --target "./recon/js" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/gitleaks/summary.json
python3 skills/gitleaks/scripts/run_gitleaks.py run --target "./recon/js" --outdir recon/gitleaks

# Parse an existing raw output file offline
python3 skills/gitleaks/scripts/run_gitleaks.py parse --input recon/gitleaks/gitleaks.json --output recon/gitleaks/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `--source <dir>` | Target local repository or unpacked directory (auto-adds `--no-git` if no `.git`) |
| `--redact` | Always redact raw secret values in reports so tokens are not leaked into logs |
| `--report-format json --report-path <file>` | Structured JSON output parsed cleanly by `run_gitleaks.py parse` |
| `--no-git` | Scan plain files/JS bundles without git history |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/gitleaks/gitleaks.json` (`parser: json`)
- **Normalized Summary:** `recon/gitleaks/summary.json` (`count`, `preview[0..39]`, `truncated`)

### List rule IDs and file:line locations without exposing raw secrets
```bash
jq -r '.[] | "[\(.RuleID)] \(.File):\(.StartLine) (commit: \(.Commit // "dir"))"' recon/gitleaks/gitleaks.json | head -n 40
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Downloaded JS bundles (`api-recon`), unpacked APKs (`jadx`), extracted firmware (`binwalk`), or local repos.
- **Downstream Handoff:** Cross-check with `trufflehog` and manual verification (real credential vs. placeholder).
- **ARTEX Graph Actions:**
  - `insert_assets`: N/A — code/artifact audit tool.
  - `record_fact`: Record rule ID, file path, line number, and whether the secret is in active files or git history.
  - `report_finding`: Report confirmed exposed private credentials (redacted) with rotation and secret-scanning remediation.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Exit code `1` returned | Normal when leaks are detected (`run_gitleaks.py` accepts exit codes `0` and `1`). |
| Public client keys or example strings | Verify whether the key grants privileged access vs. public frontend identifiers (e.g., Firebase public API key). |
