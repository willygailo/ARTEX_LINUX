---
name: gcloud-audit
description: Read-only Google Cloud (gcloud) security posture auditing for IAM bindings, VPC firewalls, GCS bucket access, and audit logging.
when_to_use: Auditing an authorized GCP project with read-only gcloud credentials to check overly broad IAM roles, open firewall rules, or public storage buckets.
compatibility: Linux/Kali
---

# GCloud Audit — Read-Only GCP Security Posture Checks

**Binary:** `~/google-cloud-sdk/bin/gcloud`

## Scope & Guardrails
- **Strictly read-only (`list`, `describe`, `get-iam-policy`)** — never modify IAM policies, firewall rules, or buckets.
- Verify the active authenticated account and project ID (`gcloud config list`) before running any audit commands.
- Always pass `--format=json` and filter with `jq` to keep output compact.

## Core Commands

```bash
# Confirm active account and authorized GCP project
gcloud config list --format=json

# Audit VPC firewall rules allowing 0.0.0.0/0 ingress
gcloud compute firewall-rules list --format=json \
  | jq -r '.[] | select(.direction=="INGRESS" and (.disabled | not) and ((.sourceRanges // []) | index("0.0.0.0/0"))) | "\(.name) network=\(.network | split("/")[-1]) allowed=\(.allowed | tostring)"'

# Audit project IAM bindings for public members (allUsers / allAuthenticatedUsers) or primitive roles (owner/editor)
gcloud projects get-iam-policy "$(gcloud config get-value project)" --format=json \
  | jq -r '.bindings[] | select(.role=="roles/owner" or .role=="roles/editor" or (.members[]? | test("allUsers|allAuthenticatedUsers"))) | "\(.role) -> \(.members | join(", "))"'

# Audit Cloud Storage buckets for uniform bucket-level access and public access prevention
gcloud storage buckets list --format=json \
  | jq -r '.[] | "\(.name) | uniform_access=\(.iamConfiguration.uniformBucketLevelAccess.enabled // false) | pap=\(.iamConfiguration.publicAccessPrevention // "inherited")"'
```

## ARTEX Reporting
- Document public IAM bindings, overly permissive ingress firewall rules, and buckets lacking Uniform Bucket-Level Access or Public Access Prevention via `record_fact` / `report_finding`.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_gcloud_audit.py`
  ```bash
  python3 skills/gcloud-audit/scripts/run_gcloud_audit.py run --target "config" --dry-run
  python3 skills/gcloud-audit/scripts/run_gcloud_audit.py run --target "config" --outdir recon/gcloud-audit
  ```
