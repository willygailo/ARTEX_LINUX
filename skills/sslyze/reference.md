# SSLyze — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`sslyze`** (`sslyze`).

---

## 1. Helper Script (`scripts/run_sslyze.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `90s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | host:port (e.g. app.example.com:443) or file of host:port targets |
| `--outdir recon/sslyze` | Destination directory for raw output (`sslyze.json`) and `summary.json` |
| `--timeout 90` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 5` | Rate / thread / concurrency ceiling (where supported by `sslyze`) |
| `--dry-run` | Print the resolved command JSON without executing `sslyze` |
| `parse --input <FILE>` | Convert raw `sslyze.json` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/sslyze/scripts/run_sslyze.py run --target "app.example.com:443" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/sslyze/summary.json
python3 skills/sslyze/scripts/run_sslyze.py run --target "app.example.com:443" --outdir recon/sslyze

# Parse an existing raw output file offline
python3 skills/sslyze/scripts/run_sslyze.py parse --input recon/sslyze/sslyze.json --output recon/sslyze/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `--json_out=<file>` | Structured JSON scan output across all TLS checks |
| `--targets_in=<file>` | Batch scan a curated list of 1-10 `host:port` entries |
| `--mozilla_config=intermediate` | Check compliance against Mozilla TLS guidelines |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/sslyze/sslyze.json` (`parser: json`)
- **Normalized Summary:** `recon/sslyze/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Summarize accepted TLS protocols per host
```bash
jq -r '.server_scan_results[] | "\(.server_location.hostname):\(.server_location.port) | tls10=\(.scan_result.tls_1_0_cipher_suites.result.accepted_cipher_suites|length) tls11=\(.scan_result.tls_1_1_cipher_suites.result.accepted_cipher_suites|length) tls12=\(.scan_result.tls_1_2_cipher_suites.result.accepted_cipher_suites|length) tls13=\(.scan_result.tls_1_3_cipher_suites.result.accepted_cipher_suites|length)"' recon/sslyze/sslyze.json
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** HTTPS/TLS ports from `tlsx`, `naabu`, or `nmap`.
- **Downstream Handoff:** Direct remediation reporting or deeper inspection with `testssl`.
- **ARTEX Graph Actions:**
  - `insert_assets`: Update `service` TLS protocol metadata.
  - `record_fact`: Log accepted protocol matrix, OCSP stapling, and certificate trust validation.
  - `report_finding`: Report confirmed TLS 1.0/1.1, ROBOT/Heartbleed, or invalid certificate chains.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| SNI mismatch when scanning raw IP | Pass `hostname:443` instead of bare IP so SNI selects the right certificate. |
