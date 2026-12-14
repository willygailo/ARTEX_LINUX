---
name: trivy
description: All-in-one vulnerability, misconfiguration, secret, and SBOM scanner for filesystems, container images, and IaC manifests.
when_to_use: Auditing local repositories, Dockerfiles, Kubernetes/Terraform manifests, lockfiles, or container images for CVEs and misconfigurations.
compatibility: Linux/Kali
mcps: browser
---

# Trivy — Container, Dependency & IaC Security Scanner

**Binary:** `/usr/bin/trivy`

## Scope & Guardrails
- Runs locally against authorized repositories, IaC configs, or container images.
- Filter by `--severity HIGH,CRITICAL` on initial runs and write JSON (`-f json -o recon/trivy.json`) to avoid huge terminal tables.

## Core Commands

```bash
# Scan a local project filesystem for dependency CVEs, IaC misconfigs, and secrets
trivy fs --scanners vuln,misconfig,secret --severity HIGH,CRITICAL \
  --format json --output recon/trivy_fs.json ./target-repo

# Scan a Docker image for OS and library CVEs
trivy image --severity HIGH,CRITICAL --format json --output recon/trivy_img.json myapp:latest

# Audit Terraform / Dockerfile / Kubernetes manifests only
trivy config --severity MEDIUM,HIGH,CRITICAL --format json --output recon/trivy_iac.json ./infra

# Compact vulnerability summary
jq -r '.Results[]? | .Target as $t | .Vulnerabilities[]? | "[\(.Severity)] \($t): \(.PkgName)@\(.InstalledVersion) -> \(.VulnerabilityID) (fix: \(.FixedVersion // "none"))"' recon/trivy_fs.json | head -n 40
```

## ARTEX Reporting
- Group duplicate CVEs by package/component and include `InstalledVersion` + `FixedVersion` in `record_fact` / `report_finding`.
- Pair with `syft` + `grype` when cross-checking SBOM coverage.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_trivy.py`
  ```bash
  python3 skills/trivy/scripts/run_trivy.py run --target "./target-repo" --dry-run
  python3 skills/trivy/scripts/run_trivy.py run --target "./target-repo" --outdir recon/trivy
  ```
