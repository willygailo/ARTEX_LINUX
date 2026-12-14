# Grype — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`grype`** (`grype`).

---

## 1. Helper Script (`scripts/run_grype.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `100s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | dir:<path>, sbom:<file>, or container image (e.g. dir:./target-repo) |
| `--outdir recon/grype` | Destination directory for raw output (`grype.json`) and `summary.json` |
| `--timeout 100` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 1` | Rate / thread / concurrency ceiling (where supported by `grype`) |
| `--dry-run` | Print the resolved command JSON without executing `grype` |
| `parse --input <FILE>` | Convert raw `grype.json` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/grype/scripts/run_grype.py run --target "dir:./target-repo" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/grype/summary.json
python3 skills/grype/scripts/run_grype.py run --target "dir:./target-repo" --outdir recon/grype

# Parse an existing raw output file offline
python3 skills/grype/scripts/run_grype.py parse --input recon/grype/grype.json --output recon/grype/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `dir:<path>` | Scan a local project directory for dependency vulnerabilities |
| `sbom:<file>` | Scan a CycloneDX/SPDX/Syft SBOM JSON file |
| `--only-fixed` | Filter to actionable CVEs that have an available patched release |
| `-o json --file <file>` | Structured JSON output |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/grype/grype.json` (`parser: json`)
- **Normalized Summary:** `recon/grype/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Generate SBOM with syft then scan with grype
```bash
syft dir:./target-repo -o syft-json=recon/grype/sbom.json && grype sbom:recon/grype/sbom.json --only-fixed -o json --file recon/grype/grype.json
```

### Extract Critical and High fixed CVEs
```bash
jq -r '.matches[] | select(.vulnerability.severity=="Critical" or .vulnerability.severity=="High") | "[\(.vulnerability.severity)] \(.artifact.name)@\(.artifact.version) -> \(.vulnerability.id) (fix: \(.vulnerability.fix.versions[0] // "n/a"))"' recon/grype/grype.json | sort -u | head -n 40
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Local repos, container images, or `syft` SBOMs.
- **Downstream Handoff:** Cross-validation with `trivy` and `osv-scanner`.
- **ARTEX Graph Actions:**
  - `insert_assets`: N/A — SBOM/dependency vulnerability scanner.
  - `record_fact`: Record package versions, CVE IDs, and fix versions.
  - `report_finding`: Report confirmed High/Critical CVEs in production dependencies with upgrade targets.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| First run fetches Anchore vulnerability DB | Run once and reuse cached DB; avoid running multiple Grype instances concurrently. |
