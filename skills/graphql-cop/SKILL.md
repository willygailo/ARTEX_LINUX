---
name: graphql-cop
description: GraphQL security configuration auditor checking introspection exposure, query batching, field suggestions, and depth/alias limits.
when_to_use: Auditing an authorized GraphQL endpoint (e.g., /graphql, /api/graphql) for common GraphQL security misconfigurations.
compatibility: Linux/Kali
mcps: browser
---

# GraphQL Cop — GraphQL Security Auditor

**Binary:** `~/.local/bin/graphql-cop`

## Scope & Guardrails
- Run only against authorized GraphQL endpoints.
- Uses lightweight read-only queries to check security posture (introspection, field suggestions, batching, GraphiQL exposure, CSRF/GET query handling).
- Save output as JSON (`-o json`) so results can be parsed deterministically.

## Core Commands

```bash
# Audit a GraphQL endpoint and output JSON findings
graphql-cop -t https://api.example.com/graphql -o json > recon/graphql_cop.json

# Audit an authenticated GraphQL endpoint with a custom header
graphql-cop -t https://api.example.com/graphql \
  -H '{"Authorization": "Bearer <token>"}' -o json > recon/graphql_cop_auth.json

# Route through ARTEX traffic proxy for full request/response evidence
graphql-cop -t https://api.example.com/graphql -x http://127.0.0.1:8788 -o json > recon/graphql_cop.json

# Filter flagged checks
jq -r '.[] | select(.result == true) | "[\(.severity)] \(.title) — \(.description)"' recon/graphql_cop.json
```

## ARTEX Reporting
- Register confirmed GraphQL endpoints via `insert_assets` (`endpoint`).
- Record enabled introspection, exposed GraphiQL playgrounds, and missing query cost/batching limits via `record_fact` or `report_finding` with HTTP proof.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_graphql_cop.py`
  ```bash
  python3 skills/graphql-cop/scripts/run_graphql_cop.py run --target "https://api.example.com/graphql" --dry-run
  python3 skills/graphql-cop/scripts/run_graphql_cop.py run --target "https://api.example.com/graphql" --outdir recon/graphql-cop
  ```
