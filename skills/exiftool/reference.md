# ExifTool — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`exiftool`** (`exiftool`).

---

## 1. Helper Script (`scripts/run_exiftool.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `60s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Path to downloaded file or directory of documents/images (e.g. recon/docs/) |
| `--outdir recon/exiftool` | Destination directory for raw output (`metadata.json`) and `summary.json` |
| `--timeout 60` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 1` | Rate / thread / concurrency ceiling (where supported by `exiftool`) |
| `--dry-run` | Print the resolved command JSON without executing `exiftool` |
| `parse --input <FILE>` | Convert raw `metadata.json` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/exiftool/scripts/run_exiftool.py run --target "recon/docs/" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/exiftool/summary.json
python3 skills/exiftool/scripts/run_exiftool.py run --target "recon/docs/" --outdir recon/exiftool

# Parse an existing raw output file offline
python3 skills/exiftool/scripts/run_exiftool.py parse --input recon/exiftool/metadata.json --output recon/exiftool/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `-r -j` | Recursive read-only metadata extraction in JSON format |
| `-Author -Creator -Producer -Software -GPSPosition` | Focus on high-signal leak fields |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/exiftool/metadata.json` (`parser: json`)
- **Normalized Summary:** `recon/exiftool/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Summarize authors, software generators, and GPS coordinates
```bash
jq -r '.[] | "\(.SourceFile) | author=\(.Author // .Creator // "-") | sw=\(.Producer // .Software // "-") | gps=\(.GPSPosition // "-")"' recon/exiftool/metadata.json | head -n 50
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Public PDFs, Office files, or images downloaded from authorized targets.
- **Downstream Handoff:** `cvemap` (check exposed document-generator versions) and OSINT correlation.
- **ARTEX Graph Actions:**
  - `insert_assets`: N/A — metadata audit tool.
  - `record_fact`: Log leaked internal usernames, software versions (LibreOffice, Acrobat, Ghostscript), and internal file paths.
  - `report_finding`: Report confirmed unintended sensitive metadata disclosure (PII, GPS, internal hostnames) with remediation (metadata stripping).

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Binary/unsupported files cause warnings | Filter target folder to `.pdf`, `.docx`, `.xlsx`, `.pptx`, `.jpg`, `.png`. |
