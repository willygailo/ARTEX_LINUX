# testssl — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`testssl`** (`testssl`).

---

## 1. Helper Script (`scripts/run_testssl.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `100s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Authorized HTTPS/STARTTLS host:port (e.g. https://app.example.com:443) |
| `--outdir recon/testssl` | Destination directory for raw output (`testssl.json`) and `summary.json` |
| `--timeout 100` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 1` | Rate / thread / concurrency ceiling (where supported by `testssl`) |
| `--dry-run` | Print the resolved command JSON without executing `testssl` |
| `parse --input <FILE>` | Convert raw `testssl.json` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/testssl/scripts/run_testssl.py run --target "https://app.example.com:443" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/testssl/summary.json
python3 skills/testssl/scripts/run_testssl.py run --target "https://app.example.com:443" --outdir recon/testssl

# Parse an existing raw output file offline
python3 skills/testssl/scripts/run_testssl.py parse --input recon/testssl/testssl.json --output recon/testssl/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `--fast --warnings batch` | Non-interactive fast mode keeping runtime around 20-60s |
| `-p -s -S -h -U` | Check protocols, standard ciphers, server/cert defaults, HTTP security headers, and common TLS vulns |
| `-t smtp|imap|postgres` | Audit STARTTLS services on non-HTTP ports |
| `--jsonfile <file>` | Structured JSON array of severity-tagged checks |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/testssl/testssl.json` (`parser: json`)
- **Normalized Summary:** `recon/testssl/summary.json` (`count`, `preview[0..39]`, `truncated`)

### List all LOW/MEDIUM/HIGH/CRITICAL TLS findings
```bash
jq -r '.[] | select(.severity=="LOW" or .severity=="MEDIUM" or .severity=="HIGH" or .severity=="CRITICAL") | "[\(.severity)] \(.id): \(.finding)"' recon/testssl/testssl.json | head -n 40
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** TLS services flagged by `tlsx`, `nmap`, or `httpx`.
- **Downstream Handoff:** Cross-check with `sslyze` or remediation reporting.
- **ARTEX Graph Actions:**
  - `insert_assets`: Annotate HTTPS/STARTTLS `service` nodes with TLS posture.
  - `record_fact`: Record supported TLS versions, HSTS header posture, certificate chain details, and cipher strengths.
  - `report_finding`: Report verified SSLv3/TLS 1.0/1.1 acceptance, weak RC4/3DES/EXPORT ciphers, or expired/untrusted certificates.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Exceeds 100s on slow target | Split checks into `-p -S` (protocols + cert) first, then `-U`. |
