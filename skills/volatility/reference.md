# Volatility 3 (vol) — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`volatility`** (`vol`).

---

## 1. Helper Script (`scripts/run_volatility.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `100s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Path to authorized memory image (.raw/.vmem/.lime/.dmp) |
| `--outdir recon/volatility` | Destination directory for raw output (`vol_output.txt`) and `summary.json` |
| `--timeout 100` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 1` | Rate / thread / concurrency ceiling (where supported by `vol`) |
| `--dry-run` | Print the resolved command JSON without executing `vol` |
| `parse --input <FILE>` | Convert raw `vol_output.txt` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/volatility/scripts/run_volatility.py run --target "memory.raw" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/volatility/summary.json
python3 skills/volatility/scripts/run_volatility.py run --target "memory.raw" --outdir recon/volatility

# Parse an existing raw output file offline
python3 skills/volatility/scripts/run_volatility.py parse --input recon/volatility/vol_output.txt --output recon/volatility/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `-f <image> windows.info` | Identify Windows OS build, kernel base, and symbols |
| `-f <image> windows.pstree / windows.cmdline / windows.netscan` | Triage running processes, command lines, and network sockets |
| `-f <image> linux.pslist / linux.sockstat` | Linux memory triage plugins (pass via `--wordlist linux.pslist`) |
| `-r json` | Structured JSON output renderer when supported by plugin |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/volatility/vol_output.txt` (`parser: lines`)
- **Normalized Summary:** `recon/volatility/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Run Windows process and network triage sequentially
```bash
vol -f memory.raw windows.pstree > recon/volatility/pstree.txt && vol -f memory.raw windows.netscan > recon/volatility/netscan.txt
```

### Pass custom plugin via helper script
```bash
python3 skills/volatility/scripts/run_volatility.py run --target memory.raw --wordlist windows.netscan --outdir recon/volatility
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Authorized RAM dumps from incident response or forensic lab exercises.
- **Downstream Handoff:** Timeline correlation, `yara` rules, and incident reporting.
- **ARTEX Graph Actions:**
  - `insert_assets`: Document internal IPs/ports observed in `netscan`/`sockstat`.
  - `record_fact`: Log OS profile, suspicious parent-child process trees, cmdlines, and active sockets.
  - `report_finding`: Report confirmed anomalous processes, unauthorized persistence, or C2 connections with PID/timestamp proof.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Missing Linux/Windows symbol tables (ISF) | Verify symbol cache under `~/.cache/volatility3` or supply matching kernel symbols. |
