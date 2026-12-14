---
name: testssl
description: Comprehensive TLS/SSL configuration auditor checking protocols, cipher suites, certificate chains, HSTS, and cryptographic weaknesses.
when_to_use: Performing a thorough cryptographic and TLS configuration audit on authorized HTTPS or STARTTLS services after tlsx flags weak or legacy settings.
compatibility: Linux/Kali
mcps: browser
---

# testssl — Deep TLS/SSL Security Audit

**Binary:** `/usr/bin/testssl` (also inspectable alongside `/usr/bin/sslyze`)

## Scope & Guardrails
- Safe, read-only TLS handshake testing—does not modify target state.
- Full `testssl` runs can exceed 120s on slow hosts; use targeted flags (`-p -s -h -S -U --fast`) and `--warnings batch` so scans finish in 20–60s.
- Always write machine-readable JSON (`--jsonfile recon/testssl.json`) and filter for `MEDIUM`/`HIGH`/`CRITICAL` severity entries.

## Core Commands

```bash
# Fast high-signal audit: protocols (-p), standard ciphers (-s), server defaults/cert (-S), HTTP headers (-h), common TLS vulns (-U)
testssl --fast --warnings batch -p -s -S -h -U \
  --jsonfile recon/testssl.json https://app.example.com:443 >/dev/null

# Audit STARTTLS services (SMTP/IMAP/PostgreSQL)
testssl --fast --warnings batch -t smtp -p -S --jsonfile recon/testssl_smtp.json mail.example.com:587 >/dev/null

# Extract non-OK findings concisely
jq -r '.[] | select(.severity=="LOW" or .severity=="MEDIUM" or .severity=="HIGH" or .severity=="CRITICAL") | "[\(.severity)] \(.id): \(.finding)"' recon/testssl.json | head -n 40
```

## ARTEX Reporting
- Report verified high-impact TLS issues (SSLv3/TLS 1.0/1.1 enabled, weak RC4/3DES/EXPORT ciphers, expired/invalid cert chains, missing HSTS) via `record_fact` or `report_finding` with exact JSON evidence.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_testssl.py`
  ```bash
  python3 skills/testssl/scripts/run_testssl.py run --target "https://app.example.com:443" --dry-run
  python3 skills/testssl/scripts/run_testssl.py run --target "https://app.example.com:443" --outdir recon/testssl
  ```
