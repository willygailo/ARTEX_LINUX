# ffuf — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`ffuf`** (`ffuf`).

---

## 1. Helper Script (`scripts/run_ffuf.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `100s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | URL containing FUZZ placeholder (e.g. https://app.example.com/FUZZ) |
| `--outdir recon/ffuf` | Destination directory for raw output (`ffuf.json`) and `summary.json` |
| `--timeout 100` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 40` | Rate / thread / concurrency ceiling (where supported by `ffuf`) |
| `--dry-run` | Print the resolved command JSON without executing `ffuf` |
| `parse --input <FILE>` | Convert raw `ffuf.json` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/ffuf/scripts/run_ffuf.py run --target "https://app.example.com/FUZZ" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/ffuf/summary.json
python3 skills/ffuf/scripts/run_ffuf.py run --target "https://app.example.com/FUZZ" --outdir recon/ffuf

# Parse an existing raw output file offline
python3 skills/ffuf/scripts/run_ffuf.py parse --input recon/ffuf/ffuf.json --output recon/ffuf/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `-u <url/FUZZ>` | Target URL containing the `FUZZ` keyword |
| `-w <wordlist>` | SecLists wordlist (default: `Discovery/Web-Content/common.txt`) |
| `-ac` | Auto-calibrate response size/words/lines to filter soft-404 catch-alls |
| `-mc <codes>` | Match specific HTTP status codes (`200,204,301,302,307,401,403,405`) |
| `-rate 40 -t 20 -maxtime 85` | Polite rate, thread, and duration bounds for ARTEX |
| `-of json -o <file>` | Structured JSON output parsed cleanly by `run_ffuf.py parse` |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/ffuf/ffuf.json` (`parser: json`)
- **Normalized Summary:** `recon/ffuf/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Print compact status/size/URL table
```bash
jq -r '.results[] | "[\(.status)] \(.length)B \(.words)W \(.url)"' recon/ffuf/ffuf.json | head -n 40
```

### Virtual host discovery via Host header
```bash
ffuf -u https://example.com -H 'Host: FUZZ.example.com' -w /usr/share/seclists/Discovery/DNS/subdomains-top1million-5000.txt -ac -t 20 -rate 40 -maxtime 85 -s -of json -o recon/ffuf/vhosts.json
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Live web hosts (`httpx`) and WAF status (`wafw00f`).
- **Downstream Handoff:** `katana` / `api-recon` (deep route inspection) or `arjun` (parameter discovery).
- **ARTEX Graph Actions:**
  - `insert_assets`: Register verified discovered `endpoint` paths.
  - `record_fact`: Log exposed docs/metrics paths, status codes, and restricted `401`/`403` administrative routes.
  - `report_finding`: Confirm actual sensitive data exposure with a direct HTTP request before reporting.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Every path returns 200 (SPA fallback) | Ensure `-ac` is enabled or filter exact response word count with `-fw <words>`. |
| 429 Too Many Requests | Drop `--rate 10` and pass `-- -t 5`. |
