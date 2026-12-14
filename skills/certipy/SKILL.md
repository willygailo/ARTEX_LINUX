---
name: certipy
description: Active Directory Certificate Services (ADCS) configuration auditor for identifying misconfigured certificate templates and CA settings.
when_to_use: Auditing Enterprise CA configurations and certificate template permissions (ESC1-ESC8 hygiene) in an authorized Active Directory environment.
compatibility: Linux/Kali
---

# Certipy — ADCS Configuration Auditing

**Binary:** `/usr/bin/certipy-ad`

## Scope & Guardrails
- Use strictly in **read-only audit mode (`find`)** within authorized Active Directory labs/assessments.
- Do not request, forge, or issue certificates or modify AD objects—limit usage to identifying misconfigured CA settings and templates for remediation.
- Always store JSON output in `recon/` for structured reporting.

## Core Commands

```bash
# Read-only ADCS discovery and misconfiguration audit (JSON + text report)
certipy-ad find -u "audit_user@corp.local" -p "$AUDIT_PASS" -dc-ip 10.0.0.10 \
  -vulnerable -json -output recon/certipy_audit

# Full CA and template inventory (including enabled/disabled templates)
certipy-ad find -u "audit_user@corp.local" -p "$AUDIT_PASS" -dc-ip 10.0.0.10 \
  -enabled -json -output recon/certipy_all

# Summarize flagged templates and CA misconfigurations
jq '{
  cas: (."Certificate Authorities" // {} | to_entries | map({name: .key, vulns: .value."[!] Vulnerabilities"})),
  templates: (."Certificate Templates" // {} | to_entries | map(select(.value."[!] Vulnerabilities") | {name: .key, vulns: .value."[!] Vulnerabilities"}))
}' recon/certipy_audit.json
```

## Remediation Guidance to Include
- Disable `CT_FLAG_ENROLLEE_SUPPLIES_SUBJECT` unless Manager Approval is strictly enforced.
- Restrict overly broad enrollment rights (`Domain Users` / `Authenticated Users`) and enforce HTTPS + EPA on ADCS web enrollment endpoints.

## ARTEX Reporting
- Register discovered Enterprise CAs via `insert_assets` and document flagged template/CA misconfigurations via `record_fact` / `report_finding`.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_certipy.py`
  ```bash
  python3 skills/certipy/scripts/run_certipy.py run --target "10.0.0.10" --dry-run
  python3 skills/certipy/scripts/run_certipy.py run --target "10.0.0.10" --outdir recon/certipy
  ```
