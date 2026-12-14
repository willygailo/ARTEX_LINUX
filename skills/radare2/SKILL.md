---
name: radare2
description: Non-interactive binary metadata, hardening mitigation (NX/PIE/RELRO/Canary), symbol, import, and disassembly analyzer via rabin2 and r2.
when_to_use: Quickly inspecting ELF/PE/Mach-O binaries for compiler mitigations, imported unsafe functions, strings, or targeted function disassembly without launching a GUI.
compatibility: Linux/Kali
---

# Radare2 (`r2` / `rabin2`) — Scriptable Binary Inspection

**Binaries:** `/usr/bin/radare2`, `/usr/bin/r2`, `/usr/bin/rabin2`

## Scope & Guardrails
- Local static analysis on authorized binaries only—always run **non-interactively** (`-q -c "..."` or `rabin2`) so commands exit immediately and never hang inside ARTEX's Bash runner.
- Avoid `aaa` on huge stripped binaries (>20 MB) as full recursive analysis can exceed 120s; use `rabin2` or `aa` + targeted function commands first.

## Core Commands

```bash
# Inspect binary architecture, PIE, NX, Canary, RELRO, and stripped status (JSON)
rabin2 -Ij target_bin | jq '{arch: .info.arch, bits: .info.bits, os: .info.os, pic: .info.pic, nx: .info.nx, canary: .info.canary, relro: .info.relro, stripped: .info.stripped}'

# List imported functions (spot unsafe C APIs like strcpy, gets, system, sprintf)
rabin2 -ij target_bin | jq -r '.imports[].name' | sort -u | head -n 60

# Extract readable strings from data sections with offsets
rabin2 -z target_bin | head -n 60

# Non-interactive function list and single-function disassembly via r2
r2 -q -c 'aa; afl~main' target_bin
r2 -q -c 'aa; pdf @ main' target_bin | head -n 80
```

## ARTEX Reporting
- Pair with `reverse-engineer-anything` (`rea`) for deep multi-file reconstruction, and document missing hardening flags (no PIE/NX/Canary/Full RELRO) or unsafe native imports via `record_fact` / `report_finding`.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_radare2.py`
  ```bash
  python3 skills/radare2/scripts/run_radare2.py run --target "./target_bin" --dry-run
  python3 skills/radare2/scripts/run_radare2.py run --target "./target_bin" --outdir recon/radare2
  ```
