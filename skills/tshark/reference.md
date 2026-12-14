# TShark — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`tshark`** (`tshark`).

---

## 1. Helper Script (`scripts/run_tshark.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `60s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Path to offline PCAP/PCAPNG file (e.g. recon/capture.pcap) |
| `--outdir recon/tshark` | Destination directory for raw output (`tshark_summary.txt`) and `summary.json` |
| `--timeout 60` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 500` | Rate / thread / concurrency ceiling (where supported by `tshark`) |
| `--dry-run` | Print the resolved command JSON without executing `tshark` |
| `parse --input <FILE>` | Convert raw `tshark_summary.txt` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/tshark/scripts/run_tshark.py run --target "recon/capture.pcap" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/tshark/summary.json
python3 skills/tshark/scripts/run_tshark.py run --target "recon/capture.pcap" --outdir recon/tshark

# Parse an existing raw output file offline
python3 skills/tshark/scripts/run_tshark.py parse --input recon/tshark/tshark_summary.txt --output recon/tshark/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `-r <pcap>` | Offline PCAP/PCAPNG analysis (preferred and completely safe) |
| `-Y <display-filter>` | Wireshark display filter (`http.request`, `dns`, `tls.handshake`) |
| `-T fields -e <field>` | Extract exact tab-separated protocol columns |
| `-q -z io,phs` | Protocol hierarchy summary statistics |
| `-a duration:30 -c 500` | Strict bounds if live capture is explicitly authorized in a local lab |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/tshark/tshark_summary.txt` (`parser: lines`)
- **Normalized Summary:** `recon/tshark/summary.json` (`count`, `preview[0..39]`, `truncated`)

### Extract unique TLS SNI hostnames from PCAP
```bash
tshark -r recon/capture.pcap -Y 'tls.handshake.extensions_server_name' -T fields -e tls.handshake.extensions_server_name | sort -u | head -n 50
```

### Protocol hierarchy summary
```bash
tshark -r recon/capture.pcap -q -z io,phs | head -n 40
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Lab packet captures or recorded traffic exports.
- **Downstream Handoff:** Asset discovery (`insert_assets`) and protocol security auditing (`testssl`/`httpx`).
- **ARTEX Graph Actions:**
  - `insert_assets`: Register newly observed hosts, SNI domains, and HTTP endpoints.
  - `record_fact`: Log cleartext HTTP/FTP/Telnet/LDAP usage, legacy TLS versions, and DNS patterns.
  - `report_finding`: Report cleartext credential/token transmission or unencrypted sensitive traffic with packet proof.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Huge PCAP floods stdout | Always cap with `-c 500` or pipe through `sort -u | head -n 50`. |
