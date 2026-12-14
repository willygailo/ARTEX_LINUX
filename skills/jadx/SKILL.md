---
name: jadx
description: Android APK and DEX decompiler for auditing Java/Kotlin source code, hardcoded API endpoints, secrets, and insecure crypto or WebView usage.
when_to_use: Statically auditing an authorized Android APK, AAB, or DEX artifact to recover readable Java source and inspect backend APIs and security controls.
compatibility: Linux/Kali
---

# JADX — Android APK/DEX Static Decompilation

**Binary:** `/usr/bin/jadx`

## Scope & Guardrails
- Runs locally on authorized APK/DEX files—no network traffic sent.
- Large APKs can consume significant RAM and time; use `-j 2` (or `-j 4`), `--no-res` when you only need code, and output into `recon/jadx_out/` so you stay inside ARTEX's 2048 MiB memory and 120s timeout limits.
- Never read entire decompiled directories into context—use targeted `grep`/`rg` searches and `gitleaks`.

## Core Commands

```bash
# Decompile APK source code cleanly (skip heavy resources if apktool handles them)
jadx --no-res -j 2 -d recon/jadx_out target.apk

# Search decompiled Java for backend URLs, API paths, and WebView/SSL patterns
grep -rnEo 'https?://[a-zA-Z0-9._:/?=&-]+' recon/jadx_out/sources | sort -u | head -n 60
grep -rnE 'setJavaScriptEnabled|addJavascriptInterface|TrustAll|X509TrustManager|ALLOW_ALL_HOSTNAME_VERIFIER' recon/jadx_out/sources | head -n 40

# Scan decompiled output for hardcoded secrets with gitleaks
gitleaks detect --no-git --source recon/jadx_out --redact --report-format json --report-path recon/apk_secrets.json
```

## ARTEX Reporting
- Register newly discovered mobile backend API domains/endpoints via `insert_assets`.
- Log disabled TLS certificate verification, unsafe WebView bridges, hardcoded credentials, or weak crypto via `record_fact` / `report_finding` with exact Java class & line references.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_jadx.py`
  ```bash
  python3 skills/jadx/scripts/run_jadx.py run --target "target.apk" --dry-run
  python3 skills/jadx/scripts/run_jadx.py run --target "target.apk" --outdir recon/jadx
  ```
