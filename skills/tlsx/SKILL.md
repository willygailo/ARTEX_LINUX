---
name: tlsx
description: Fast TLS/SSL connection prober for extracting certificate SAN/CN hostnames, issuer info, expiry, and TLS versions.
when_to_use: Discovering hidden hostnames from TLS Subject Alternative Names (SANs) on IPs/ports or quickly auditing TLS versions and expired/self-signed certs across many hosts.
compatibility: Linux/Kali
---

# tlsx — TLS Certificate & SAN Discovery

**Binary:** `~/go/bin/tlsx`

## Scope & Guardrails
- Safe, read-only TLS handshake inspection against authorized IPs, hostnames, and ports.
- Always filter extracted SANs against authorized scope before probing newly discovered domains.

## Core Commands

```bash
# Extract SAN and CN hostnames from live HTTPS hosts or IPs
tlsx -l recon/ips.txt -p 443,8443 -san -cn -silent -resp-only | sort -u > recon/tls_sans.txt

# Full TLS summary (version, cipher, expiry, self-signed, mismatched) in JSONL
tlsx -l recon/live_subs.txt -p 443 -tls-version -cipher -expired -self-signed -mismatched -silent -json -o recon/tlsx.jsonl

# Quick check for weak/legacy TLS (TLS 1.0 / 1.1) or expired certificates
jq -r 'select(.expired==true or .self_signed==true or .tls_version=="tls10" or .tls_version=="tls11") | "\(.host):\(.port) ver=\(.tls_version) expired=\(.expired) self_signed=\(.self_signed)"' recon/tlsx.jsonl
```

## Recommended Pipeline
```bash
# Discover vhosts/subdomains hosted on an IP, then verify DNS + HTTP
tlsx -u 203.0.113.10 -p 443,8443 -san -cn -silent -resp-only \
  | grep -E 'example\.com$' | dnsx -silent | httpx -silent -title -sc
```

## ARTEX Reporting
- Feed newly discovered in-scope SAN hostnames into `insert_assets`.
- Record expired, self-signed, mismatched, or legacy TLS 1.0/1.1 services as `record_fact` (escalate to `testssl` for deep verification before `report_finding`).

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_tlsx.py`
  ```bash
  python3 skills/tlsx/scripts/run_tlsx.py run --target "recon/live_subs.txt" --dry-run
  python3 skills/tlsx/scripts/run_tlsx.py run --target "recon/live_subs.txt" --outdir recon/tlsx
  ```
