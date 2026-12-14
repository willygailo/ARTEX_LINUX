# tlsx — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`tlsx`** (`tlsx`).

---

## 1. Helper Script (`scripts/run_tlsx.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `90s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Host/IP or path to host/IP list file |
| `--outdir recon/tlsx` | Destination directory for raw output (`tlsx.jsonl`) and `summary.json` |
| `--timeout 90` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 50` | Rate / thread / concurrency ceiling (where supported by `tlsx`) |
| `--dry-run` | Print the resolved command JSON without executing `tlsx` |
| `parse --input <FILE>` | Convert raw `tlsx.jsonl` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/tlsx/scripts/run_tlsx.py run --target "recon/live_subs.txt" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/tlsx/summary.json
python3 skills/tlsx/scripts/run_tlsx.py run --target "recon/live_subs.txt" --outdir recon/tlsx

# Parse an existing raw output file offline
python3 skills/tlsx/scripts/run_tlsx.py parse --input recon/tlsx/tlsx.jsonl --output recon/tlsx/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `-u <host> / -l <file>` | Single host/IP or target list file |
| `-p 443,8443` | TLS ports to inspect |
| `-san -cn` | Extract certificate Subject Alternative Names and Common Name |
| `-tls-version -cipher` | Report negotiated TLS protocol and cipher suite |
| `-expired -self-signed -mismatched` | Flag certificate hygiene anomalies |
| `-json -o <file>` | Write JSONL certificate records |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/tlsx/tlsx.jsonl` (`parser: jsonl`)
- **Normalized Summary:** `recon/tlsx/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Extract all unique SAN hostnames
```bash
jq -r '.subject_an[]?' recon/tlsx/tlsx.jsonl | sort -u | head -n 50
```

### Filter expired, self-signed, or legacy TLS 1.0/1.1 hosts
```bash
jq -r 'select(.expired or .self_signed or .tls_version=="tls10" or .tls_version=="tls11") | "\(.host):\(.port) ver=\(.tls_version) exp=\(.expired) self=\(.self_signed)"' recon/tlsx/tlsx.jsonl
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Resolved IPs (`dnsx`) or open TLS ports (`naabu` / `nmap`).
- **Downstream Handoff:** `dnsx` (verify newly discovered SAN domains), `testssl` / `sslyze` (deep TLS audit).
- **ARTEX Graph Actions:**
  - `insert_assets`: Register verified in-scope SAN hostnames and HTTPS `service` endpoints.
  - `record_fact`: Log certificate issuers, SAN scopes, expiry dates, and legacy TLS indicators.
  - `report_finding`: Confirm expired/mismatched certs or weak TLS 1.0/1.1 with `testssl`/`sslyze` before reporting.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Out-of-scope SANs on shared CDNs | Always filter extracted SANs against authorized root domains before probing. |
| Connection timeout on closed 8443 | Pass `-p 443` or only known open TLS ports from `naabu`. |
