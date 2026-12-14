# httpx — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`httpx`** (`httpx`).

---

## 1. Helper Script (`scripts/run_httpx.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `90s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Single URL/host or path to host/port list file |
| `--outdir recon/httpx` | Destination directory for raw output (`httpx.jsonl`) and `summary.json` |
| `--timeout 90` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 50` | Rate / thread / concurrency ceiling (where supported by `httpx`) |
| `--dry-run` | Print the resolved command JSON without executing `httpx` |
| `parse --input <FILE>` | Convert raw `httpx.jsonl` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/httpx/scripts/run_httpx.py run --target "recon/live_subs.txt" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/httpx/summary.json
python3 skills/httpx/scripts/run_httpx.py run --target "recon/live_subs.txt" --outdir recon/httpx

# Parse an existing raw output file offline
python3 skills/httpx/scripts/run_httpx.py parse --input recon/httpx/httpx.jsonl --output recon/httpx/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `-u <target> / -l <file>` | Single host/URL or file of hosts/host:ports |
| `-sc -title -cl -td -server -cdn` | Capture status code, title, content length, tech stack, server header, and CDN |
| `-favicon -location -ip -cname` | Capture MurmurHash favicon ID, redirect target, IP, and CNAME |
| `-rl 50 -t 30 -timeout 10` | Polite rate & concurrency limits |
| `-http-proxy http://127.0.0.1:8788` | Optional ARTEX recording proxy for small targeted runs |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/httpx/httpx.jsonl` (`parser: jsonl`)
- **Normalized Summary:** `recon/httpx/summary.json` (`count`, `preview[0..39]`, `truncated`)

### List live HTTP 200/401/403 URLs with titles and tech
```bash
jq -r 'select(.status_code==200 or .status_code==401 or .status_code==403) | "[\(.status_code)] \(.url) | \(.title // "-") | \((.tech // []) | join(","))"' recon/httpx/httpx.jsonl | head -n 40
```

### Export live URLs for katana / gowitness / nuclei
```bash
jq -r '.url' recon/httpx/httpx.jsonl | sort -u > recon/live_urls.txt
```

### Group targets by detected technology
```bash
jq -r '.tech[]?' recon/httpx/httpx.jsonl | sort | uniq -c | sort -rn
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** `dnsx` (live subdomains) and `naabu` (open ports).
- **Downstream Handoff:** `katana`, `gowitness`, `wafw00f`, `whatweb`, `ffuf`, `nuclei`, `api-recon`.
- **ARTEX Graph Actions:**
  - `insert_assets`: Register every live web `service` and `app` with status, title, and tech stack.
  - `record_fact`: Log detected frameworks, auth gates (`401`/`403`), redirects, and CDN flags.
  - `report_finding`: Escalate exposed debug consoles, default credentials, or unintended internal apps after verification.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| 403/429 WAF throttling | Confirm WAF with `wafw00f` and reduce `-rl 10 -t 5`. |
| Duplicate HTTP/HTTPS entries | Filter by final `.url` and deduplicate redirects. |
