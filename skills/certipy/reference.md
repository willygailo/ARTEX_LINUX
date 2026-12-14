# Certipy (ADCS Read-Only Audit) — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`certipy`** (`certipy-ad`).

---

## 1. Helper Script (`scripts/run_certipy.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `90s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Authorized Domain Controller IP (pass -u and -p via '--') |
| `--outdir recon/certipy` | Destination directory for raw output (`certipy_audit.json`) and `summary.json` |
| `--timeout 90` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 1` | Rate / thread / concurrency ceiling (where supported by `certipy-ad`) |
| `--dry-run` | Print the resolved command JSON without executing `certipy-ad` |
| `parse --input <FILE>` | Convert raw `certipy_audit.json` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/certipy/scripts/run_certipy.py run --target "10.0.0.10" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/certipy/summary.json
python3 skills/certipy/scripts/run_certipy.py run --target "10.0.0.10" --outdir recon/certipy

# Parse an existing raw output file offline
python3 skills/certipy/scripts/run_certipy.py parse --input recon/certipy/certipy_audit.json --output recon/certipy/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `find -vulnerable -json` | Strictly read-only ADCS Enterprise CA and template misconfiguration audit |
| `-enabled` | Inventory all enabled certificate templates |
| `-dc-ip <ip>` | Target authorized Domain Controller IP |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/certipy/certipy_audit.json` (`parser: json`)
- **Normalized Summary:** `recon/certipy/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Summarize flagged CA and template vulnerabilities from JSON
```bash
jq '{cas: (."Certificate Authorities" // {} | to_entries | map({name: .key, vulns: .value."[!] Vulnerabilities"})), templates: (."Certificate Templates" // {} | to_entries | map(select(.value."[!] Vulnerabilities") | {name: .key, vulns: .value."[!] Vulnerabilities"}))}' recon/certipy/certipy_audit.json
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Authorized Active Directory lab with read-only assessment credentials.
- **Downstream Handoff:** ADCS hardening plan (disable enrollee-supplied SAN, tighten template ACLs, enforce EPA/HTTPS).
- **ARTEX Graph Actions:**
  - `insert_assets`: Register discovered Enterprise Certificate Authorities.
  - `record_fact`: Log CA names, web enrollment URLs, and enabled certificate templates.
  - `report_finding`: Report confirmed ESC1-ESC8 template/CA misconfigurations from read-only `find` output with remediation steps.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Wrapper requires `-u user@domain -p pass` after `--` | Pass authorized audit credentials via `-- -u 'audit@corp.local' -p "$AUDIT_PASS"` (never hardcode passwords). |
