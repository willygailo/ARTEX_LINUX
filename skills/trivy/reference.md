# Trivy — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`trivy`** (`trivy`).

---

## 1. Helper Script (`scripts/run_trivy.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `100s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Local directory path (fs scan) or container image reference (e.g. myapp:latest) |
| `--outdir recon/trivy` | Destination directory for raw output (`trivy.json`) and `summary.json` |
| `--timeout 100` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 1` | Rate / thread / concurrency ceiling (where supported by `trivy`) |
| `--dry-run` | Print the resolved command JSON without executing `trivy` |
| `parse --input <FILE>` | Convert raw `trivy.json` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/trivy/scripts/run_trivy.py run --target "./target-repo" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/trivy/summary.json
python3 skills/trivy/scripts/run_trivy.py run --target "./target-repo" --outdir recon/trivy

# Parse an existing raw output file offline
python3 skills/trivy/scripts/run_trivy.py parse --input recon/trivy/trivy.json --output recon/trivy/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `fs --scanners vuln,misconfig,secret` | Scan lockfiles, IaC manifests, and secrets in a local repo |
| `image --severity HIGH,CRITICAL` | Audit container OS packages and language libraries |
| `config --severity MEDIUM,HIGH,CRITICAL` | Audit Terraform, Kubernetes, and Dockerfiles only |
| `--format json --output <file>` | Structured JSON output |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/trivy/trivy.json` (`parser: json`)
- **Normalized Summary:** `recon/trivy/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Compact HIGH/CRITICAL CVE table with fixed versions
```bash
jq -r '.Results[]? | .Target as $t | .Vulnerabilities[]? | "[\(.Severity)] \($t): \(.PkgName)@\(.InstalledVersion) -> \(.VulnerabilityID) (fix: \(.FixedVersion // "none"))"' recon/trivy/trivy.json | head -n 40
```

### List IaC misconfigurations found
```bash
jq -r '.Results[]? | .Target as $t | .Misconfigurations[]? | "[\(.Severity)] \($t): \(.ID) — \(.Title)"' recon/trivy/trivy.json | head -n 40
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Local source repos, Dockerfiles, Kubernetes manifests, or built container images.
- **Downstream Handoff:** Cross-check SBOM CVEs with `grype` / `osv-scanner`.
- **ARTEX Graph Actions:**
  - `insert_assets`: N/A — software composition & IaC scanner.
  - `record_fact`: Log affected dependency versions, available fixed versions, and IaC findings.
  - `report_finding`: Group CVEs by package/component with exact upgrade versions.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| First run downloads Trivy DB (~40 MB) | Allow extra time on first execution; subsequent runs reuse local cache. |
