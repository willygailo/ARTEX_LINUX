---
name: yara
description: Rule-based binary and text pattern scanner for detecting indicators, signatures, embedded payloads, or suspicious artifacts across files and directories.
when_to_use: Scanning unpacked firmware, web roots, downloaded artifacts, or incident-response samples against YARA detection rules.
compatibility: Linux/Kali
---

# YARA — Signature & Artifact Pattern Scanning

**Binary:** `/usr/bin/yara`

## Scope & Guardrails
- Local read-only file scanning against authorized artifacts or incident-response directories.
- Always cap scan timeout (`-a 90`) and skip oversized files (`--max-process-memory` or targeted subdirectories) to stay well within ARTEX's 120s and 2048 MiB limits.

## Core Commands

```bash
# Scan a directory recursively with a YARA rule file (print matching rule + file + string offsets)
yara -r -s -a 90 rules.yar ./recon/extracted/ | head -n 80

# Fast match-only summary (rule name and file path)
yara -r -a 90 rules.yar ./recon/extracted/ | head -n 60

# Quick ad-hoc rule test against a sample directory
cat > /tmp/check_artifact.yar <<'EOF'
rule Suspicious_Hardcoded_PrivateKey {
  strings:
    $pem = "BEGIN RSA PRIVATE KEY"
    $ec  = "BEGIN EC PRIVATE KEY"
  condition:
    any of them
}
EOF
yara -r -a 60 /tmp/check_artifact.yar ./recon/extracted/
```

## ARTEX Reporting
- Verify rule matches manually to exclude benign libraries/test fixtures, then record confirmed indicators with exact file path, rule name, and byte offset via `record_fact` / `report_finding`.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_yara.py`
  ```bash
  python3 skills/yara/scripts/run_yara.py run --target "./recon/extracted" --dry-run
  python3 skills/yara/scripts/run_yara.py run --target "./recon/extracted" --outdir recon/yara
  ```
