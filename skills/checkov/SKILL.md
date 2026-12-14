---
name: checkov
description: Infrastructure-as-Code (IaC) security and compliance scanner for Terraform, Kubernetes, Dockerfiles, CloudFormation, Helm, and GitHub Actions.
when_to_use: Auditing authorized IaC repositories, Kubernetes manifests, CI/CD workflows, or Dockerfiles for cloud and container security misconfigurations.
compatibility: Linux/Kali
---

# Checkov — Infrastructure-as-Code (IaC) Security Auditing

**Binary:** `~/.local/bin/checkov`

## Scope & Guardrails
- Local static analysis on authorized IaC files—always pass `--quiet --compact --soft-fail` (or `|| true`) and `-o json` so large repos stay parseable inside ARTEX's output limits.
- Narrow to specific frameworks (`--framework terraform,kubernetes,dockerfile,github_actions`) to finish well under ARTEX's 120s command timeout.

## Core Commands

```bash
# Audit Terraform, Kubernetes, Dockerfile, and GitHub Actions configs in a repo
checkov -d ./target-repo \
  --framework terraform,kubernetes,dockerfile,github_actions \
  --quiet --compact --soft-fail -o json > recon/checkov.json

# Audit a single Kubernetes manifest or Terraform directory
checkov -f ./k8s/deployment.yaml --quiet --compact --soft-fail -o json > recon/checkov_k8s.json

# Summarize failed IaC checks concisely
jq -r '[if type=="array" then .[] else . end] | .[].results.failed_checks[]? | "[\(.check_id)] \(.file_path):\(.file_line_range[0]) (\(.resource)) — \(.check_name)"' recon/checkov.json | head -n 50
```

## ARTEX Reporting
- Prioritize exposed public storage/network rules, privileged containers (`privileged: true`, root UID, `hostNetwork`), and unpinned/over-privileged GitHub Actions workflows via `record_fact` / `report_finding`.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_checkov.py`
  ```bash
  python3 skills/checkov/scripts/run_checkov.py run --target "./infra" --dry-run
  python3 skills/checkov/scripts/run_checkov.py run --target "./infra" --outdir recon/checkov
  ```
