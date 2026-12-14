---
name: mitmproxy
description: Scriptable HTTP/HTTPS intercepting proxy (mitmdump) for recording, filtering, and exporting structured web/API traffic flows.
when_to_use: Inspecting recorded flow files, exporting HAR traces, or running a short-lived scriptable proxy session in an authorized lab when ARTEX's built-in proxy (:8788) needs custom filtering.
compatibility: Linux/Kali
---

# mitmproxy (`mitmdump`) — Scriptable Traffic Analysis

**Binaries:** `/usr/bin/mitmdump`, `/usr/bin/mitmproxy`

## Scope & Guardrails
- Prefer **non-interactive `mitmdump`** (never interactive `mitmproxy` TUI inside ARTEX's Bash runner).
- Do not bind port `8788` (reserved by ARTEX's built-in traffic proxy); use a separate ephemeral localhost port (e.g., `127.0.0.1:8899`) and always bound live capture with `timeout 60s`.
- Avoid writing sensitive auth tokens into plain summaries—inspect saved `.flow` files selectively.

## Core Commands

```bash
# Read and summarize an existing saved mitmproxy flow file (offline, non-interactive)
mitmdump -nr recon/session.flow --flow-detail 1 | head -n 60

# Filter flows by host/path/status from a capture file
mitmdump -nr recon/session.flow '~d api\.example\.com & ~c 200' --flow-detail 2 | head -n 80

# Short-lived localhost proxy capture on port 8899 (60s cap) saving to recon/capture.flow
timeout 60s mitmdump --listen-host 127.0.0.1 -p 8899 -w recon/capture.flow -q

# Export a flow file to HAR for downstream analysis
mitmdump -nr recon/session.flow --set hardump=recon/session.har >/dev/null
```

## ARTEX Reporting
- Register newly observed API routes, headers, and backend hosts via `insert_assets` and document auth/cookie/header anomalies via `record_fact`.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_mitmproxy.py`
  ```bash
  python3 skills/mitmproxy/scripts/run_mitmproxy.py run --target "recon/session.flow" --dry-run
  python3 skills/mitmproxy/scripts/run_mitmproxy.py run --target "recon/session.flow" --outdir recon/mitmproxy
  ```
