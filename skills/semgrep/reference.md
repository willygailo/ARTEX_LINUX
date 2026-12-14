# Semgrep — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`semgrep`** (`semgrep`).

---

## 1. Helper Script (`scripts/run_semgrep.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `100s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Path to local source directory or file (e.g. ./target-repo) |
| `--outdir recon/semgrep` | Destination directory for raw output (`semgrep.json`) and `summary.json` |
| `--timeout 100` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 2` | Rate / thread / concurrency ceiling (where supported by `semgrep`) |
| `--dry-run` | Print the resolved command JSON without executing `semgrep` |
| `parse --input <FILE>` | Convert raw `semgrep.json` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/semgrep/scripts/run_semgrep.py run --target "./target-repo" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/semgrep/summary.json
python3 skills/semgrep/scripts/run_semgrep.py run --target "./target-repo" --outdir recon/semgrep

# Parse an existing raw output file offline
python3 skills/semgrep/scripts/run_semgrep.py parse --input recon/semgrep/semgrep.json --output recon/semgrep/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `--config p/owasp-top-ten --config p/security-audit` | High-signal OWASP and security audit rulesets |
| `--config p/javascript|p/python|p/golang` | Language-specific security packs |
| `--metrics=off --quiet --timeout 30` | Disable telemetry and cap per-file parsing time |
| `--json --output <file>` | Structured JSON findings with `check_id`, `path`, `start.line`, `extra.severity` |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/semgrep/semgrep.json` (`parser: json`)
- **Normalized Summary:** `recon/semgrep/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Compact severity/rule/location list
```bash
jq -r '.results[] | "[\(.extra.severity)] \(.check_id) @ \(.path):\(.start.line)"' recon/semgrep/semgrep.json | head -n 50
```

### Count findings grouped by rule ID
```bash
jq -r '.results[].check_id' recon/semgrep/semgrep.json | sort | uniq -c | sort -rn | head -n 25
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Authorized source code repos, unpacked web bundles, or decompiled Java (`jadx`).
- **Downstream Handoff:** Manual source-line inspection to confirm reachability and rule out test/dead code.
- **ARTEX Graph Actions:**
  - `insert_assets`: N/A — SAST engine.
  - `record_fact`: Log candidate code sinks (`path:line`, `check_id`) and framework patterns.
  - `report_finding`: Always read the flagged code lines to confirm exploitability/reachability before calling `report_finding`.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Hits inside `tests/`, `mocks/`, or `dist/` | Pass `-- --exclude tests --exclude dist --exclude node_modules`. |
