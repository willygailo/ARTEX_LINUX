# cdncheck — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`cdncheck`** (`cdncheck`).

---

## 1. Helper Script (`scripts/run_cdncheck.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `60s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | IP/host list file or single IP/host |
| `--outdir recon/cdncheck` | Destination directory for raw output (`cdncheck.jsonl`) and `summary.json` |
| `--timeout 60` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 50` | Rate / thread / concurrency ceiling (where supported by `cdncheck`) |
| `--dry-run` | Print the resolved command JSON without executing `cdncheck` |
| `parse --input <FILE>` | Convert raw `cdncheck.jsonl` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/cdncheck/scripts/run_cdncheck.py run --target "recon/ips.txt" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/cdncheck/summary.json
python3 skills/cdncheck/scripts/run_cdncheck.py run --target "recon/ips.txt" --outdir recon/cdncheck

# Parse an existing raw output file offline
python3 skills/cdncheck/scripts/run_cdncheck.py parse --input recon/cdncheck/cdncheck.jsonl --output recon/cdncheck/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `-i <file|ip>` | Single IP/domain or file path |
| `-resp` | Include detected provider name (Cloudflare, Akamai, AWS, etc.) |
| `-e` | Exclude CDN/WAF IPs and print only direct/origin candidates |
| `-jsonl -o <file>` | Structured JSONL classification output |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/cdncheck/cdncheck.jsonl` (`parser: jsonl`)
- **Normalized Summary:** `recon/cdncheck/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Extract direct non-CDN origin IPs
```bash
jq -r 'select(.cdn==false and .waf==false) | .input' recon/cdncheck/cdncheck.jsonl | sort -u > recon/origin_ips.txt
```

### Provider distribution summary
```bash
jq -r '.cdn_name // .waf_name // .cloud_name // "direct"' recon/cdncheck/cdncheck.jsonl | sort | uniq -c | sort -rn
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Resolved IPs from `dnsx` or `asnmap`.
- **Downstream Handoff:** `naabu` / `nmap` (scan only direct origin IPs, skip CDN edge ranges).
- **ARTEX Graph Actions:**
  - `insert_assets`: Annotate `ip` assets with CDN/WAF/cloud hosting classification.
  - `record_fact`: Record which hosts sit behind WAF/CDN edges vs. directly reachable origin IPs.
  - `report_finding`: Report confirmed direct-to-origin WAF bypasses only with live HTTP proof.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Cloud IP flagged as `cloud=true` | Cloud VMs (AWS/GCP/Azure) can still be valid origin targets—only skip CDN/WAF edge nodes unless in scope. |
