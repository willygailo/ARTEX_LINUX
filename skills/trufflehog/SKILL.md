---
name: trufflehog
description: Deep credential and secret detector supporting git repositories, filesystems, and optional live verification of discovered keys.
when_to_use: Auditing source code, JS assets, or local repositories when deeper regex/entropy detectors beyond gitleaks are needed.
compatibility: Linux/Kali
mcps: browser
---

# TruffleHog — Deep Secret Discovery

**Binary:** `~/.local/bin/trufflehog`

## Scope & Guardrails
- Use `--no-verification` by default when auditing offline or when third-party API verification calls are out of scope; only enable verification when authorized.
- Output structured JSON (`--json`) and inspect redacted summaries first (`DetectorName`, `SourceMetadata`, `Verified`).

## Core Commands

```bash
# Offline filesystem scan (e.g., extracted JS bundles or workspace files)
trufflehog filesystem ./recon/js --no-verification --json > recon/trufflehog_fs.jsonl

# Offline git repository scan
trufflehog git file://./target-repo --no-verification --json > recon/trufflehog_git.jsonl

# Summarize matches without printing raw secrets
jq -r '"[\(.DetectorName)] verified=\(.Verified) file=\(.SourceMetadata.Data.Filesystem.file // .SourceMetadata.Data.Git.file // "unknown")"' recon/trufflehog_fs.jsonl | sort -u | head -n 40
```

## ARTEX Reporting
- Filter out public/non-sensitive client keys (e.g., Firebase public web API keys, Sentry DSNs, public Mapbox tokens) before escalating.
- Document confirmed exposed secrets via `record_fact` / `report_finding` with exact file path and detector type.
