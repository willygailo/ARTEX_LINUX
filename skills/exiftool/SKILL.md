---
name: exiftool
description: Metadata analyzer for PDFs, Office documents, images, and media files to identify software versions, usernames, internal paths, and GPS leaks.
when_to_use: Auditing publicly downloadable documents or media artifacts on an authorized target for sensitive metadata disclosure.
compatibility: Linux/Kali
---

# ExifTool — Document & Media Metadata Auditing

**Binary:** `/usr/bin/exiftool`

## Scope & Guardrails
- Local read-only metadata extraction on authorized downloaded files (never write/modify files unless performing authorized sanitization).
- Output structured JSON (`-j`) and filter relevant fields (`Author`, `Creator`, `Producer`, `Software`, `CreateDate`, `GPSPosition`, `Title`, `HostComputer`).

## Core Commands

```bash
# Inspect all metadata of a single file
exiftool sample.pdf

# Batch extract high-signal metadata across a directory of downloaded documents (JSON)
exiftool -r -j -Author -Creator -Producer -Software -LastModifiedBy -Company -GPSPosition -CreateDate \
  recon/docs/ > recon/metadata.json

# Summarize unique authors, software tools, and GPS leaks
jq -r '.[] | "\(.SourceFile) | author=\(.Author // .Creator // "-") | software=\(.Producer // .Software // "-") | gps=\(.GPSPosition // "-")"' recon/metadata.json | head -n 50
```

## ARTEX Reporting
- Record leaked internal software versions (e.g., outdated PDF generators, internal CMS/Office versions), employee naming patterns, or unintended GPS/path disclosures via `record_fact`.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_exiftool.py`
  ```bash
  python3 skills/exiftool/scripts/run_exiftool.py run --target "recon/docs/" --dry-run
  python3 skills/exiftool/scripts/run_exiftool.py run --target "recon/docs/" --outdir recon/exiftool
  ```
