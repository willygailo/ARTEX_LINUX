---
name: puredns
description: Wildcard-safe active DNS bruteforcing and subdomain permutation resolution using puredns, massdns, and alterx.
when_to_use: Expanding known subdomains via wordlist bruteforcing or smart permutations when passive sources are exhausted and active DNS probing is in scope.
compatibility: Linux/Kali
mcps: browser
---

# PureDNS — Wildcard-Safe DNS Bruteforcing & Permutations

**Binaries:** `~/go/bin/puredns`, `/usr/bin/massdns`, `~/go/bin/alterx`  
**Wordlists:** `/usr/share/seclists/Discovery/DNS/`

## Scope & Guardrails
- Active DNS enumeration generates high query volume—confirm active DNS recon is permitted and always throttle (`--rate-limit 500 --rate-limit-trusted 100`).
- Use small-to-medium SecLists wordlists (`subdomains-top1million-5000.txt` or `bitquark-subdomains-top100000.txt`) to finish cleanly within ARTEX's 120s timeout.
- Never skip wildcard filtering; PureDNS automatically validates against trusted resolvers.

## Core Commands

```bash
# Quick DNS bruteforce (top 5,000 subdomains)
puredns bruteforce /usr/share/seclists/Discovery/DNS/subdomains-top1million-5000.txt example.com \
  --rate-limit 500 --rate-limit-trusted 100 -w recon/puredns_brute.txt

# Generate smart permutations from known subdomains via alterx, then resolve safely
alterx -l recon/live_subs.txt -silent | head -n 50000 > recon/perms.txt
puredns resolve recon/perms.txt \
  --rate-limit 500 --rate-limit-trusted 100 -w recon/puredns_perms.txt
```

## Resolvers Note
- If `~/.config/puredns/resolvers.txt` is missing, supply `-r <(printf '1.1.1.1\n8.8.8.8\n9.9.9.9\n')` for small runs or maintain a validated public resolver list.

## ARTEX Reporting
- Merge newly discovered hostnames with `anew recon/live_subs.txt`, probe with `httpx`, and register confirmed hosts via `insert_assets`.
- Note wildcard DNS behavior or newly uncovered dev/staging/internal subdomains via `record_fact`.

## Reference & Helper Script
- Full flag matrix, output schemas, chaining, and troubleshooting: [reference.md](reference.md)
- Reusable Python wrapper & output parser: `scripts/run_puredns.py`
  ```bash
  python3 skills/puredns/scripts/run_puredns.py run --target "example.com" --dry-run
  python3 skills/puredns/scripts/run_puredns.py run --target "example.com" --outdir recon/puredns
  ```
