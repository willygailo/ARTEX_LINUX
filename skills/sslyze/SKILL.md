---
name: sslyze
description: Fast Python TLS/SSL scanner producing clean JSON reports for certificate chains, OCSP stapling, cipher suites, and TLS vulnerabilities.
when_to_use: Running a fast, structured JSON TLS/SSL audit on one or more authorized HTTPS hosts (faster alternative or complement to testssl).
compatibility: Linux/Kali
---

# SSLyze — Structured JSON TLS/SSL Auditing

**Binary:** `/usr/bin/sslyze`

## Scope & Guardrails
- Safe, read-only TLS handshake audit against authorized HTTPS/STARTTLS targets.
- Always write structured JSON (`--json_out recon/sslyze.json`) and keep target batches modest (1–10 hosts per run) so execution stays well under 120s.

## Core Commands

```bash
# Fast TLS audit of a single HTTPS host with JSON report
sslyze --json_out=recon/sslyze.json app.example.com:443 >/dev/null

# Audit multiple targets from a file (host:port per line)
sslyze --targets_in=recon/https_hosts.txt --json_out=recon/sslyze_batch.json >/dev/null

# Extract accepted TLS versions, weak protocols, and certificate trust status from JSON
jq -r '.server_scan_results[] | {
  target: "\(.server_location.hostname):\(.server_location.port)",
  tls10: (.scan_result.tls_1_0_cipher_suites.result.accepted_cipher_suites | length),
  tls11: (.scan_result.tls_1_1_cipher_suites.result.accepted_cipher_suites | length),
  tls12: (.scan_result.tls_1_2_cipher_suites.result.accepted_cipher_suites | length),
  tls13: (.scan_result.tls_1_3_cipher_suites.result.accepted_cipher_suites | length),
  heartbleed: .scan_result.heartbleed.result.is_vulnerable_to_heartbleed,
  robot: .scan_result.robot.result.robot_result
}' recon/sslyze.json
```

## ARTEX Reporting
- Report deprecated TLS 1.0/1.1 acceptance, untrusted/expired certificate chains, or ROBOT/Heartbleed/renegotiation weaknesses via `record_fact` / `report_finding`.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_sslyze.py`
  ```bash
  python3 skills/sslyze/scripts/run_sslyze.py run --target "app.example.com:443" --dry-run
  python3 skills/sslyze/scripts/run_sslyze.py run --target "app.example.com:443" --outdir recon/sslyze
  ```
