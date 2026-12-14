---
name: bandit
description: Python AST static security linter for detecting unsafe subprocess calls, SQL string formatting, insecure deserialization, and weak crypto.
when_to_use: Auditing authorized Python backends, CLI utilities, or scripts for common Python security vulnerabilities.
compatibility: Linux/Kali
---

# Bandit — Python Static Security Linter

**Binary:** `~/.local/bin/bandit`

## Scope & Guardrails
- Local offline static code analysis on authorized Python codebases—sends zero network traffic.
- Always exclude virtualenvs and test folders (`-x ./.venv,./venv,./tests`) and filter to medium/high severity (`-ll`) with JSON output (`-f json -o recon/bandit.json`) so results stay concise and high-signal.

## Core Commands

```bash
# Recursive Python security audit (medium+ severity, medium+ confidence)
bandit -r ./target-repo -ll -ii -x ./.venv,./venv,./node_modules,./tests \
  -f json -o recon/bandit.json || true

# Compact summary of flagged Python issues
jq -r '.results[] | "[\(.issue_severity)/\(.issue_confidence)] \(.test_id) (\(.test_name)) @ \(.filename):\(.line_number) — \(.issue_text)"' recon/bandit.json | head -n 50
```

## High-Signal Checks to Verify Manually
- `B602`/`B603`/`B605`: `subprocess(..., shell=True)` or `os.system` with untrusted input.
- `B301`/`B506`: `pickle.loads` or unsafe `yaml.load` (missing `SafeLoader`).
- `B608`: SQL string interpolation instead of parameterized queries.
- `B105`/`B106`: Hardcoded passwords/secrets.

## ARTEX Reporting
- Read the exact flagged lines to confirm user-input reachability before calling `report_finding`, and record verified issues with concrete Python remediation snippets.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_bandit.py`
  ```bash
  python3 skills/bandit/scripts/run_bandit.py run --target "./target-repo" --dry-run
  python3 skills/bandit/scripts/run_bandit.py run --target "./target-repo" --outdir recon/bandit
  ```
