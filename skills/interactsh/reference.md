# Interactsh — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`interactsh`** (`interactsh-client`).

---

## 1. Helper Script (`scripts/run_interactsh.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `55s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Capture duration in seconds (default: 45) or custom interactsh server URL |
| `--outdir recon/interactsh` | Destination directory for raw output (`interactsh.jsonl`) and `summary.json` |
| `--timeout 55` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 1` | Rate / thread / concurrency ceiling (where supported by `interactsh-client`) |
| `--dry-run` | Print the resolved command JSON without executing `interactsh-client` |
| `parse --input <FILE>` | Convert raw `interactsh.jsonl` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/interactsh/scripts/run_interactsh.py run --target "45" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/interactsh/summary.json
python3 skills/interactsh/scripts/run_interactsh.py run --target "45" --outdir recon/interactsh

# Parse an existing raw output file offline
python3 skills/interactsh/scripts/run_interactsh.py parse --input recon/interactsh/interactsh.jsonl --output recon/interactsh/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `-n 1` | Generate one correlation OOB subdomain |
| `-json -o <file>` | Write JSONL callback records (`timestamp`, `protocol`, `remote-address`, `full-id`) |
| `-server <host>` | Point to a self-hosted `interactsh-server` when strict data residency is required |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/interactsh/interactsh.jsonl` (`parser: jsonl`)
- **Normalized Summary:** `recon/interactsh/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Summarize received DNS/HTTP OOB interactions
```bash
jq -r '"\(.timestamp) [\(.protocol)] from=\(."remote-address") id=\(."full-id")"' recon/interactsh/interactsh.jsonl
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Asynchronous webhook, SSRF/DNS diagnostic, or callback verification intents.
- **Downstream Handoff:** Correlation with triggering HTTP request recorded in ARTEX proxy (`127.0.0.1:8788`).
- **ARTEX Graph Actions:**
  - `insert_assets`: N/A — diagnostic callback listener.
  - `record_fact`: Record callback timestamps, protocol (`dns`/`http`), and source egress IP.
  - `report_finding`: Attach both the triggering request and matching JSONL callback record as proof.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Always runs until timeout | Expected for a listener—pass `--timeout 45` so it exits cleanly within ARTEX's 120s cap. |
