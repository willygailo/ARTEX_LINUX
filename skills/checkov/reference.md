# Checkov — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`checkov`** (`checkov`).

---

## 1. Helper Script (`scripts/run_checkov.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `100s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Path to IaC directory or single manifest file (e.g. ./infra) |
| `--outdir recon/checkov` | Destination directory for raw output (`checkov.json`) and `summary.json` |
| `--timeout 100` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 1` | Rate / thread / concurrency ceiling (where supported by `checkov`) |
| `--dry-run` | Print the resolved command JSON without executing `checkov` |
| `parse --input <FILE>` | Convert raw `checkov.json` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/checkov/scripts/run_checkov.py run --target "./infra" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/checkov/summary.json
python3 skills/checkov/scripts/run_checkov.py run --target "./infra" --outdir recon/checkov

# Parse an existing raw output file offline
python3 skills/checkov/scripts/run_checkov.py parse --input recon/checkov/checkov.json --output recon/checkov/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `-d <dir> / -f <file>` | Scan an IaC directory or single Terraform/K8s/Dockerfile/workflow file |
| `--framework terraform,kubernetes,dockerfile,github_actions` | Limit frameworks to keep scan fast under 100s |
| `--quiet --compact --soft-fail -o json` | Suppress passed checks and emit clean JSON |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/checkov/checkov.json` (`parser: json`)
- **Normalized Summary:** `recon/checkov/summary.json` (`count`, `preview[0..39]`, `truncated`)

### List failed IaC checks concisely
```bash
jq -r '[if type=="array" then .[] else . end] | .[].results.failed_checks[]? | "[\(.check_id)] \(.file_path):\(.file_line_range[0]) (\(.resource)) — \(.check_name)"' recon/checkov/checkov.json | head -n 50
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Local Terraform, Kubernetes, Helm, Dockerfile, or GitHub Actions directories.
- **Downstream Handoff:** Cross-check Dockerfile rules with `hadolint` and runtime posture with `aws-audit`/`gcloud-audit`.
- **ARTEX Graph Actions:**
  - `insert_assets`: N/A — IaC static auditor.
  - `record_fact`: Record failed policy check IDs, resource names, and file line ranges.
  - `report_finding`: Prioritize public exposure, privileged containers, wildcard IAM, and insecure CI triggers.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Slow scan across huge monorepo | Narrow `--framework` or target specific subdirs like `./terraform` or `./k8s`. |
