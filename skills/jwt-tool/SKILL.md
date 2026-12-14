---
name: jwt-tool
description: JSON Web Token (JWT) inspection, claim analysis, and cryptographic validation auditing utility.
when_to_use: Decoding JWT headers/payloads, checking expiration/issuer/audience claims, and verifying token signature enforcement on authorized APIs.
compatibility: Linux/Kali
mcps: browser
---

# jwt_tool — JWT Inspection & Validation Auditing

**Binary:** `~/.local/bin/jwt_tool`

## Scope & Guardrails
- Always start with **offline decoding and static claim review** (`jwt_tool <TOKEN>`) before sending any verification requests.
- Only test token validation behavior against authorized test/staging endpoints or authorized assessment scopes; never modify production user accounts.
- Avoid echoing live production bearer tokens into logs or summaries—redact token signatures in reports.

## Core Commands

```bash
# Offline decode and inspect JWT header, claims, expiry (exp/nbf/iat), and algorithm
jwt_tool "<JWT_TOKEN>"

# Verify a JWT against a known public key or JWKS endpoint (offline validation)
jwt_tool "<JWT_TOKEN>" -V -pk public.pem
jwt_tool "<JWT_TOKEN>" -V -ju https://auth.example.com/.well-known/jwks.json

# Run standard validation checks against an authorized test endpoint (observe status codes)
jwt_tool -t https://api.example.com/v1/me \
  -rh "Authorization: Bearer <JWT_TOKEN>" -M pb -np -nr
```

## Checklist for Manual Review
- Check `alg` header (confirm strong asymmetric algorithms like `RS256`/`ES256` and rejection of `none`).
- Verify `exp`, `iss`, and `aud` claims are present and enforced server-side.
- Inspect payload claims for unintended PII or sensitive internal metadata exposure.

## ARTEX Reporting
- Record token structure, issuer/JWKS endpoints, and missing claim checks via `record_fact`.
- Confirm any broken signature or claim validation with a clean reproducible request/response pair before calling `report_finding`.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_jwt_tool.py`
  ```bash
  python3 skills/jwt-tool/scripts/run_jwt_tool.py run --target "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIn0.signature" --dry-run
  python3 skills/jwt-tool/scripts/run_jwt_tool.py run --target "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIn0.signature" --outdir recon/jwt-tool
  ```
