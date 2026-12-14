# AWS Audit — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`aws-audit`** (`aws`).

---

## 1. Helper Script (`scripts/run_aws_audit.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `60s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Read-only audit check: identity | sg | s3 | cloudtrail |
| `--outdir recon/aws-audit` | Destination directory for raw output (`aws_audit.json`) and `summary.json` |
| `--timeout 60` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 5` | Rate / thread / concurrency ceiling (where supported by `aws`) |
| `--dry-run` | Print the resolved command JSON without executing `aws` |
| `parse --input <FILE>` | Convert raw `aws_audit.json` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/aws-audit/scripts/run_aws_audit.py run --target "identity" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/aws-audit/summary.json
python3 skills/aws-audit/scripts/run_aws_audit.py run --target "identity" --outdir recon/aws-audit

# Parse an existing raw output file offline
python3 skills/aws-audit/scripts/run_aws_audit.py parse --input recon/aws-audit/aws_audit.json --output recon/aws-audit/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `--target identity` | Verify active AWS account ID, ARN, and caller identity first |
| `--target sg` | Describe EC2 security groups (read-only) to flag `0.0.0.0/0` ingress rules |
| `--target s3` | List S3 buckets for Block Public Access verification |
| `--target cloudtrail` | Describe CloudTrail trails to verify multi-region audit logging |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/aws-audit/aws_audit.json` (`parser: json`)
- **Normalized Summary:** `recon/aws-audit/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Find EC2 security groups open to 0.0.0.0/0
```bash
jq -r '.SecurityGroups[] | .GroupId as $id | .GroupName as $n | .IpPermissions[]? | select(.IpRanges[]?.CidrIp=="0.0.0.0/0") | "\($id) (\($n)) port=\(.FromPort // "all")-\(.ToPort // "all") proto=\(.IpProtocol)"' recon/aws-audit/aws_audit.json
```

### Check CloudTrail multi-region status
```bash
jq -r '.trailList[] | "\(.Name) multi_region=\(.IsMultiRegionTrail) bucket=\(.S3BucketName)"' recon/aws-audit/aws_audit.json
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Authorized read-only AWS CLI profile/credentials.
- **Downstream Handoff:** Cross-check IaC templates with `checkov` / `trivy config`.
- **ARTEX Graph Actions:**
  - `insert_assets`: Register verified public cloud endpoints if authorized in scope.
  - `record_fact`: Log AWS account ID, region, open security groups, S3 public-access posture, and CloudTrail gaps.
  - `report_finding`: Report confirmed `0.0.0.0/0` administrative/DB ports, public S3 buckets, or disabled audit trails with exact ARNs.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| `Unable to locate credentials` | Verify `AWS_PROFILE` or `~/.aws/config` is configured for read-only audit access. |
| AccessDenied on specific service | Record least-privilege scope boundary and continue with permitted read-only checks. |
