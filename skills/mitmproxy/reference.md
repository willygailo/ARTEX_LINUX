# mitmproxy (mitmdump) — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`mitmproxy`** (`mitmdump`).

---

## 1. Helper Script (`scripts/run_mitmproxy.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `60s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Path to saved .flow file for non-interactive inspection |
| `--outdir recon/mitmproxy` | Destination directory for raw output (`mitmdump_flows.txt`) and `summary.json` |
| `--timeout 60` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 100` | Rate / thread / concurrency ceiling (where supported by `mitmdump`) |
| `--dry-run` | Print the resolved command JSON without executing `mitmdump` |
| `parse --input <FILE>` | Convert raw `mitmdump_flows.txt` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/mitmproxy/scripts/run_mitmproxy.py run --target "recon/session.flow" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/mitmproxy/summary.json
python3 skills/mitmproxy/scripts/run_mitmproxy.py run --target "recon/session.flow" --outdir recon/mitmproxy

# Parse an existing raw output file offline
python3 skills/mitmproxy/scripts/run_mitmproxy.py parse --input recon/mitmproxy/mitmdump_flows.txt --output recon/mitmproxy/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `-nr <file.flow>` | Offline non-interactive read of a saved mitmproxy flow capture |
| `--flow-detail 1|2` | Control header/body verbosity (`1` = summary lines, `2` = headers) |
| `--set hardump=out.har` | Convert `.flow` capture cleanly to standard HAR JSON |
| `--listen-host 127.0.0.1 -p 8899 -w out.flow` | Short-lived local capture on a non-conflicting port (do NOT bind :8788) |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/mitmproxy/mitmdump_flows.txt` (`parser: lines`)
- **Normalized Summary:** `recon/mitmproxy/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Filter flows for a specific API host and HTTP 200 responses
```bash
mitmdump -nr recon/session.flow '~d api\.example\.com & ~c 200' --flow-detail 2 | head -n 80
```

### Export flow capture to HAR
```bash
mitmdump -nr recon/session.flow --set hardump=recon/mitmproxy/session.har >/dev/null
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Recorded browser/mobile HTTP captures in authorized labs.
- **Downstream Handoff:** `api-recon`, `arjun`, or `jwt-tool` (offline token inspection).
- **ARTEX Graph Actions:**
  - `insert_assets`: Register observed API hosts and `endpoint` paths.
  - `record_fact`: Log custom auth headers, cookie attributes, CORS headers, and API response shapes.
  - `report_finding`: Report verified sensitive data leakage or missing auth/CORS controls with exact flow evidence.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Port 8788 conflict | ARTEX reserves `127.0.0.1:8788` for its built-in proxy—always use another port like `8899`. |
