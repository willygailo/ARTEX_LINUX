# cvemap — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`cvemap`** (`cvemap`).

---

## 1. Helper Script (`scripts/run_cvemap.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `60s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | CVE ID (e.g. CVE-2024-3094) or product name (e.g. nginx) |
| `--outdir recon/cvemap` | Destination directory for raw output (`cvemap.json`) and `summary.json` |
| `--timeout 60` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 20` | Rate / thread / concurrency ceiling (where supported by `cvemap`) |
| `--dry-run` | Print the resolved command JSON without executing `cvemap` |
| `parse --input <FILE>` | Convert raw `cvemap.json` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/cvemap/scripts/run_cvemap.py run --target "nginx" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/cvemap/summary.json
python3 skills/cvemap/scripts/run_cvemap.py run --target "nginx" --outdir recon/cvemap

# Parse an existing raw output file offline
python3 skills/cvemap/scripts/run_cvemap.py parse --input recon/cvemap/cvemap.json --output recon/cvemap/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `-id <CVE-ID>` | Lookup exact CVE metadata, CVSS, EPSS, and KEV status |
| `-p <product> -s high,critical -l 20` | Search high/critical advisories for a fingerprinted software stack |
| `-kev` | Filter strictly to CISA Known Exploited Vulnerabilities |
| `-json -o <file>` | Structured JSON output |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/cvemap/cvemap.json` (`parser: json`)
- **Normalized Summary:** `recon/cvemap/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Summarize CVE ID, CVSS, EPSS, and KEV flag
```bash
jq -r '.[] | "\(.cve_id) [CVSS=\(.cvss_score // "n/a") EPSS=\(.epss_score // "n/a") KEV=\(.is_kev)]"' recon/cvemap/cvemap.json | head -n 30
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Fingerprinted product/version strings from `nmap`, `httpx`, `whatweb`, or `wpscan`.
- **Downstream Handoff:** Targeted `nuclei -id <CVE>` verification or patch verification.
- **ARTEX Graph Actions:**
  - `insert_assets`: Informational enrichment—does not add network assets.
  - `record_fact`: Record relevant CVEs, CVSS/EPSS priority, and KEV status for fingerprinted versions.
  - `report_finding`: Never report a CVE purely from product name—verify exact version and backport/patch status first.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| API key or rate limit notice | Configure `PDCP_API_KEY` in environment if ProjectDiscovery cloud limits anonymous lookups. |
