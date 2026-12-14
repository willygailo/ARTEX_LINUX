# TruffleHog — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`trufflehog`** (`trufflehog`).

---

## 1. Helper Script (`scripts/run_trufflehog.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `90s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Path to local directory or git repo (e.g. ./recon/js) |
| `--outdir recon/trufflehog` | Destination directory for raw output (`trufflehog.jsonl`) and `summary.json` |
| `--timeout 90` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 4` | Rate / thread / concurrency ceiling (where supported by `trufflehog`) |
| `--dry-run` | Print the resolved command JSON without executing `trufflehog` |
| `parse --input <FILE>` | Convert raw `trufflehog.jsonl` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/trufflehog/scripts/run_trufflehog.py run --target "./recon/js" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/trufflehog/summary.json
python3 skills/trufflehog/scripts/run_trufflehog.py run --target "./recon/js" --outdir recon/trufflehog

# Parse an existing raw output file offline
python3 skills/trufflehog/scripts/run_trufflehog.py parse --input recon/trufflehog/trufflehog.jsonl --output recon/trufflehog/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `filesystem <dir> --no-verification --json` | Offline directory scan without calling third-party verification APIs |
| `git file://<abs-path> --no-verification --json` | Offline git commit-history scan |
| `--only-verified` | Only use when external verification calls are explicitly authorized |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/trufflehog/trufflehog.jsonl` (`parser: jsonl`)
- **Normalized Summary:** `recon/trufflehog/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Summarize detectors and file locations (redacted)
```bash
jq -r '"[\(.DetectorName)] verified=\(.Verified) file=\(.SourceMetadata.Data.Filesystem.file // .SourceMetadata.Data.Git.file // "unknown")"' recon/trufflehog/trufflehog.jsonl | sort -u | head -n 40
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Local repositories, JS bundles (`api-recon`), or unpacked APK/firmware trees.
- **Downstream Handoff:** Cross-reference with `gitleaks` and manual review.
- **ARTEX Graph Actions:**
  - `insert_assets`: N/A — local artifact secret scanner.
  - `record_fact`: Record detector type, source file, and git commit reference.
  - `report_finding`: Report confirmed real secret exposure (never paste raw secrets into reports).

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| High-entropy false positives in minified JS | Inspect surrounding lines before reporting; distinguish hashes/integrity strings from real credentials. |
