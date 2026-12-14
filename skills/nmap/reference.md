# Nmap — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`nmap`** (`nmap`).

---

## 1. Helper Script (`scripts/run_nmap.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `100s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Authorized host/IP (e.g. 203.0.113.10) or target list file |
| `--outdir recon/nmap` | Destination directory for raw output (`nmap.xml`) and `summary.json` |
| `--timeout 100` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 50` | Rate / thread / concurrency ceiling (where supported by `nmap`) |
| `--dry-run` | Print the resolved command JSON without executing `nmap` |
| `parse --input <FILE>` | Convert raw `nmap.xml` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/nmap/scripts/run_nmap.py run --target "203.0.113.10" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/nmap/summary.json
python3 skills/nmap/scripts/run_nmap.py run --target "203.0.113.10" --outdir recon/nmap

# Parse an existing raw output file offline
python3 skills/nmap/scripts/run_nmap.py parse --input recon/nmap/nmap.xml --output recon/nmap/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `-sT -sV` | Unprivileged TCP connect scan with service/version fingerprinting |
| `-p <ports>` | Scan exact ports found by `naabu`/`rustscan` instead of full sweeps |
| `-sC` | Run default safe NSE discovery scripts |
| `--host-timeout 85s --max-retries 2` | Prevent hangs past ARTEX's 120s worker limit |
| `-oX <file> / -oA <base>` | XML output for clean deterministic parsing |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/nmap/nmap.xml` (`parser: nmap_xml`)
- **Normalized Summary:** `recon/nmap/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Parse open ports and versions from XML via helper
```bash
python3 skills/nmap/scripts/run_nmap.py parse --input recon/nmap/nmap.xml
```

### Targeted deep fingerprint on specific open ports
```bash
nmap -sT -sV -sC -p 22,80,443,8080 --host-timeout 85s -oX recon/nmap/targeted.xml 203.0.113.10
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Open ports from `naabu` / `rustscan` or non-CDN IPs from `cdncheck`.
- **Downstream Handoff:** `httpx` (HTTP ports), `testssl`/`sslyze` (TLS ports), `nuclei`/`cvemap` (version checks).
- **ARTEX Graph Actions:**
  - `insert_assets`: Register every open `service` (`ip`, `port`, `protocol`, `product`, `version`).
  - `record_fact`: Log service banners, software versions, exposed databases/admin ports, and NSE metadata.
  - `report_finding`: Verify outdated/vulnerable services or unauthenticated exposures before calling `report_finding`.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| SYN scan (`-sS`) requires root | Use `-sT` by default when running ARTEX unprivileged. |
| Firewall drops probes causing timeout | Pass `-Pn --max-retries 1 --host-timeout 60s` on known-live hosts. |
