---
name: semgrep
description: Multi-language static application security testing (SAST) engine for auditing source code for OWASP security anti-patterns.
when_to_use: Reviewing authorized source code (JavaScript/TypeScript, Python, Go, Java, PHP, Ruby) for injection sinks, broken access control, insecure crypto, and auth bugs.
compatibility: Linux/Kali
mcps: browser
---

# Semgrep — Static Code Security Analysis (SAST)

**Binary:** `~/.local/bin/semgrep`

## Scope & Guardrails
- Runs locally on authorized source repositories or unpacked frontend/backend codebases.
- Use `--metrics=off` to disable telemetry, `--timeout 30` per file, and `--json -o recon/semgrep.json` for clean structured output.
- Start with targeted security rulesets (`p/owasp-top-ten`, `p/security-audit`, `p/secrets`, or language-specific packs like `p/javascript`, `p/python`, `p/golang`).

## Core Commands

```bash
# Run OWASP Top 10 & security-audit rulesets on a local codebase
semgrep scan --config p/owasp-top-ten --config p/security-audit \
  --severity ERROR --severity WARNING --metrics=off --quiet \
  --json --output recon/semgrep.json ./target-repo

# Language-focused scan (e.g., Node/Express or React frontend)
semgrep scan --config p/javascript --config p/nodejs --config p/react \
  --metrics=off --quiet --json --output recon/semgrep_js.json ./web

# Summarize findings by severity, rule, and file:line
jq -r '.results[] | "[\(.extra.severity)] \(.check_id) @ \(.path):\(.start.line)"' recon/semgrep.json | head -n 50
```

## ARTEX Reporting
- Read the exact flagged source lines to confirm reachability and rule out dead/test code before reporting.
- Record verified code weaknesses with exact file path, line range, and remediation advice via `record_fact` or `report_finding`.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_semgrep.py`
  ```bash
  python3 skills/semgrep/scripts/run_semgrep.py run --target "./target-repo" --dry-run
  python3 skills/semgrep/scripts/run_semgrep.py run --target "./target-repo" --outdir recon/semgrep
  ```
