# Kiterunner (kr) — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`kiterunner`** (`kr`).

---

## 1. Helper Script (`scripts/run_kiterunner.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `100s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Live API base URL (e.g. https://api.example.com) |
| `--outdir recon/kiterunner` | Destination directory for raw output (`kiterunner.jsonl`) and `summary.json` |
| `--timeout 100` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 20` | Rate / thread / concurrency ceiling (where supported by `kr`) |
| `--dry-run` | Print the resolved command JSON without executing `kr` |
| `parse --input <FILE>` | Convert raw `kiterunner.jsonl` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/kiterunner/scripts/run_kiterunner.py run --target "https://api.example.com" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/kiterunner/summary.json
python3 skills/kiterunner/scripts/run_kiterunner.py run --target "https://api.example.com" --outdir recon/kiterunner

# Parse an existing raw output file offline
python3 skills/kiterunner/scripts/run_kiterunner.py parse --input recon/kiterunner/kiterunner.jsonl --output recon/kiterunner/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `brute -w <txt>` | Fast REST path discovery with SecLists API endpoint wordlists |
| `scan -w <file.kite>` | Context-aware HTTP method + path discovery using Assetnote `.kite` datasets |
| `-x 5 -j 20` | Max connections per host and concurrent jobs |
| `--fail-status-codes 400,404,429,502,503` | Baseline status codes to ignore |
| `-o json` | Machine-readable JSON output |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/kiterunner/kiterunner.jsonl` (`parser: jsonl`)
- **Normalized Summary:** `recon/kiterunner/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Inspect discovered REST API routes
```bash
python3 skills/kiterunner/scripts/run_kiterunner.py parse --input recon/kiterunner/kiterunner.jsonl
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** API subdomains (`api.*`, `gateway.*`) from `httpx` / `katana`.
- **Downstream Handoff:** `arjun` (parameter discovery), `api-recon` (runtime API capture), `graphql-cop`.
- **ARTEX Graph Actions:**
  - `insert_assets`: Register verified REST `endpoint` paths and allowed HTTP methods.
  - `record_fact`: Log versioned API prefixes (`/v1/`, `/v2/`), auth requirements (`401`/`403`), and undocumented routes.
  - `report_finding`: Confirm broken access control or unauthenticated sensitive data exposure before reporting.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Catch-all 200 JSON error body | Filter noisy length/content with `--ignore-length` after checking one invalid path. |
