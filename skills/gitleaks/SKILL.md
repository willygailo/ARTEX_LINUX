---
name: gitleaks
description: Fast secret and credential scanner for git repositories, commit histories, and extracted source or web bundle directories.
when_to_use: Auditing local source code, downloaded JavaScript bundles, backups, or git repositories for hardcoded API keys, tokens, and private keys.
compatibility: Linux/Kali
mcps: browser
---

# Gitleaks — Repository & Directory Secret Scanning

**Binary:** `/usr/bin/gitleaks`

## Scope & Guardrails
- Runs locally on downloaded artifacts, repositories, or unpacked archives—sends zero traffic to target servers.
- Always use `--redact` when sharing reports in logs or summaries so raw secrets are not unnecessarily echoed into chat/console output; save full JSON locally in `recon/` and verify only sanitized metadata.

## Core Commands

```bash
# Scan a directory without git history (e.g., downloaded JS bundles or config folder)
gitleaks detect --no-git --source ./recon/js \
  --redact --report-format json --report-path recon/gitleaks_dir.json

# Scan a git repository including commit history
gitleaks detect --source ./target-repo \
  --redact --report-format json --report-path recon/gitleaks_git.json

# Summarize findings cleanly
jq -r '.[] | "[\(.RuleID)] \(.File):\(.StartLine) (commit: \(.Commit // "dir"))"' recon/gitleaks_dir.json | head -n 40
```

## ARTEX Reporting
- Verify whether any detected token is a real credential vs. a test placeholder or public client ID before reporting.
- Record verified secret exposures via `record_fact` or `report_finding` with file path, line number, and rule ID (keep raw secret values redacted in summaries).

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_gitleaks.py`
  ```bash
  python3 skills/gitleaks/scripts/run_gitleaks.py run --target "./recon/js" --dry-run
  python3 skills/gitleaks/scripts/run_gitleaks.py run --target "./recon/js" --outdir recon/gitleaks
  ```
