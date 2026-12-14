# YARA — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`yara`** (`yara`).

---

## 1. Helper Script (`scripts/run_yara.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `90s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Path to file or directory to scan (pass rule file via --wordlist) |
| `--outdir recon/yara` | Destination directory for raw output (`yara_matches.txt`) and `summary.json` |
| `--timeout 90` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 4` | Rate / thread / concurrency ceiling (where supported by `yara`) |
| `--dry-run` | Print the resolved command JSON without executing `yara` |
| `parse --input <FILE>` | Convert raw `yara_matches.txt` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/yara/scripts/run_yara.py run --target "./recon/extracted" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/yara/summary.json
python3 skills/yara/scripts/run_yara.py run --target "./recon/extracted" --outdir recon/yara

# Parse an existing raw output file offline
python3 skills/yara/scripts/run_yara.py parse --input recon/yara/yara_matches.txt --output recon/yara/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `-r` | Recursive directory scan |
| `-s` | Print matched string offsets alongside rule and file path |
| `-a <sec>` | Per-file scan timeout in seconds to prevent ReDoS/hangs |
| `-m` | Include rule metadata in output |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/yara/yara_matches.txt` (`parser: lines`)
- **Normalized Summary:** `recon/yara/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Recursive scan showing matched string offsets
```bash
yara -r -s -a 80 rules.yar ./recon/extracted/ | head -n 80
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Unpacked firmware (`binwalk`), incident-response artifacts, or downloaded packages.
- **Downstream Handoff:** Manual inspection or `radare2` / `reverse-engineer-anything` analysis of flagged files.
- **ARTEX Graph Actions:**
  - `insert_assets`: N/A — local signature scanner.
  - `record_fact`: Record matching YARA rule names, file paths, and string offsets.
  - `report_finding`: Verify matches manually against benign libraries before calling `report_finding`.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Rule compilation syntax error | Validate rule file syntax against a single small file before scanning whole directories. |
