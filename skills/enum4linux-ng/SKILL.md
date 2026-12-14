---
name: enum4linux-ng
description: Structured SMB, RPC, and LDAP host configuration auditor for authorized internal networks with YAML and JSON output.
when_to_use: Inventorying SMB signing posture, OS version, shares, and anonymous access configuration on authorized internal Windows or Samba hosts.
compatibility: Linux/Kali
mcps: browser
---

# enum4linux-ng — SMB & Host Configuration Audit

**Binary:** `/usr/bin/enum4linux-ng`

## Scope & Guardrails
- Authorized internal/lab network scopes only—never run against external public hosts.
- Focus on read-only configuration and exposure checks (`-S` shares, `-O` OS info, `-P` password policy, `-As` standard non-intrusive checks).
- Always pass `-t 10` (timeout) and save structured output (`-oJ recon/enum4linux`) so findings are clean and parseable.

## Core Commands

```bash
# Non-intrusive host, OS, SMB signing, and share inventory (unauthenticated posture check)
enum4linux-ng -O -S -P -t 10 -oJ recon/enum4linux_host 10.0.0.10

# Authenticated configuration audit using an authorized assessment account
enum4linux-ng -u "audit_user" -p "$AUDIT_PASS" -O -S -P -G -t 10 \
  -oJ recon/enum4linux_auth 10.0.0.10

# Inspect SMB dialect, signing status, and discovered shares
jq '{os: .os_info, smb: .smb_dialects, shares: (.shares // {} | keys)}' recon/enum4linux_host.json
```

## ARTEX Reporting
- Register host OS, SMB dialect, and share inventory via `insert_assets`.
- Document misconfigurations such as anonymous/null session access, SMBv1 enabled, unsigned SMB, or weak domain password policies via `record_fact` / `report_finding` with remediation recommendations.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_enum4linux_ng.py`
  ```bash
  python3 skills/enum4linux-ng/scripts/run_enum4linux_ng.py run --target "10.0.0.10" --dry-run
  python3 skills/enum4linux-ng/scripts/run_enum4linux_ng.py run --target "10.0.0.10" --outdir recon/enum4linux-ng
  ```
