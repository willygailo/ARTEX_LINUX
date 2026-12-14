# jwt_tool — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`jwt-tool`** (`jwt_tool`).

---

## 1. Helper Script (`scripts/run_jwt_tool.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `30s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | JWT string (eyJ...) for offline decode and claim/header audit |
| `--outdir recon/jwt-tool` | Destination directory for raw output (`jwt_inspect.txt`) and `summary.json` |
| `--timeout 30` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 1` | Rate / thread / concurrency ceiling (where supported by `jwt_tool`) |
| `--dry-run` | Print the resolved command JSON without executing `jwt_tool` |
| `parse --input <FILE>` | Convert raw `jwt_inspect.txt` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/jwt-tool/scripts/run_jwt_tool.py run --target "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIn0.signature" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/jwt-tool/summary.json
python3 skills/jwt-tool/scripts/run_jwt_tool.py run --target "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIn0.signature" --outdir recon/jwt-tool

# Parse an existing raw output file offline
python3 skills/jwt-tool/scripts/run_jwt_tool.py parse --input recon/jwt-tool/jwt_inspect.txt --output recon/jwt-tool/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `jwt_tool <JWT>` | Offline decode and static inspection of header (`alg`, `kid`), claims (`exp`, `iss`, `aud`), and expiry |
| `-V -pk public.pem` | Offline signature verification against an RSA/EC public key |
| `-V -ju https://auth.example.com/.well-known/jwks.json` | Verify token signature against a published JWKS endpoint |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/jwt-tool/jwt_inspect.txt` (`parser: lines`)
- **Normalized Summary:** `recon/jwt-tool/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Offline decode and inspect JWT claims safely
```bash
python3 skills/jwt-tool/scripts/run_jwt_tool.py run --target '<JWT>' --outdir recon/jwt-tool
```

### Verify JWT signature against published JWKS
```bash
jwt_tool '<JWT>' -V -ju https://auth.example.com/.well-known/jwks.json
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Tokens observed in authorized test sessions (`mitmproxy` / `api-recon`).
- **Downstream Handoff:** Auth configuration review and remediation recommendations.
- **ARTEX Graph Actions:**
  - `insert_assets`: Register discovered JWKS / OIDC issuer endpoints (`/.well-known/jwks.json`).
  - `record_fact`: Log signing algorithm, missing `exp`/`iss`/`aud` claims, token lifetime, and issuer URL.
  - `report_finding`: Report confirmed broken signature enforcement or sensitive PII in JWT payloads (redact raw tokens).

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Do not echo production bearer tokens in chat | Always redact token signatures in reports and summaries. |
