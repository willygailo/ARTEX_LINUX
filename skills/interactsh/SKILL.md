---
name: interactsh
description: Out-of-band (OOB) DNS and HTTP callback listener for verifying asynchronous or blind server-side interactions in authorized tests.
when_to_use: Confirming blind outbound DNS/HTTP requests (such as webhook delivery, PDF/image fetchers, or blind SSRF/XXE diagnostics) when no direct response body is returned.
compatibility: Linux/Kali
mcps: browser
---

# Interactsh — Out-of-Band (OOB) Callback Verification

**Binary:** `~/go/bin/interactsh-client`

## Scope & Guardrails
- Always run `interactsh-client` with a bounded timeout (`timeout 60s`) and `-json -o recon/interactsh.jsonl` so the listener never hangs past ARTEX's 120s command limit.
- Use OOB callbacks strictly as benign proof-of-interaction (DNS lookup or HTTP GET beacon) on authorized targets.
- Never transmit sensitive target data inside callback subdomains or query strings to public OOB servers—use a self-hosted `interactsh-server` if sensitive environments require strict data residency.

## Core Commands

```bash
# Start a short-lived listener in the background to capture callbacks for 45 seconds
timeout 45s interactsh-client -n 1 -json -o recon/interactsh.jsonl -v 2>recon/interactsh_url.log &
sleep 4
grep -Eo '[a-z0-9]{20,}\.oast\.[a-z]+' recon/interactsh_url.log | head -n 1

# After triggering the test request, inspect received DNS/HTTP interactions
jq -r '"\(.timestamp) [\(.protocol)] from=\(."remote-address") full_id=\(."full-id")"' recon/interactsh.jsonl
```

## ARTEX Reporting
- Include the exact callback timestamp, protocol (`dns`/`http`), source IP (`remote-address`), and triggering request in `record_fact` or `report_finding` as verifiable proof.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_interactsh.py`
  ```bash
  python3 skills/interactsh/scripts/run_interactsh.py run --target "45" --dry-run
  python3 skills/interactsh/scripts/run_interactsh.py run --target "45" --outdir recon/interactsh
  ```
