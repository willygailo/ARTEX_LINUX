# Lynis — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`lynis`** (`lynis`).

---

## 1. Helper Script (`scripts/run_lynis.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `100s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Audit scope: 'system' (full local audit) or test group (e.g. 'ssh,authentication') |
| `--outdir recon/lynis` | Destination directory for raw output (`lynis-report.dat`) and `summary.json` |
| `--timeout 100` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 1` | Rate / thread / concurrency ceiling (where supported by `lynis`) |
| `--dry-run` | Print the resolved command JSON without executing `lynis` |
| `parse --input <FILE>` | Convert raw `lynis-report.dat` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/lynis/scripts/run_lynis.py run --target "system" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/lynis/summary.json
python3 skills/lynis/scripts/run_lynis.py run --target "system" --outdir recon/lynis

# Parse an existing raw output file offline
python3 skills/lynis/scripts/run_lynis.py parse --input recon/lynis/lynis-report.dat --output recon/lynis/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `audit system --quick --no-colors --pentest` | Non-interactive unprivileged local Linux hardening audit |
| `--tests-from-group ssh,kernel,authentication` | Scope audit to specific hardening domains |
| `--report-file <file.dat>` | Key-value report file parsed directly by `run_lynis.py parse` |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/lynis/lynis-report.dat` (`parser: lynis_dat`)
- **Normalized Summary:** `recon/lynis/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Extract hardening_index, warnings, and suggestions
```bash
python3 skills/lynis/scripts/run_lynis.py parse --input recon/lynis/lynis-report.dat
```

### Quick grep of warnings only
```bash
grep '^warning\[\]=' recon/lynis/lynis-report.dat | head -n 30
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Authorized local Linux server or lab VM.
- **Downstream Handoff:** System hardening remediation plan and CIS baseline verification.
- **ARTEX Graph Actions:**
  - `insert_assets`: N/A — local host configuration auditor.
  - `record_fact`: Record `hardening_index`, OS/kernel details, SSH settings, and firewall posture.
  - `report_finding`: Prioritize `warning[]` items (weak SSH config, missing updates, insecure permissions, disabled kernel protections).

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Permission denied on root-only checks | Run with `--pentest` when unprivileged (default in helper), or run as root only when authorized for full local CIS audit. |
