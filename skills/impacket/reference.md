# Impacket (Read-Only RPC Inventory) — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`impacket`** (`impacket-rpcdump`).

---

## 1. Helper Script (`scripts/run_impacket.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `60s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Authorized internal host IP (e.g. 10.0.0.10) |
| `--outdir recon/impacket` | Destination directory for raw output (`rpcdump.txt`) and `summary.json` |
| `--timeout 60` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 1` | Rate / thread / concurrency ceiling (where supported by `impacket-rpcdump`) |
| `--dry-run` | Print the resolved command JSON without executing `impacket-rpcdump` |
| `parse --input <FILE>` | Convert raw `rpcdump.txt` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/impacket/scripts/run_impacket.py run --target "10.0.0.10" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/impacket/summary.json
python3 skills/impacket/scripts/run_impacket.py run --target "10.0.0.10" --outdir recon/impacket

# Parse an existing raw output file offline
python3 skills/impacket/scripts/run_impacket.py parse --input recon/impacket/rpcdump.txt --output recon/impacket/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `impacket-rpcdump <ip>` | Read-only MSRPC endpoint mapper inventory (spot exposed legacy interfaces like Spooler) |
| `impacket-findDelegation <domain/user:pass> -dc-ip <ip>` | Read-only AD delegation hygiene audit (Unconstrained/Constrained/RBCD) |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/impacket/rpcdump.txt` (`parser: lines`)
- **Normalized Summary:** `recon/impacket/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Check for exposed legacy Print Spooler or EFS RPC interfaces
```bash
grep -iE 'MS-RPRN|MS-EFSR|spoolss|efsrpc|Protocol:' recon/impacket/rpcdump.txt | head -n 40
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Authorized internal lab hosts exposing TCP 135/445 from `nmap`.
- **Downstream Handoff:** Service-hardening checklist (disable unused RPC services, remove Unconstrained Delegation).
- **ARTEX Graph Actions:**
  - `insert_assets`: Register discovered MSRPC services on internal hosts.
  - `record_fact`: Document exposed RPC UUIDs, named pipes, and Active Directory delegation hygiene.
  - `report_finding`: Report confirmed Unconstrained Delegation on non-DC hosts or unnecessary exposed DC RPC interfaces with remediation.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| RPC endpoint mapper closed/filtered | Good network segmentation—record via `record_fact` and move on. |
