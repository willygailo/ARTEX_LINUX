# JADX — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`jadx`** (`jadx`).

---

## 1. Helper Script (`scripts/run_jadx.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `100s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Path to authorized Android APK/DEX/AAB file (e.g. target.apk) |
| `--outdir recon/jadx` | Destination directory for raw output (`jadx_log.txt`) and `summary.json` |
| `--timeout 100` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 2` | Rate / thread / concurrency ceiling (where supported by `jadx`) |
| `--dry-run` | Print the resolved command JSON without executing `jadx` |
| `parse --input <FILE>` | Convert raw `jadx_log.txt` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/jadx/scripts/run_jadx.py run --target "target.apk" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/jadx/summary.json
python3 skills/jadx/scripts/run_jadx.py run --target "target.apk" --outdir recon/jadx

# Parse an existing raw output file offline
python3 skills/jadx/scripts/run_jadx.py parse --input recon/jadx/jadx_log.txt --output recon/jadx/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `--no-res` | Skip heavy XML resources (faster, lower RAM; pair with `apktool -s` for manifest/res) |
| `-j 2` | Cap decompiler threads so RAM stays well below ARTEX's 2048 MiB limit |
| `-d <dir>` | Output directory for decompiled Java/Kotlin sources |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/jadx/jadx_log.txt` (`parser: lines`)
- **Normalized Summary:** `recon/jadx/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Extract unique HTTP/HTTPS backend endpoints from decompiled Java
```bash
grep -rnEo 'https?://[a-zA-Z0-9._:/?=&-]+' recon/jadx/decompiled/sources | sort -u | head -n 60
```

### Audit unsafe TLS trust managers and WebView JS bridges
```bash
grep -rnE 'setJavaScriptEnabled|addJavascriptInterface|TrustAll|X509TrustManager|ALLOW_ALL_HOSTNAME_VERIFIER' recon/jadx/decompiled/sources | head -n 40
```

### Run gitleaks across decompiled sources
```bash
gitleaks detect --no-git --source recon/jadx/decompiled --redact --report-format json --report-path recon/jadx/secrets.json || true
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Authorized Android APK/DEX artifacts.
- **Downstream Handoff:** `apktool` (manifest/res), `gitleaks` (secrets), `semgrep` (Java/Kotlin SAST), `httpx` (discovered APIs).
- **ARTEX Graph Actions:**
  - `insert_assets`: Register verified mobile backend API hosts and `endpoint` paths.
  - `record_fact`: Log API base URLs, certificate pinning logic, auth schemes, and third-party SDKs.
  - `report_finding`: Report confirmed hardcoded private keys, disabled TLS verification, or exposed WebView interfaces with file:line proof.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| OutOfMemoryError on very large APK | Keep `--no-res -j 1` and avoid decompiling obfuscated third-party ad SDKs. |
