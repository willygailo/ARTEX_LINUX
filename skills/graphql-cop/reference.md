# GraphQL Cop — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`graphql-cop`** (`graphql-cop`).

---

## 1. Helper Script (`scripts/run_graphql_cop.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `60s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Authorized GraphQL endpoint URL (e.g. https://api.example.com/graphql) |
| `--outdir recon/graphql-cop` | Destination directory for raw output (`graphql_cop.json`) and `summary.json` |
| `--timeout 60` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 5` | Rate / thread / concurrency ceiling (where supported by `graphql-cop`) |
| `--dry-run` | Print the resolved command JSON without executing `graphql-cop` |
| `parse --input <FILE>` | Convert raw `graphql_cop.json` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/graphql-cop/scripts/run_graphql_cop.py run --target "https://api.example.com/graphql" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/graphql-cop/summary.json
python3 skills/graphql-cop/scripts/run_graphql_cop.py run --target "https://api.example.com/graphql" --outdir recon/graphql-cop

# Parse an existing raw output file offline
python3 skills/graphql-cop/scripts/run_graphql_cop.py parse --input recon/graphql-cop/graphql_cop.json --output recon/graphql-cop/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `-t <url>` | Target GraphQL endpoint URL |
| `-o json` | Structured JSON array of security checks (`result`, `severity`, `title`, `description`) |
| `-H '{"Authorization":"Bearer ..."}'` | Pass custom JSON headers for authenticated GraphQL auditing |
| `-x http://127.0.0.1:8788` | Route checks through ARTEX's traffic recording proxy for evidence |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/graphql-cop/graphql_cop.json` (`parser: json`)
- **Normalized Summary:** `recon/graphql-cop/summary.json` (`count`, `preview[0..39]`, `truncated`)

### List all triggered GraphQL misconfigurations
```bash
jq -r '.[] | select(.result==true) | "[\(.severity)] \(.title) — \(.description)"' recon/graphql-cop/graphql_cop.json
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** GraphQL routes discovered via `katana`, `kiterunner`, `ffuf`, or `api-recon`.
- **Downstream Handoff:** Manual schema review (if introspection is enabled) and authorization testing.
- **ARTEX Graph Actions:**
  - `insert_assets`: Register confirmed GraphQL `endpoint` URLs.
  - `record_fact`: Log introspection posture, field suggestions, GraphiQL IDE exposure, and batching/alias limits.
  - `report_finding`: Report confirmed production introspection exposure or missing batching/depth controls with HTTP proof.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Endpoint requires auth header | Pass `-- -H '{"Authorization": "Bearer <token>"}'`. |
