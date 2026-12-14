# Bandit — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`bandit`** (`bandit`).

---

## 1. Helper Script (`scripts/run_bandit.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `90s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Path to Python repository or file (e.g. ./target-repo) |
| `--outdir recon/bandit` | Destination directory for raw output (`bandit.json`) and `summary.json` |
| `--timeout 90` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 1` | Rate / thread / concurrency ceiling (where supported by `bandit`) |
| `--dry-run` | Print the resolved command JSON without executing `bandit` |
| `parse --input <FILE>` | Convert raw `bandit.json` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/bandit/scripts/run_bandit.py run --target "./target-repo" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/bandit/summary.json
python3 skills/bandit/scripts/run_bandit.py run --target "./target-repo" --outdir recon/bandit

# Parse an existing raw output file offline
python3 skills/bandit/scripts/run_bandit.py parse --input recon/bandit/bandit.json --output recon/bandit/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `-r <dir>` | Recursive Python AST security scan |
| `-ll -ii` | Filter to Medium/High severity AND Medium/High confidence for low noise |
| `-x <dirs>` | Exclude virtualenvs and test directories |
| `-f json -o <file>` | Structured JSON findings (`test_id`, `filename`, `line_number`, `issue_text`) |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/bandit/bandit.json` (`parser: json`)
- **Normalized Summary:** `recon/bandit/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Compact severity/rule/file:line table
```bash
jq -r '.results[] | "[\(.issue_severity)/\(.issue_confidence)] \(.test_id) (\(.test_name)) @ \(.filename):\(.line_number) — \(.issue_text)"' recon/bandit/bandit.json | head -n 50
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Authorized Python backend or script repositories.
- **Downstream Handoff:** Manual source review + `semgrep` cross-checking.
- **ARTEX Graph Actions:**
  - `insert_assets`: N/A — Python SAST tool.
  - `record_fact`: Log flagged Python security anti-patterns (`B602`, `B301`, `B506`, `B608`, `B105`).
  - `report_finding`: Verify untrusted input reachability on exact source lines before reporting.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Returns exit code `1` when issues are found | Expected (`run_bandit.py` treats exit `0` and `1` as clean completion). |
| Noisy `B101` assert warnings in tests | Keep `-x ./tests` and `-ll -ii`. |
