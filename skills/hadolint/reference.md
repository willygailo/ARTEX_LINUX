# Hadolint — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`hadolint`** (`hadolint`).

---

## 1. Helper Script (`scripts/run_hadolint.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `60s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Path to Dockerfile (e.g. ./Dockerfile) |
| `--outdir recon/hadolint` | Destination directory for raw output (`hadolint.json`) and `summary.json` |
| `--timeout 60` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 1` | Rate / thread / concurrency ceiling (where supported by `hadolint`) |
| `--dry-run` | Print the resolved command JSON without executing `hadolint` |
| `parse --input <FILE>` | Convert raw `hadolint.json` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/hadolint/scripts/run_hadolint.py run --target "./Dockerfile" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/hadolint/summary.json
python3 skills/hadolint/scripts/run_hadolint.py run --target "./Dockerfile" --outdir recon/hadolint

# Parse an existing raw output file offline
python3 skills/hadolint/scripts/run_hadolint.py parse --input recon/hadolint/hadolint.json --output recon/hadolint/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `-f json <Dockerfile>` | Emit structured JSON array (`level`, `code`, `file`, `line`, `message`) |
| `--failure-threshold error` | Control exit code threshold for CI/automation |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/hadolint/hadolint.json` (`parser: json`)
- **Normalized Summary:** `recon/hadolint/summary.json` (`count`, `preview[0..39]`, `truncated`)

### List Dockerfile security and ShellCheck findings
```bash
jq -r '.[] | "[\(.level)] \(.code) @ \(.file):\(.line) — \(.message)"' recon/hadolint/hadolint.json | head -n 50
```

### Audit all Dockerfiles in a repo
```bash
find ./target-repo -maxdepth 4 -name 'Dockerfile*' -exec hadolint -f json {} + > recon/hadolint/all.json || true
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Repository Dockerfiles.
- **Downstream Handoff:** Cross-check built images with `trivy` / `grype` and IaC policies with `checkov`.
- **ARTEX Graph Actions:**
  - `insert_assets`: N/A — Dockerfile linter.
  - `record_fact`: Log `DL3002` (root user), `DL3006`/`DL3007` (unpinned base tags), `DL3020`, and ShellCheck issues.
  - `report_finding`: Report high-impact container hardening flaws (`USER root`, piped `curl | sh`, unpinned `:latest` prod images).

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Returns exit code `1` on lint warnings | Normal (`run_hadolint.py` accepts exit `0` and `1`). |
