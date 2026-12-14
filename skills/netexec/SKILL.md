---
name: netexec
description: Multi-protocol network configuration and security posture auditor (nxc) for SMB, LDAP, SSH, WinRM, and MSSQL in authorized internal labs.
when_to_use: Checking SMB signing enforcement, SMBv1 exposure, LDAP signing/channel binding, or service banners across an authorized internal subnet.
compatibility: Linux/Kali
mcps: browser
---

# NetExec (nxc) — Internal Protocol Posture Auditing

**Binary:** `/usr/bin/nxc` (alias `/usr/bin/netexec`)

## Scope & Guardrails
- Use strictly within authorized internal/lab CIDR ranges.
- Prioritize **read-only posture checks** (SMB signing, OS version, dialect, LDAP signing, anonymous share visibility).
- Never perform password spraying or account-lockout-inducing authentication tests without explicit written authorization and verified lockout-policy awareness.
- Keep thread count modest (`-t 10`) and save logs to `recon/`.

## Core Commands

```bash
# Audit SMB host versions, domain names, and SMB signing enforcement across a subnet
nxc smb 10.0.0.0/24 -t 10 --gen-relay-list recon/smb_unsigned.txt | tee recon/nxc_smb.txt

# Check guest/anonymous share exposure posture (read-only listing)
nxc smb 10.0.0.10 -u '' -p '' --shares | tee recon/nxc_anon_shares.txt

# Check LDAP signing & channel binding posture on a Domain Controller
nxc ldap 10.0.0.10 -u "audit_user" -p "$AUDIT_PASS" -M ldap-checker | tee recon/nxc_ldap.txt

# Fingerprint SSH banners across an authorized internal host list
nxc ssh recon/internal_hosts.txt -t 10 | tee recon/nxc_ssh.txt
```

## ARTEX Reporting
- Register discovered internal hosts, OS versions, and services via `insert_assets`.
- Report hosts with SMB signing disabled, SMBv1 enabled, or missing LDAP signing/channel binding via `record_fact` / `report_finding` alongside GPO remediation steps.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_netexec.py`
  ```bash
  python3 skills/netexec/scripts/run_netexec.py run --target "10.0.0.10" --dry-run
  python3 skills/netexec/scripts/run_netexec.py run --target "10.0.0.10" --outdir recon/netexec
  ```
