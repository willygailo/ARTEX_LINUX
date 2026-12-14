# Naabu — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`naabu`** (`naabu`).

---

## 1. Helper Script (`scripts/run_naabu.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `90s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Authorized host/IP or path to host list file |
| `--outdir recon/naabu` | Destination directory for raw output (`naabu.jsonl`) and `summary.json` |
| `--timeout 90` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 800` | Rate / thread / concurrency ceiling (where supported by `naabu`) |
| `--dry-run` | Print the resolved command JSON without executing `naabu` |
| `parse --input <FILE>` | Convert raw `naabu.jsonl` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/naabu/scripts/run_naabu.py run --target "recon/origin_ips.txt" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/naabu/summary.json
python3 skills/naabu/scripts/run_naabu.py run --target "recon/origin_ips.txt" --outdir recon/naabu

# Parse an existing raw output file offline
python3 skills/naabu/scripts/run_naabu.py parse --input recon/naabu/naabu.jsonl --output recon/naabu/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `-host <h> / -l <file>` | Single host/IP or target list file |
| `-top-ports 100|1000` | Common port sets (fast and reliable under 90s) |
| `-ec / -exclude-cdn` | Skip full port scans on CDN edge IPs (only checks 80/443) |
| `-rate 800` | Packet rate cap to avoid packet loss or IDS throttling |
| `-json -o <file>` | Structured JSONL (`host`, `ip`, `port`) |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/naabu/naabu.jsonl` (`parser: jsonl`)
- **Normalized Summary:** `recon/naabu/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Format host:port pairs for httpx
```bash
jq -r '"\(.host // .ip):\(.port)"' recon/naabu/naabu.jsonl | sort -u > recon/open_hostports.txt
```

### Build comma-separated port list for Nmap -sV
```bash
jq -r '.port' recon/naabu/naabu.jsonl | sort -un | paste -sd,
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Live hosts (`dnsx`) filtered by `cdncheck`.
- **Downstream Handoff:** `nmap -sV -p <ports>` (service detection) and `httpx` (web probing).
- **ARTEX Graph Actions:**
  - `insert_assets`: Register open `service` ports via `insert_assets`.
  - `record_fact`: Log non-standard exposed ports (`:8080`, `:8443`, `:9000`, `:9200`, `:5432`).
  - `report_finding`: Escalate exposed unauthenticated services after `nmap`/`httpx` verification.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Unprivileged user warning for SYN scan | Naabu automatically falls back to TCP connect (`-s c`), which is safe and accurate. |
| False-positive ports behind stateful firewall | Confirm open ports with targeted `nmap -sT -sV`. |
