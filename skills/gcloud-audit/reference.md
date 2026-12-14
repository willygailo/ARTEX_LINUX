# GCloud Audit — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`gcloud-audit`** (`gcloud`).

---

## 1. Helper Script (`scripts/run_gcloud_audit.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `60s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Read-only audit check: config | firewall | buckets | iam |
| `--outdir recon/gcloud-audit` | Destination directory for raw output (`gcloud_audit.json`) and `summary.json` |
| `--timeout 60` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 5` | Rate / thread / concurrency ceiling (where supported by `gcloud`) |
| `--dry-run` | Print the resolved command JSON without executing `gcloud` |
| `parse --input <FILE>` | Convert raw `gcloud_audit.json` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/gcloud-audit/scripts/run_gcloud_audit.py run --target "config" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/gcloud-audit/summary.json
python3 skills/gcloud-audit/scripts/run_gcloud_audit.py run --target "config" --outdir recon/gcloud-audit

# Parse an existing raw output file offline
python3 skills/gcloud-audit/scripts/run_gcloud_audit.py parse --input recon/gcloud-audit/gcloud_audit.json --output recon/gcloud-audit/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `--target config` | Confirm active authenticated account and GCP project ID |
| `--target firewall` | List VPC firewall rules (read-only) to audit `0.0.0.0/0` ingress |
| `--target buckets` | List GCS buckets with Uniform Bucket-Level Access & Public Access Prevention |
| `--target iam` | List accessible GCP projects before inspecting project IAM policies |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/gcloud-audit/gcloud_audit.json` (`parser: json`)
- **Normalized Summary:** `recon/gcloud-audit/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Filter enabled 0.0.0.0/0 ingress VPC firewall rules
```bash
jq -r '.[] | select(.direction=="INGRESS" and (.disabled | not) and ((.sourceRanges // []) | index("0.0.0.0/0"))) | "\(.name) net=\(.network | split("/")[-1]) allowed=\(.allowed | tostring)"' recon/gcloud-audit/gcloud_audit.json
```

### Audit GCS bucket uniform access and public-access prevention
```bash
jq -r '.[] | "\(.name) | uniform=\(.iamConfiguration.uniformBucketLevelAccess.enabled // false) | pap=\(.iamConfiguration.publicAccessPrevention // "inherited")"' recon/gcloud-audit/gcloud_audit.json
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Authorized read-only `gcloud` configuration.
- **Downstream Handoff:** Cross-check Terraform/GCP manifests with `checkov`.
- **ARTEX Graph Actions:**
  - `insert_assets`: Register verified public cloud hosts if authorized in scope.
  - `record_fact`: Record project ID, open ingress firewalls, GCS bucket settings, and primitive IAM bindings.
  - `report_finding`: Report confirmed `allUsers`/`allAuthenticatedUsers` exposures or overly broad ingress firewall rules.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| No active gcloud project | Verify `gcloud config get-value project` before running resource listings. |
