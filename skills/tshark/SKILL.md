---
name: tshark
description: Command-line packet analyzer for inspecting PCAP captures, DNS queries, TLS handshakes, and HTTP metadata in authorized lab environments.
when_to_use: Analyzing captured PCAP files or diagnosing protocol-level DNS, TLS, and HTTP behavior during authorized security assessments.
compatibility: Linux/Kali
mcps: browser
---

# TShark — Packet & Protocol Diagnostics

**Binary:** `/usr/bin/tshark`

## Scope & Guardrails
- Prefer **offline PCAP analysis (`-r capture.pcap`)** when inspecting traffic logs; only run live capture (`-i <iface> -a duration:30`) in authorized local/lab environments with explicit scope.
- Always bound live captures with `-a duration:30` and `-c 500` so commands finish well inside ARTEX's 120s timeout and memory limit.
- Use `-T fields` with explicit `-e` columns and `head` to keep output compact.

## Core Commands

```bash
# Summarize HTTP requests (host, method, URI, status) from a PCAP file
tshark -r capture.pcap -Y "http.request || http.response" \
  -T fields -e frame.number -e ip.src -e http.host -e http.request.method -e http.request.uri -e http.response.code \
  | head -n 50

# Extract TLS SNI hostnames and negotiated TLS versions from a PCAP
tshark -r capture.pcap -Y "tls.handshake.extensions_server_name" \
  -T fields -e ip.dst -e tls.handshake.extensions_server_name -e tls.handshake.version \
  | sort -u | head -n 50

# Extract DNS queries and resolved A/CNAME answers
tshark -r capture.pcap -Y "dns" \
  -T fields -e dns.qry.name -e dns.a -e dns.cname \
  | sort -u | head -n 50

# Protocol hierarchy statistics for quick triage
tshark -r capture.pcap -q -z io,phs | head -n 40
```

## ARTEX Reporting
- Register newly observed hosts, SNI domains, or internal endpoints via `insert_assets`.
- Log cleartext protocol usage (unencrypted HTTP/FTP/Telnet/LDAP), legacy TLS versions, or unexpected outbound beacons via `record_fact`.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_tshark.py`
  ```bash
  python3 skills/tshark/scripts/run_tshark.py run --target "recon/capture.pcap" --dry-run
  python3 skills/tshark/scripts/run_tshark.py run --target "recon/capture.pcap" --outdir recon/tshark
  ```
