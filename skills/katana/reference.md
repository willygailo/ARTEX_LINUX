# Katana — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`katana`** (`katana`).

---

## 1. Helper Script (`scripts/run_katana.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `100s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Single live URL (https://...) or path to live URLs file |
| `--outdir recon/katana` | Destination directory for raw output (`katana.jsonl`) and `summary.json` |
| `--timeout 100` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 30` | Rate / thread / concurrency ceiling (where supported by `katana`) |
| `--dry-run` | Print the resolved command JSON without executing `katana` |
| `parse --input <FILE>` | Convert raw `katana.jsonl` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/katana/scripts/run_katana.py run --target "https://app.example.com" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/katana/summary.json
python3 skills/katana/scripts/run_katana.py run --target "https://app.example.com" --outdir recon/katana

# Parse an existing raw output file offline
python3 skills/katana/scripts/run_katana.py parse --input recon/katana/katana.jsonl --output recon/katana/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `-u <url> / -list <file>` | Target URL or file of URLs |
| `-d 3 -ct 80s` | Crawl depth and hard crawl duration cap |
| `-jc -kf all` | Parse JavaScript endpoints and inspect `robots.txt` / `sitemap.xml` |
| `-fs fqdn` | Strict FQDN field scope so crawler never leaves the authorized host |
| `-hl` | Headless browser mode for heavy SPAs (use `-c 5 -d 2` to save RAM) |
| `-ef <exts>` | Exclude static media extensions to reduce noise |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/katana/katana.jsonl` (`parser: jsonl`)
- **Normalized Summary:** `recon/katana/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Extract all discovered endpoints cleanly
```bash
jq -r '.request.endpoint' recon/katana/katana.jsonl | sort -u > recon/katana_urls.txt
```

### Filter parameterized URLs and deduplicate with uro
```bash
jq -r '.request.endpoint' recon/katana/katana.jsonl | grep '?' | uro > recon/katana_params.txt
```

### Find API, GraphQL, Swagger, and JS bundle routes
```bash
jq -r '.request.endpoint' recon/katana/katana.jsonl | grep -Ei '(/api/|/v[0-9]+/|graphql|swagger|openapi|\.js$)' | sort -u | head -n 50
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Live web URLs from `httpx`.
- **Downstream Handoff:** `api-recon` (deep SPA/JS analysis), `arjun` / `dalfox` (parameters), `nuclei`.
- **ARTEX Graph Actions:**
  - `insert_assets`: Register discovered `endpoint` URLs via `insert_assets`.
  - `record_fact`: Log API prefixes, OpenAPI/Swagger specs, GraphQL routes, and JS bundle locations.
  - `report_finding`: Verify any exposed sensitive endpoint before reporting.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Crawl hits logout or destructive links | Add `-- -filter-regex 'logout|signout|delete|remove'`. |
| SPA returns only `index.html` | Re-run single target with `-- -hl -d 2 -c 5` or switch to `api-recon`. |
