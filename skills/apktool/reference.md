# Apktool — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`apktool`** (`apktool`).

---

## 1. Helper Script (`scripts/run_apktool.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `90s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Path to authorized Android APK file (e.g. target.apk) |
| `--outdir recon/apktool` | Destination directory for raw output (`apktool_log.txt`) and `summary.json` |
| `--timeout 90` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 1` | Rate / thread / concurrency ceiling (where supported by `apktool`) |
| `--dry-run` | Print the resolved command JSON without executing `apktool` |
| `parse --input <FILE>` | Convert raw `apktool_log.txt` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/apktool/scripts/run_apktool.py run --target "target.apk" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/apktool/summary.json
python3 skills/apktool/scripts/run_apktool.py run --target "target.apk" --outdir recon/apktool

# Parse an existing raw output file offline
python3 skills/apktool/scripts/run_apktool.py parse --input recon/apktool/apktool_log.txt --output recon/apktool/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `d -f -s -o <dir> <apk>` | Decode `AndroidManifest.xml` and `res/` cleanly without slow smali disassembly |
| `-r` | Skip resources if only smali is needed |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/apktool/apktool_log.txt` (`parser: lines`)
- **Normalized Summary:** `recon/apktool/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Audit high-signal AndroidManifest.xml security flags
```bash
grep -nE 'debuggable|allowBackup|usesCleartextTraffic|networkSecurityConfig|exported="true"|android:scheme=' recon/apktool/decoded/AndroidManifest.xml
```

### Inspect network_security_config.xml
```bash
find recon/apktool/decoded/res -name 'network_security_config.xml' -exec cat {} +
```

### List all Android permissions requested
```bash
grep -Eo 'android\.permission\.[A-Z0-9_]+' recon/apktool/decoded/AndroidManifest.xml | sort -u
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Authorized Android APK artifacts.
- **Downstream Handoff:** `jadx` (Java source inspection of exported components & deep-link handlers).
- **ARTEX Graph Actions:**
  - `insert_assets`: Document deep-link schemes and backend hosts found in `strings.xml` / `network_security_config.xml`.
  - `record_fact`: Record `debuggable`, `allowBackup`, `usesCleartextTraffic`, permissions, and exported components.
  - `report_finding`: Report confirmed `debuggable=true`, cleartext traffic policies, or unguarded exported providers/activities.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Resource decoding error on newer Android SDK | Pass `-- --use-aapt2` or inspect APK manifest with `jadx`. |
