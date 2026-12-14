---
name: hadolint
description: Fast Dockerfile security and best-practice linter checking root execution, unpinned base images, secret leaks, and shell script hygiene.
when_to_use: Auditing Dockerfiles in an authorized repository for container hardening weaknesses and unsafe build commands.
compatibility: Linux/Kali
---

# Hadolint — Dockerfile Security & Hygiene Linter

**Binary:** `~/.local/bin/hadolint`

## Scope & Guardrails
- Local static Dockerfile analysis (includes embedded ShellCheck for `RUN` instructions)—instant execution and zero network traffic.
- Use `-f json` for structured output and remember Hadolint exits non-zero when lint findings exist (`|| true`).

## Core Commands

```bash
# Audit a single Dockerfile in JSON format
hadolint -f json ./Dockerfile > recon/hadolint.json || true

# Audit all Dockerfiles across a repository
find ./target-repo -maxdepth 4 -name 'Dockerfile*' -exec hadolint -f json {} + > recon/hadolint_all.json || true

# Summarize warnings and errors concisely
jq -r '.[] | "[\(.level)] \(.code) @ \(.file):\(.line) — \(.message)"' recon/hadolint.json | head -n 50
```

## Security-Relevant Rules to Highlight
- `DL3002`: Last `USER` should not be `root`.
- `DL3006` / `DL3007`: Always tag base image versions explicitly (avoid `:latest`).
- `DL3020`: Use `COPY` instead of `ADD` for files and folders.
- `DL4006`: Set `SHELL ["/bin/bash", "-o", "pipefail", "-c"]` before piped `RUN` commands.

## ARTEX Reporting
- Record container hardening gaps (`USER root`, unpinned base images, `curl | sh` build steps, exposed build secrets) via `record_fact` / `report_finding` with exact `Dockerfile:line` citations.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_hadolint.py`
  ```bash
  python3 skills/hadolint/scripts/run_hadolint.py run --target "./Dockerfile" --dry-run
  python3 skills/hadolint/scripts/run_hadolint.py run --target "./Dockerfile" --outdir recon/hadolint
  ```
