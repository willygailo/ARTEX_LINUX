---
name: volatility
description: Volatility 3 memory forensics framework for triaging RAM dumps (processes, network connections, command lines, and loaded modules).
when_to_use: Analyzing an authorized Linux or Windows memory dump during incident response, malware triage, or forensics labs.
compatibility: Linux/Kali
---

# Volatility 3 (`vol`) — Memory Forensics Triage

**Binary:** `~/.local/bin/vol`

## Scope & Guardrails
- Local offline read-only analysis on authorized memory images (`.raw`, `.vmem`, `.lime`, `.dmp`).
- Memory analysis can be CPU/RAM-intensive—run one focused plugin at a time (`windows.info`, `windows.pslist`, `windows.netscan`, `linux.pslist`) and redirect output to `recon/vol_*.txt` so you don't re-run expensive scans.

## Core Commands

```bash
# Identify OS / kernel metadata first (Windows or Linux image)
vol -f memory.raw windows.info > recon/vol_info.txt
head -n 40 recon/vol_info.txt

# Windows triage: process tree, command lines, and network sockets
vol -f memory.raw windows.pstree > recon/vol_pstree.txt
vol -f memory.raw windows.cmdline > recon/vol_cmdline.txt
vol -f memory.raw windows.netscan > recon/vol_netscan.txt

# Linux triage: running processes, bash history, and open sockets
vol -f memory.lime linux.pslist > recon/vol_linux_ps.txt
vol -f memory.lime linux.sockstat > recon/vol_linux_net.txt
head -n 50 recon/vol_pstree.txt recon/vol_netscan.txt 2>/dev/null || true
```

## ARTEX Reporting
- Summarize suspicious parent-child process trees, unexpected outbound sockets, and anomalous command lines via `record_fact` / `report_finding` with PIDs, timestamps, and plugin output excerpts.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_volatility.py`
  ```bash
  python3 skills/volatility/scripts/run_volatility.py run --target "memory.raw" --dry-run
  python3 skills/volatility/scripts/run_volatility.py run --target "memory.raw" --outdir recon/volatility
  ```
