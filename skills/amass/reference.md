# OWASP Amass — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`amass`** (`amass`).

---

## 1. Helper Script (`scripts/run_amass.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `90s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Authorized root domain (e.g. example.com) |
| `--outdir recon/amass` | Destination directory for raw output (`amass.txt`) and `summary.json` |
| `--timeout 90` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 20` | Rate / thread / concurrency ceiling (where supported by `amass`) |
| `--dry-run` | Print the resolved command JSON without executing `amass` |
| `parse --input <FILE>` | Convert raw `amass.txt` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/amass/scripts/run_amass.py run --target "example.com" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/amass/summary.json
python3 skills/amass/scripts/run_amass.py run --target "example.com" --outdir recon/amass

# Parse an existing raw output file offline
python3 skills/amass/scripts/run_amass.py parse --input recon/amass/amass.txt --output recon/amass/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `enum -passive -d <domain>` | Passive-only enumeration (safe and bounded for ARTEX) |
| `-timeout <min>` | Hard runtime limit in minutes (set `1` to stay inside 120s cap) |
| `intel -org <name>` | Discover ASNs and related root domains for an organization |
| `intel -asn <num>` | Reverse lookup root domains associated with an ASN |
| `-o <file>` | Write relationship or hostname output to file |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/amass/amass.txt` (`parser: lines`)
- **Normalized Summary:** `recon/amass/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Extract clean FQDNs from Amass v4 relationship lines
```bash
grep -Eo '([a-zA-Z0-9_-]+\.)+example\.com' recon/amass/amass.txt | sort -u > recon/amass_hosts.txt
```

### Merge Amass hosts with Subfinder results
```bash
cat recon/amass_hosts.txt | anew recon/subdomains_raw.txt | wc -l
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Authorized root domains or organization names from scope definition.
- **Downstream Handoff:** `dnsx` (resolution), `asnmap` / `cdncheck` (IP/CIDR classification).
- **ARTEX Graph Actions:**
  - `insert_assets`: Add verified in-scope `subdomain` and `ip` nodes after `dnsx` filtering.
  - `record_fact`: Record discovered ASNs, netblocks, and third-party CNAME/NS relationships.
  - `report_finding`: Escalate verified dangling CNAMEs or shadow external assets after live HTTP/DNS proof.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Amass v4 prints graph edges instead of bare hostnames | Parse hostnames with `grep -Eo` before piping to `dnsx`/`httpx`. |
| High RAM or timeout | Never use `-brute` in Amass; keep `-passive -timeout 1` and use `puredns` for active DNS bruteforcing. |
