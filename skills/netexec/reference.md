# NetExec (nxc) — Posture Audit — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`netexec`** (`nxc`).

---

## 1. Helper Script (`scripts/run_netexec.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `90s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Authorized internal IP or CIDR (e.g. 10.0.0.10 or 10.0.0.0/24) |
| `--outdir recon/netexec` | Destination directory for raw output (`nxc_smb.txt`) and `summary.json` |
| `--timeout 90` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 10` | Rate / thread / concurrency ceiling (where supported by `nxc`) |
| `--dry-run` | Print the resolved command JSON without executing `nxc` |
| `parse --input <FILE>` | Convert raw `nxc_smb.txt` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/netexec/scripts/run_netexec.py run --target "10.0.0.10" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/netexec/summary.json
python3 skills/netexec/scripts/run_netexec.py run --target "10.0.0.10" --outdir recon/netexec

# Parse an existing raw output file offline
python3 skills/netexec/scripts/run_netexec.py parse --input recon/netexec/nxc_smb.txt --output recon/netexec/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `smb <ip|cidr> --gen-relay-list <file>` | Read-only SMB version, OS banner, domain name, and SMB signing posture audit |
| `-t 10` | Keep thread concurrency modest on internal networks |
| `ssh <hosts> -t 10` | Read-only SSH banner inventory |
| `ldap <dc> -M ldap-checker` | Check LDAP signing and channel binding enforcement (authenticated read-only) |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/netexec/nxc_smb.txt` (`parser: lines`)
- **Normalized Summary:** `recon/netexec/summary.json` (`count`, `preview[0..39]`, `truncated`)

### List hosts where SMB signing is disabled
```bash
cat recon/netexec/smb_unsigned.txt 2>/dev/null | head -n 40
```

### Check anonymous/guest share visibility safely
```bash
nxc smb 10.0.0.10 -u '' -p '' --shares | head -n 40
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Authorized internal lab hosts from `nmap` (ports 445/389/22).
- **Downstream Handoff:** `enum4linux-ng` (detailed SMB/RPC config audit) and GPO hardening recommendations.
- **ARTEX Graph Actions:**
  - `insert_assets`: Register internal Windows/Samba hosts, OS builds, and domain names.
  - `record_fact`: Log SMBv1 status, SMB signing enforcement, domain names, and LDAP signing posture.
  - `report_finding`: Report disabled SMB signing, enabled SMBv1, or missing LDAP channel binding with GPO remediation.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Never run password spraying without explicit lockout-policy approval | Wrapper defaults strictly to read-only unauthenticated posture checks. |
