# Binwalk — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`binwalk`** (`binwalk`).

---

## 1. Helper Script (`scripts/run_binwalk.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `90s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Path to authorized firmware image (e.g. firmware.bin) |
| `--outdir recon/binwalk` | Destination directory for raw output (`binwalk_sigs.txt`) and `summary.json` |
| `--timeout 90` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 1` | Rate / thread / concurrency ceiling (where supported by `binwalk`) |
| `--dry-run` | Print the resolved command JSON without executing `binwalk` |
| `parse --input <FILE>` | Convert raw `binwalk_sigs.txt` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/binwalk/scripts/run_binwalk.py run --target "firmware.bin" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/binwalk/summary.json
python3 skills/binwalk/scripts/run_binwalk.py run --target "firmware.bin" --outdir recon/binwalk

# Parse an existing raw output file offline
python3 skills/binwalk/scripts/run_binwalk.py parse --input recon/binwalk/binwalk_sigs.txt --output recon/binwalk/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `binwalk <fw.bin>` | Read-only signature scan (always run first before extraction) |
| `-E -N <fw.bin>` | Entropy analysis without GUI plot (detect encrypted/compressed sections) |
| `-e -M -d 2 -C <dir> <fw.bin>` | Depth-limited extraction into an isolated directory |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/binwalk/binwalk_sigs.txt` (`parser: lines`)
- **Normalized Summary:** `recon/binwalk/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Extract embedded filesystem safely (depth 2)
```bash
mkdir -p recon/binwalk/fs && binwalk -e -M -d 2 -C recon/binwalk/fs firmware.bin
```

### Locate configs, keys, and web roots inside extracted firmware
```bash
find recon/binwalk/fs -maxdepth 5 \( -name '*.conf' -o -name '*.pem' -o -name '*.key' -o -name 'passwd' -o -name 'shadow' \) 2>/dev/null | head -n 50
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Authorized IoT / embedded firmware images.
- **Downstream Handoff:** `gitleaks` (hardcoded keys), `radare2` / `reverse-engineer-anything` (embedded ELF binaries), `trivy`.
- **ARTEX Graph Actions:**
  - `insert_assets`: Document embedded services, ports, and web UI paths found in configs.
  - `record_fact`: Log architecture, kernel/OS version, filesystem types (SquashFS/JFFS2), and entropy profile.
  - `report_finding`: Report confirmed hardcoded private keys, default credentials in firmware configs, or outdated embedded daemons.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Flat entropy ~0.99 across whole image | Firmware image is likely encrypted or compressed; check bootloader/header first. |
