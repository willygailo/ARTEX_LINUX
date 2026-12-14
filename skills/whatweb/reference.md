# WhatWeb — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`whatweb`** (`whatweb`).

---

## 1. Helper Script (`scripts/run_whatweb.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `60s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Single live URL (https://...) or path to live URLs file |
| `--outdir recon/whatweb` | Destination directory for raw output (`whatweb.json`) and `summary.json` |
| `--timeout 60` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 10` | Rate / thread / concurrency ceiling (where supported by `whatweb`) |
| `--dry-run` | Print the resolved command JSON without executing `whatweb` |
| `parse --input <FILE>` | Convert raw `whatweb.json` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/whatweb/scripts/run_whatweb.py run --target "https://app.example.com" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/whatweb/summary.json
python3 skills/whatweb/scripts/run_whatweb.py run --target "https://app.example.com" --outdir recon/whatweb

# Parse an existing raw output file offline
python3 skills/whatweb/scripts/run_whatweb.py parse --input recon/whatweb/whatweb.json --output recon/whatweb/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `-a 1` | Stealthy aggression level (1 HTTP request per URL — default for ARTEX) |
| `-i <file>` | Batch scan live URLs from file |
| `--log-json=<file>` | Structured JSON output of detected plugins, headers, cookies, and versions |
| `-v` | Verbose human-readable breakdown for single-host debugging |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/whatweb/whatweb.json` (`parser: json`)
- **Normalized Summary:** `recon/whatweb/summary.json` (`count`, `preview[0..39]`, `truncated`)

### List detected technologies per URL
```bash
jq -r '.[] | "\(.target) [\(.http_status)] -> \(.plugins | keys | join(", "))"' recon/whatweb/whatweb.json | head -n 40
```

### Extract server headers and software versions
```bash
jq -r '.[] | "\(.target) | server=\(.plugins.HTTPServer.string // ["-"] | join(",")) | powered=\(.plugins."X-Powered-By".string // ["-"] | join(","))"' recon/whatweb/whatweb.json
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Live URLs from `httpx`.
- **Downstream Handoff:** `wpscan` (WordPress), `nuclei -tags <stack>`, `cvemap` (version CVE lookup).
- **ARTEX Graph Actions:**
  - `insert_assets`: Enrich `app`/`service` nodes with detected CMS/framework/server versions.
  - `record_fact`: Record server banners, CMS stack, cookie security flags, and framework versions.
  - `report_finding`: Escalate outdated vulnerable CMS/server versions only after confirming exact version & patch status.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Aggression `-a 3` / `-a 4` noise | Keep `-a 1` to avoid sending hundreds of unrequested probe paths. |
