---
name: apktool
description: Android APK resource and manifest decoder for auditing AndroidManifest.xml, network_security_config.xml, exported components, and permissions.
when_to_use: Inspecting AndroidManifest.xml flags (debuggable, allowBackup, exported activities/providers/receivers), deep links, and cleartext traffic policies in an authorized APK.
compatibility: Linux/Kali
---

# Apktool — Android Manifest & Resource Auditing

**Binary:** `/usr/bin/apktool`

## Scope & Guardrails
- Local static inspection only on authorized APK files.
- Pass `-s` (`--no-src`) when you only need `AndroidManifest.xml` and `res/` (much faster and pairs cleanly with `jadx` for Java code).

## Core Commands

```bash
# Decode manifest and XML resources quickly (skip smali disassembly)
apktool d -f -s -o recon/apktool_out target.apk

# Check high-signal security flags in AndroidManifest.xml
grep -nE 'debuggable|allowBackup|usesCleartextTraffic|networkSecurityConfig|exported="true"|android:scheme=' \
  recon/apktool_out/AndroidManifest.xml

# Inspect network_security_config.xml if referenced
find recon/apktool_out/res -name 'network_security_config.xml' -exec cat {} +

# List requested dangerous permissions
grep -Eo 'android\.permission\.[A-Z0-9_]+' recon/apktool_out/AndroidManifest.xml | sort -u
```

## High-Signal Audit Checks
- `android:debuggable="true"` or `android:allowBackup="true"` in release builds.
- `cleartextTrafficPermitted="true"` or user-installed CA trust in `network_security_config.xml`.
- Exported `ContentProvider`, `Service`, `BroadcastReceiver`, or deep-link `Activity` components lacking permission guards.

## ARTEX Reporting
- Document manifest misconfigurations, custom URL schemes/deep links, and exposed exported components via `record_fact` / `report_finding`.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_apktool.py`
  ```bash
  python3 skills/apktool/scripts/run_apktool.py run --target "target.apk" --dry-run
  python3 skills/apktool/scripts/run_apktool.py run --target "target.apk" --outdir recon/apktool
  ```
