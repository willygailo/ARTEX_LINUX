# OSV-Scanner — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`osv-scanner`** (`osv-scanner`).

---

## 1. Helper Script (`scripts/run_osv_scanner.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `90s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Path to local repo directory or lockfile (e.g. ./target-repo) |
| `--outdir recon/osv-scanner` | Destination directory for raw output (`osv.json`) and `summary.json` |
| `--timeout 90` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 1` | Rate / thread / concurrency ceiling (where supported by `osv-scanner`) |
| `--dry-run` | Print the resolved command JSON without executing `osv-scanner` |
| `parse --input <FILE>` | Convert raw `osv.json` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/osv-scanner/scripts/run_osv_scanner.py run --target "./target-repo" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/osv-scanner/summary.json
python3 skills/osv-scanner/scripts/run_osv_scanner.py run --target "./target-repo" --outdir recon/osv-scanner

# Parse an existing raw output file offline
python3 skills/osv-scanner/scripts/run_osv_scanner.py parse --input recon/osv-scanner/osv.json --output recon/osv-scanner/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `scan source -r <dir>` | Recursively discover and audit all supported lockfiles |
| `--lockfile <file>` | Audit a single lockfile (`package-lock.json`, `go.mod`, `requirements.txt`, `Cargo.lock`) |
| `--sbom <file>` | Audit a CycloneDX or SPDX SBOM |
| `--format json --output <file>` | Structured OSV JSON output |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/osv-scanner/osv.json` (`parser: json`)
- **Normalized Summary:** `recon/osv-scanner/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Summarize vulnerable packages and OSV/CVE IDs
```bash
jq -r '.results[]? | .source.path as $s | .packages[]? | .package as $p | .vulnerabilities[]? | "\($s) | \($p.name)@\($p.version) -> \(.id): \(.summary // "")"' recon/osv-scanner/osv.json | sort -u | head -n 50
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Local source repositories or SBOMs.
- **Downstream Handoff:** Dependency patch verification and comparison with `trivy` / `grype`.
- **ARTEX Graph Actions:**
  - `insert_assets`: N/A — lockfile vulnerability auditor.
  - `record_fact`: Record lockfile paths, vulnerable package versions, and OSV/GHSA/CVE identifiers.
  - `report_finding`: Report confirmed vulnerabilities in runtime (non-dev) dependencies with remediation versions.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Returns exit code `1` when vulnerabilities exist | Expected behavior (`run_osv_scanner.py` accepts exit codes `0` and `1`). |
