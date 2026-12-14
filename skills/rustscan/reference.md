# RustScan — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`rustscan`** (`rustscan`).

---

## 1. Helper Script (`scripts/run_rustscan.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `90s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Single authorized IP or hostname (1-5 hosts max) |
| `--outdir recon/rustscan` | Destination directory for raw output (`rustscan.txt`) and `summary.json` |
| `--timeout 90` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 1000` | Rate / thread / concurrency ceiling (where supported by `rustscan`) |
| `--dry-run` | Print the resolved command JSON without executing `rustscan` |
| `parse --input <FILE>` | Convert raw `rustscan.txt` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/rustscan/scripts/run_rustscan.py run --target "203.0.113.10" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/rustscan/summary.json
python3 skills/rustscan/scripts/run_rustscan.py run --target "203.0.113.10" --outdir recon/rustscan

# Parse an existing raw output file offline
python3 skills/rustscan/scripts/run_rustscan.py parse --input recon/rustscan/rustscan.txt --output recon/rustscan/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `-a <ip|host>` | Single target IP or small comma-separated list |
| `-b <batch>` | Batch size (`500`–`1500` recommended for accuracy and ulimit safety) |
| `-t <ms>` | Connection timeout in milliseconds (`1500`–`3000`) |
| `--greppable` | Output clean port lines without invoking Nmap automatically |
| `-- -sT -sV -sC` | Forward discovered ports directly to Nmap |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/rustscan/rustscan.txt` (`parser: lines`)
- **Normalized Summary:** `recon/rustscan/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Extract open port CSV from greppable output
```bash
grep -oE '\[[0-9,]+\]' recon/rustscan/rustscan.txt | tr -d '[]'
```

### Follow up immediately with targeted Nmap
```bash
nmap -sT -sV -sC -p "$(grep -oE '\[[0-9,]+\]' recon/rustscan/rustscan.txt | tr -d '[]')" 203.0.113.10
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Single authorized origin IP or lab VM.
- **Downstream Handoff:** `nmap` (service fingerprinting) and `httpx` (high-numbered HTTP ports).
- **ARTEX Graph Actions:**
  - `insert_assets`: Register confirmed ports after Nmap verification.
  - `record_fact`: Record unexpected high-numbered ephemeral/management ports (e.g., 10000+).
  - `report_finding`: Confirm service behavior before escalating any high-port exposure.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Too many open files (`ulimit`) | Lower `-b 300` or increase soft `ulimit -n`. |
| Port tarpit returns thousands of ports | Switch to `naabu -top-ports 1000` or targeted `nmap`. |
