# Radare2 (rabin2 / r2) — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`radare2`** (`rabin2`).

---

## 1. Helper Script (`scripts/run_radare2.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `60s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Path to authorized ELF/PE/Mach-O binary (e.g. ./target_bin) |
| `--outdir recon/radare2` | Destination directory for raw output (`rabin2_info.json`) and `summary.json` |
| `--timeout 60` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 1` | Rate / thread / concurrency ceiling (where supported by `rabin2`) |
| `--dry-run` | Print the resolved command JSON without executing `rabin2` |
| `parse --input <FILE>` | Convert raw `rabin2_info.json` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/radare2/scripts/run_radare2.py run --target "./target_bin" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/radare2/summary.json
python3 skills/radare2/scripts/run_radare2.py run --target "./target_bin" --outdir recon/radare2

# Parse an existing raw output file offline
python3 skills/radare2/scripts/run_radare2.py parse --input recon/radare2/rabin2_info.json --output recon/radare2/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `rabin2 -Ij <bin>` | JSON binary header & compiler mitigations (`arch`, `bits`, `pic`, `nx`, `canary`, `relro`, `stripped`) |
| `rabin2 -ij <bin>` | JSON list of imported functions (`strcpy`, `gets`, `system`, `sprintf`) |
| `rabin2 -z <bin>` | Strings extracted from data sections with virtual addresses |
| `r2 -q -c 'aa; afl~main' <bin>` | Non-interactive function discovery and disassembly |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/radare2/rabin2_info.json` (`parser: json`)
- **Normalized Summary:** `recon/radare2/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Check binary hardening mitigations cleanly
```bash
jq '{arch: .info.arch, bits: .info.bits, os: .info.os, pic: .info.pic, nx: .info.nx, canary: .info.canary, relro: .info.relro, stripped: .info.stripped}' recon/radare2/rabin2_info.json
```

### Inspect imported functions for unsafe C APIs
```bash
rabin2 -ij ./target_bin | jq -r '.imports[].name' | grep -E '^(strcpy|strcat|sprintf|gets|system|popen|mktemp)$' | sort -u
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Authorized local binaries or extracted firmware executables (`binwalk`).
- **Downstream Handoff:** `reverse-engineer-anything` (`rea`) for deep multi-file decompilation and reconstruction.
- **ARTEX Graph Actions:**
  - `insert_assets`: N/A — local binary inspector.
  - `record_fact`: Record target ISA, hardening posture (PIE/NX/Canary/RELRO), imported libraries, and key strings.
  - `report_finding`: Report confirmed missing binary hardening mitigations or verified unsafe native code paths.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Interactive `r2` hangs waiting for stdin | Always pass `-q -c "..."` or use `rabin2` inside ARTEX. |
