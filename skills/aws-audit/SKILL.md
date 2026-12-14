---
name: aws-audit
description: Read-only AWS CLI security posture auditing for IAM, S3 public-access controls, EC2 security groups, and CloudTrail logging.
when_to_use: Auditing an authorized AWS account with read-only credentials to inspect IAM permissions, public S3 buckets, open security groups, or logging gaps.
compatibility: Linux/Kali
---

# AWS Audit — Read-Only AWS Security Posture Checks

**Binary:** `/usr/bin/aws`

## Scope & Guardrails
- **Strictly read-only (`describe-*`, `list-*`, `get-*`)** — never run mutating (`create-*`, `put-*`, `delete-*`, `attach-*`) commands.
- Always confirm caller identity (`aws sts get-caller-identity`) first so you verify the exact authorized account and role before auditing.
- Never print `~/.aws/credentials`, access keys, or session tokens. Always pass `--no-cli-pager` and `--output json`.

## Core Commands

```bash
# Verify active AWS account, ARN, and region
aws sts get-caller-identity --no-cli-pager --output json

# Audit EC2 Security Groups allowing 0.0.0.0/0 inbound access
aws ec2 describe-security-groups --no-cli-pager --output json \
  | jq -r '.SecurityGroups[] | .GroupId as $id | .GroupName as $name | .IpPermissions[]? | select(.IpRanges[]?.CidrIp=="0.0.0.0/0") | "\($id) (\($name)) port=\(.FromPort // "all")-\(.ToPort // "all") proto=\(.IpProtocol)"'

# Audit S3 buckets and check Block Public Access configuration
aws s3api list-buckets --no-cli-pager --query 'Buckets[].Name' --output text | tr '\t' '\n' > recon/s3_buckets.txt
while read -r b; do
  [ -z "$b" ] && continue
  status=$(aws s3api get-public-access-block --bucket "$b" --no-cli-pager --output json 2>&1 || echo "NO_PUBLIC_ACCESS_BLOCK")
  printf "%s -> %s\n" "$b" "$(printf '%s' "$status" | tr '\n' ' ')"
done < recon/s3_buckets.txt | head -n 40

# Check CloudTrail multi-region logging status
aws cloudtrail describe-trails --no-cli-pager --output json \
  | jq -r '.trailList[] | "\(.Name) multi_region=\(.IsMultiRegionTrail) bucket=\(.S3BucketName)"'
```

## ARTEX Reporting
- Record exposed security groups (e.g., `0.0.0.0/0` on SSH/RDP/DB ports), buckets missing Block Public Access, and disabled CloudTrail logging via `record_fact` / `report_finding` with exact resource ARNs/IDs.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_aws_audit.py`
  ```bash
  python3 skills/aws-audit/scripts/run_aws_audit.py run --target "identity" --dry-run
  python3 skills/aws-audit/scripts/run_aws_audit.py run --target "identity" --outdir recon/aws-audit
  ```
