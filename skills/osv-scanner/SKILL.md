---
name: osv-scanner
description: Google Open Source Vulnerabilities (OSV) scanner for auditing project lockfiles, dependencies, container archives, and SBOMs for known CVEs.
when_to_use: Auditing authorized source repositories or lockfiles (package-lock.json, go.mod, requirements.txt, Cargo.lock, pom.xml, SBOMs) for vulnerable dependencies.
compatibility: Linux/Kali
---

# OSV-Scanner — Dependency & Lockfile CVE Auditing

**Binary:** `~/.local/bin/osv-scanner`

## Scope & Guardrails
- Local static dependency inspection querying the public OSV.dev advisory API (sends only package names/versions, never source code or secrets).
- Always write structured JSON (`--format json --output recon/osv.json`) and summarize high-severity / actionable findings cleanly with `jq`.

## Core Commands

```bash
# Recursively scan all supported lockfiles in a repository
osv-scanner scan source -r --format json --output recon/osv.json ./target-repo || true

# Scan a specific lockfile or CycloneDX/SPDX SBOM
osv-scanner scan source --lockfile ./package-lock.json --format json --output recon/osv_npm.json || true
osv-scanner scan source --sbom ./recon/sbom.json --format json --output recon/osv_sbom.json || true

# Summarize affected packages and advisory IDs cleanly
jq -r '.results[]? | .source.path as $src | .packages[]? | .package as $pkg | .vulnerabilities[]? | "\($src) | \($pkg.name)@\($pkg.version) -> \(.id): \(.summary // "")"' recon/osv.json | sort -u | head -n 50
```

## ARTEX Reporting
- Note that `osv-scanner` returns exit code `1` when vulnerabilities are found (`|| true` prevents false shell failure).
- Group CVEs by package and include lockfile path, installed version, and advisory ID in `record_fact` / `report_finding`.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_osv_scanner.py`
  ```bash
  python3 skills/osv-scanner/scripts/run_osv_scanner.py run --target "./target-repo" --dry-run
  python3 skills/osv-scanner/scripts/run_osv_scanner.py run --target "./target-repo" --outdir recon/osv-scanner
  ```
