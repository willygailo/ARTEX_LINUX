---
name: grype
description: Fast SBOM, filesystem, and container image vulnerability scanner that pairs directly with Syft.
when_to_use: Generating an SBOM with syft and auditing third-party packages or container images for known CVEs and available patches.
compatibility: Linux/Kali
mcps: browser
---

# Grype — SBOM & Artifact Vulnerability Scanner

**Binaries:** `~/.local/bin/grype`, `/usr/bin/syft`

## Scope & Guardrails
- Local offline-capable vulnerability matching (downloads Anchore vuln DB on first run).
- Prefer `--only-fixed` or `jq` filtering for `High`/`Critical` severities to focus on actionable dependency upgrades.

## Core Commands

```bash
# Generate CycloneDX/Syft SBOM first, then scan it with Grype
syft dir:./target-repo -o syft-json=recon/sbom.json
grype sbom:recon/sbom.json -o json --file recon/grype.json

# Direct directory or container image scan (only actionable fixed CVEs)
grype dir:./target-repo --only-fixed -o json --file recon/grype_dir.json
grype myapp:latest --only-fixed -o json --file recon/grype_img.json

# Compact high/critical CVE table
jq -r '.matches[] | select(.vulnerability.severity=="Critical" or .vulnerability.severity=="High") | "[\(.vulnerability.severity)] \(.artifact.name)@\(.artifact.version) -> \(.vulnerability.id) (fix: \(.vulnerability.fix.versions[0] // "n/a"))"' recon/grype.json | sort -u | head -n 40
```

## ARTEX Reporting
- Include exact package name, installed version, CVE ID, and fixed version in `record_fact` / `report_finding` so engineering teams can patch cleanly.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_grype.py`
  ```bash
  python3 skills/grype/scripts/run_grype.py run --target "dir:./target-repo" --dry-run
  python3 skills/grype/scripts/run_grype.py run --target "dir:./target-repo" --outdir recon/grype
  ```
