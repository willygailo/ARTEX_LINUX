# Shodan CLI — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`shodan`** (`shodan`).

---

## 1. Helper Script (`scripts/run_shodan.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `60s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Authorized IP address (host lookup) or Shodan search query |
| `--outdir recon/shodan` | Destination directory for raw output (`shodan.txt`) and `summary.json` |
| `--timeout 60` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 10` | Rate / thread / concurrency ceiling (where supported by `shodan`) |
| `--dry-run` | Print the resolved command JSON without executing `shodan` |
| `parse --input <FILE>` | Convert raw `shodan.txt` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/shodan/scripts/run_shodan.py run --target "203.0.113.10" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/shodan/summary.json
python3 skills/shodan/scripts/run_shodan.py run --target "203.0.113.10" --outdir recon/shodan

# Parse an existing raw output file offline
python3 skills/shodan/scripts/run_shodan.py parse --input recon/shodan/shodan.txt --output recon/shodan/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `shodan info` | Verify API key status and remaining query credits |
| `shodan host <ip>` | Passive open ports, banners, SSL metadata, and historical CVEs for an IP |
| `shodan search --limit 50 --fields ...` | Structured tabular search by hostname, org, or SSL CN |
| `shodan domain <domain>` | Passive DNS records for a domain (plan-dependent) |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/shodan/shodan.txt` (`parser: lines`)
- **Normalized Summary:** `recon/shodan/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Check account status and query credits
```bash
shodan info
```

### Search authorized domain hosts cleanly
```bash
shodan search --limit 50 --fields ip_str,port,org,hostnames 'hostname:example.com' | head -n 40
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Authorized IPs (`dnsx`) or root domains.
- **Downstream Handoff:** `httpx` / `nmap` / `cvemap` (live verification and CVE validation).
- **ARTEX Graph Actions:**
  - `insert_assets`: Add live-verified ports and hostnames via `insert_assets`.
  - `record_fact`: Record passive banners, historical ports, and ASN/org ownership.
  - `report_finding`: Never report passive Shodan CVE tags without live version/behavior confirmation.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| `Please run "shodan init <api key>"` | Initialize Shodan CLI with a valid key before running searches. |
| Stale cached banners | Confirm live state with `nmap`/`httpx` before reporting. |
