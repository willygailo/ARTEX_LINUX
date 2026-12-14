---
name: binwalk
description: Firmware image signature analyzer, entropy inspector, and embedded filesystem extractor for IoT and embedded security audits.
when_to_use: Analyzing authorized firmware images (.bin, .img, .fw) to identify embedded filesystems (SquashFS, JFFS2, CPIO), bootloaders, certificates, and configs.
compatibility: Linux/Kali
---

# Binwalk — Firmware Inspection & Extraction

**Binary:** `/usr/bin/binwalk`

## Scope & Guardrails
- Local static analysis on authorized firmware images only.
- Always run a **read-only signature scan first (`binwalk firmware.bin`)** before extracting, and extract into an isolated directory (`-C recon/fw_extract`) with `--matryoshka` avoided or depth-capped (`-d 2`) to prevent zip/archive bombs or disk exhaustion.

## Core Commands

```bash
# Read-only signature scan (offsets, compression, filesystems, kernels)
binwalk firmware.bin | head -n 60

# Check entropy (high flat entropy ~0.95-1.0 indicates encryption or compression)
binwalk -E -N firmware.bin | head -n 40

# Controlled extraction into isolated directory (depth-limited)
mkdir -p recon/fw_extract
binwalk -e -M -d 2 -C recon/fw_extract firmware.bin

# Audit extracted filesystem for configs, keys, web servers, and SUID binaries
find recon/fw_extract -maxdepth 5 \( -name '*.conf' -o -name '*.pem' -o -name '*.key' -o -name 'shadow' -o -name 'passwd' \) 2>/dev/null | head -n 50
```

## ARTEX Reporting
- Feed extracted web/config trees into `gitleaks`, `semgrep`, or `trivy` for secret and CVE auditing, and record firmware architecture, OS/service versions, and misconfigurations via `record_fact` / `report_finding`.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_binwalk.py`
  ```bash
  python3 skills/binwalk/scripts/run_binwalk.py run --target "firmware.bin" --dry-run
  python3 skills/binwalk/scripts/run_binwalk.py run --target "firmware.bin" --outdir recon/binwalk
  ```
