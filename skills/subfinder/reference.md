# Subfinder — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`subfinder`** (`subfinder`).

---

## 1. Helper Script (`scripts/run_subfinder.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `90s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Root domain (e.g. example.com) or path to a file of root domains |
| `--outdir recon/subfinder` | Destination directory for raw output (`subfinder.jsonl`) and `summary.json` |
| `--timeout 90` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 30` | Rate / thread / concurrency ceiling (where supported by `subfinder`) |
| `--dry-run` | Print the resolved command JSON without executing `subfinder` |
| `parse --input <FILE>` | Convert raw `subfinder.jsonl` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/subfinder/scripts/run_subfinder.py run --target "example.com" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/subfinder/summary.json
python3 skills/subfinder/scripts/run_subfinder.py run --target "example.com" --outdir recon/subfinder

# Parse an existing raw output file offline
python3 skills/subfinder/scripts/run_subfinder.py parse --input recon/subfinder/subfinder.jsonl --output recon/subfinder/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `-d <domain> / -dL <file>` | Single root domain or newline-delimited list of root domains |
| `-all` | Query all configured passive sources (higher recall, slightly slower) |
| `-recursive` | Restrict to passive sources that support recursive subdomain discovery |
| `-json -o <file>` | Write JSONL records containing `host`, `input`, and `source` |
| `-max-time <min>` | Hard runtime cap in minutes (use `1` or `2` inside ARTEX) |
| `-filter <regex>` | Exclude out-of-scope or noisy patterns before saving |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/subfinder/subfinder.jsonl` (`parser: jsonl`)
- **Normalized Summary:** `recon/subfinder/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Extract unique sorted hostnames
```bash
jq -r '.host' recon/subfinder/subfinder.jsonl | sort -u > recon/subdomains_raw.txt && wc -l recon/subdomains_raw.txt
```

### Count findings by passive source
```bash
jq -r '.source' recon/subfinder/subfinder.jsonl | sort | uniq -c | sort -rn | head -n 20
```

### Chain directly into dnsx
```bash
jq -r '.host' recon/subfinder/subfinder.jsonl | sort -u | dnsx -silent -a -cname -resp -o recon/dns_resolved.txt
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Authorized root domain list (`roots.txt`) or ASN/org intel from `amass` / `asnmap`.
- **Downstream Handoff:** `dnsx` (live DNS resolution & wildcard filtering) → `httpx` / `naabu`.
- **ARTEX Graph Actions:**
  - `insert_assets`: Register resolved live `subdomain` nodes only after `dnsx` verification.
  - `record_fact`: Log total passive count, interesting naming prefixes (`admin.*`, `api.*`, `dev.*`), and active passive sources.
  - `report_finding`: Passive subdomains alone are not findings; escalate dangling CNAMEs or exposed admin apps after live verification.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Stale / dead subdomains | Always pass through `dnsx` before probing or inserting into the Asset Graph. |
| Missing API-backed sources | Configure passive keys in `~/.config/subfinder/provider-config.yaml` (never commit keys). |
| Slow `-all` run | Cap with `-max-time 2` and run one root domain per worker intent. |
