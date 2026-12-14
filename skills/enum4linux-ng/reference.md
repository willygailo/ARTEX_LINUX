# enum4linux-ng — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`enum4linux-ng`** (`enum4linux-ng`).

---

## 1. Helper Script (`scripts/run_enum4linux_ng.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `90s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Authorized internal SMB/RPC host IP (e.g. 10.0.0.10) |
| `--outdir recon/enum4linux-ng` | Destination directory for raw output (`enum4linux.json`) and `summary.json` |
| `--timeout 90` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 1` | Rate / thread / concurrency ceiling (where supported by `enum4linux-ng`) |
| `--dry-run` | Print the resolved command JSON without executing `enum4linux-ng` |
| `parse --input <FILE>` | Convert raw `enum4linux.json` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/enum4linux-ng/scripts/run_enum4linux_ng.py run --target "10.0.0.10" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/enum4linux-ng/summary.json
python3 skills/enum4linux-ng/scripts/run_enum4linux_ng.py run --target "10.0.0.10" --outdir recon/enum4linux-ng

# Parse an existing raw output file offline
python3 skills/enum4linux-ng/scripts/run_enum4linux_ng.py parse --input recon/enum4linux-ng/enum4linux.json --output recon/enum4linux-ng/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `-O -S -P` | Read-only OS info, share inventory, and password policy audit |
| `-t 10` | Network timeout in seconds |
| `-oJ <prefix>` | Writes structured `<prefix>.json` report |
| `-u <user> -p <pass> -G` | Optional authenticated read-only group/policy enumeration |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/enum4linux-ng/enum4linux.json` (`parser: json`)
- **Normalized Summary:** `recon/enum4linux-ng/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Extract OS info, SMB dialects, and share names from JSON
```bash
jq '{os: .os_info, smb: .smb_dialects, shares: (.shares // {} | keys)}' recon/enum4linux-ng/enum4linux.json
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Authorized internal SMB hosts (port 445/139) from `nmap` / `netexec`.
- **Downstream Handoff:** SMB/AD hardening recommendations.
- **ARTEX Graph Actions:**
  - `insert_assets`: Register internal host OS, SMB dialects, and share names.
  - `record_fact`: Log anonymous/null session access, SMB signing/SMBv1 posture, and password policy parameters.
  - `report_finding`: Report exposed anonymous shares, SMBv1 enabled, or weak domain password length/lockout policies.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| All checks denied anonymously | Good security posture—record that null sessions are blocked (`record_fact`). |
