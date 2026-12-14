# Arjun — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`arjun`** (`arjun`).

---

## 1. Helper Script (`scripts/run_arjun.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `90s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Single live endpoint URL (or path to short curated URL list file) |
| `--outdir recon/arjun` | Destination directory for raw output (`arjun.json`) and `summary.json` |
| `--timeout 90` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 5` | Rate / thread / concurrency ceiling (where supported by `arjun`) |
| `--dry-run` | Print the resolved command JSON without executing `arjun` |
| `parse --input <FILE>` | Convert raw `arjun.json` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/arjun/scripts/run_arjun.py run --target "https://api.example.com/v1/search" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/arjun/summary.json
python3 skills/arjun/scripts/run_arjun.py run --target "https://api.example.com/v1/search" --outdir recon/arjun

# Parse an existing raw output file offline
python3 skills/arjun/scripts/run_arjun.py parse --input recon/arjun/arjun.json --output recon/arjun/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `-u <url> / -i <file>` | Target single endpoint or short curated list of live endpoints |
| `-m GET|POST|JSON|XML` | HTTP parameter transport mode (override via `-- -m JSON`) |
| `-t 5 --stable -T 10` | Conservative threads and 10s request timeout for stability |
| `--headers "Authorization: Bearer ..."` | Pass auth headers for authenticated endpoint auditing |
| `-oJ <file>` | Structured JSON mapping endpoint URLs to discovered parameter names |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/arjun/arjun.json` (`parser: json`)
- **Normalized Summary:** `recon/arjun/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Summarize discovered parameters per endpoint
```bash
jq -r 'to_entries[] | "\(.key) -> \(.value.params // .value | tostring)"' recon/arjun/arjun.json
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Verified live API/web routes from `katana`, `kiterunner`, `ffuf`, or `api-recon`.
- **Downstream Handoff:** Manual input-validation review, `dalfox` (safe reflection analysis), or `api-recon`.
- **ARTEX Graph Actions:**
  - `insert_assets`: Attach newly discovered parameter names to `endpoint` nodes.
  - `record_fact`: Log undocumented parameters (`debug`, `role`, `filter`, `callback`, `redirect`).
  - `report_finding`: Verify actual security impact (e.g., mass assignment, debug leak) before reporting.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| False positives on unstable dynamic responses | Always keep `--stable` enabled and re-check discovered parameter manually with `curl`. |
| Avoid state-mutating endpoints | Do not fuzz `DELETE` or payment/order-creation routes in production-like targets. |
