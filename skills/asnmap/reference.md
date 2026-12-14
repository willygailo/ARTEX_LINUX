# ASNMap — Reference Manual

Detailed flag reference, helper-script contract, output parsing recipes, troubleshooting, and ARTEX graph integration for **`asnmap`** (`asnmap`).

---

## 1. Helper Script (`scripts/run_asnmap.py`)

The bundled Python 3 stdlib wrapper enforces ARTEX's safe defaults (timeout `60s`, bounded output, automatic `PATH` lookup across `~/go/bin`, `~/.local/bin`, `/usr/local/bin`, `/usr/sbin`, `/usr/bin`) and parses raw results into `summary.json`.

| Subcommand / Flag | Purpose |
| :--- | :--- |
| `run --target <TARGET>` | Domain, IP, ASN (AS12345), or file of inputs |
| `--outdir recon/asnmap` | Destination directory for raw output (`asnmap.jsonl`) and `summary.json` |
| `--timeout 60` | Hard execution timeout in seconds (stays below ARTEX's 120s worker cap) |
| `--rate 20` | Rate / thread / concurrency ceiling (where supported by `asnmap`) |
| `--dry-run` | Print the resolved command JSON without executing `asnmap` |
| `parse --input <FILE>` | Convert raw `asnmap.jsonl` into a compact 40-item capped `summary.json` |

```bash
# Preview exact command before executing
python3 skills/asnmap/scripts/run_asnmap.py run --target "example.com" --dry-run

# Execute with ARTEX-safe defaults and auto-parse into recon/asnmap/summary.json
python3 skills/asnmap/scripts/run_asnmap.py run --target "example.com" --outdir recon/asnmap

# Parse an existing raw output file offline
python3 skills/asnmap/scripts/run_asnmap.py parse --input recon/asnmap/asnmap.jsonl --output recon/asnmap/summary.json
```

---

## 2. Key Flags & Modes

| Flag / Option | Description |
| :--- | :--- |
| `-d <domain>` | Resolve domain to owning ASN and CIDRs |
| `-i <ip>` | Lookup owning ASN and prefix for an IP |
| `-a <ASnum>` | List all CIDR prefixes announced by an ASN |
| `-org <name>` | Search ASNs registered to an organization |
| `-json -o <file>` | Structured JSONL output |

---

## 3. Output Format & Triage Recipes

- **Primary Output File:** `recon/asnmap/asnmap.jsonl` (`parser: jsonl`)
- **Normalized Summary:** `recon/asnmap/summary.json` (`count`, `preview[0..39]`, `truncated`)

### List announced CIDR blocks cleanly
```bash
jq -r '.as_range[]?' recon/asnmap/asnmap.jsonl | sort -u
```

### Group resolved IPs by ASN owner
```bash
jq -r '"\(.as_number) | \(.as_name) | \(.input)"' recon/asnmap/asnmap.jsonl | sort -u
```

---

## 4. Pipeline Chaining & ARTEX Graph Mapping

- **Upstream Inputs:** Root domains, org name, or resolved IPs from `dnsx`.
- **Downstream Handoff:** `cdncheck` (separate third-party cloud/CDN ASNs from owned ranges).
- **ARTEX Graph Actions:**
  - `insert_assets`: Only insert IP/CIDR assets explicitly authorized in task scope.
  - `record_fact`: Document hosting providers, ASN numbers, and owned vs. cloud-hosted IP ranges.
  - `report_finding`: Informational scoping tool—do not report ASNs as vulnerabilities.

---

## 5. False-Positive Triage & Troubleshooting

| Symptom / Edge Case | Recommended Fix |
| :--- | :--- |
| Shared cloud/CDN ASN returned | Do NOT scan shared AWS/Cloudflare/GCP CIDRs; only scan target-owned IPs. |
