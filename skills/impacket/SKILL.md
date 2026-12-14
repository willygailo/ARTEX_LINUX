---
name: impacket
description: Python network protocol library utilities for read-only RPC endpoint inventory and Active Directory service configuration auditing.
when_to_use: Inspecting exposed MSRPC interfaces, SMB server info, or Active Directory delegation/SPN hygiene in an authorized internal lab environment.
compatibility: Linux/Kali
mcps: browser
---

# Impacket — Read-Only Network Protocol Auditing

**Binaries:** `/usr/bin/impacket-*` (e.g., `impacket-rpcdump`, `impacket-findDelegation`, `impacket-lookupsid`)

## Scope & Guardrails
- Authorized internal/lab environments only.
- Restrict usage to **read-only inventory and configuration auditing** (RPC interface listing, delegation configuration review, SPN hygiene checks).
- Do not perform credential extraction, remote command execution, or account modification.
- Always redirect verbose output to `recon/` and summarize key findings cleanly.

## Read-Only Audit Utilities

```bash
# List exposed MSRPC endpoints on an authorized internal host
impacket-rpcdump 10.0.0.10 > recon/rpcdump.txt
head -n 40 recon/rpcdump.txt

# Audit Active Directory delegation configurations (Unconstrained / Constrained / RBCD hygiene)
impacket-findDelegation -dc-ip 10.0.0.10 "corp.local/audit_user:$AUDIT_PASS" \
  | tee recon/ad_delegation.txt
```

## Remediation Checklist
- Flag any non-Domain-Controller host configured with Unconstrained Delegation for hardening.
- Review exposed legacy MSRPC interfaces (such as Print Spooler on Domain Controllers) and recommend disabling unused services.

## ARTEX Reporting
- Register discovered internal services via `insert_assets`.
- Log exposed RPC services and unsafe delegation configurations via `record_fact` or `report_finding` with concrete hardening guidance.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_impacket.py`
  ```bash
  python3 skills/impacket/scripts/run_impacket.py run --target "10.0.0.10" --dry-run
  python3 skills/impacket/scripts/run_impacket.py run --target "10.0.0.10" --outdir recon/impacket
  ```
