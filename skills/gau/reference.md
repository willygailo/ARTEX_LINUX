# gau (GetAllURLs) — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`gau`** (`gau`).

---

## 1. Helper Script (`scripts/run_gau.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `90s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Authorized root domain (e.g. example.com) |
| `--outdir recon/gau` | Destination directory for raw output (`gau_urls.txt`) and `summary.json` |
| `--timeout 90` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 5` | Rate / thread / concurrency ceiling (where supported by `gau`) |
| `--dry-run` | Print the resolved command JSON without executing `gau` |
| `parse --input <FILE>` | Convert raw `gau_urls.txt` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/gau/scripts/run_gau.py run --target "example.com" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/gau/summary.json
python3 skills/gau/scripts/run_gau.py run --target "example.com" --outdir recon/gau

# Parse an existing raw output file offline
python3 skills/gau/scripts/run_gau.py parse --input recon/gau/gau_urls.txt --output recon/gau/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `--threads 5 --timeout 30` | Bounded worker threads and per-provider HTTP timeout |
| `--blacklist <exts>` | Skip static image/font/CSS assets |
| `--providers wayback,commoncrawl,otx,urlscan` | Select specific public archive backends |
| `--subs` | Include historical URLs across subdomains (only when subdomains are in scope) |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/gau/gau_urls.txt` (`parser: lines`)
- **Normalized Summary:** `recon/gau/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Deduplicate historical URLs with uro
```bash
uro -i recon/gau/gau_urls.txt -o recon/gau/gau_dedup.txt && wc -l recon/gau/gau_dedup.txt
```

### Filter high-signal API, config, and parameterized URLs
```bash
grep -Ei '(\?|/api/|/v[0-9]+/|swagger|graphql|\.json|\.xml|\.bak|\.env)' recon/gau/gau_dedup.txt | head -n 80 > recon/gau/interesting.txt
```

### Verify which archived URLs are still live
```bash
httpx -l recon/gau/interesting.txt -silent -sc -cl -title -rl 30 -o recon/gau/live.txt
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Authorized root domains.
- **Downstream Handoff:** `uro` → `httpx` (liveness check) → `arjun` / `api-recon`.
- **ARTEX Graph Actions:**
  - `insert_assets`: Only register **verified live** endpoints returned by `httpx`.
  - `record_fact`: Document legacy API paths, deprecated endpoints, and recurring parameter names.
  - `report_finding`: Confirm live 200 responses and actual sensitive content before reporting exposed backups/configs.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Thousands of stale 404 URLs | Always deduplicate with `uro`, filter high-signal patterns first, and verify live via `httpx`. |
| One archive provider times out | Restrict via `-- --providers wayback,otx`. |
