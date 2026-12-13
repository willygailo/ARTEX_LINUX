# ARTEX Linux — Quick Start

Turnkey Linux (`amd64` / `arm64`) workspace for [ARTEX](https://github.com/RuoJi6/ARTEX) pre-packaged with **40 modular per-tool skills** under [`skills/`](skills/) and a one-command bootstrap script.

## 1. Clone & Setup

Prerequisites: Linux (`x86_64` or `arm64`), `curl`, `unzip`, `python3`, and Docker (or local PostgreSQL 15+).

```bash
git clone https://github.com/willygailo/ARTEX_LINUX.git
cd ARTEX_LINUX
./setup.sh
```

What `./setup.sh` does automatically:
- Downloads the latest official Linux `artex` binary from `RuoJi6/ARTEX` Releases and verifies `SHA256SUMS` (keeps the repo lightweight and supports both `amd64` and `arm64`).
- Generates local `config.json` and `.env` (`chmod 600`) with a strong random PostgreSQL password.
- Starts a dedicated PostgreSQL 16 container on `127.0.0.1:5433` via [`docker-compose.yml`](docker-compose.yml).

*(Optional: run `./setup.sh --install-tools` to also install `semgrep`, `grype`, `jwt_tool`, and `graphql-cop` into `~/.local/bin` via `uv`.)*

## 2. Add Your LLM API Key

Edit `.env` (never committed to Git) and add your API key—for example NVIDIA NIM (`build.nvidia.com`), OpenAI, Anthropic, or Ollama Cloud—or configure profiles directly inside the ARTEX Web UI under **LLM Configuration** (for OpenAI-compatible gateways like NVIDIA NIM or Ollama Cloud, set Format to **`OpenAI (Chat Completions)`**).

## 3. Run ARTEX

```bash
# Foreground (Ctrl+C to stop)
./run-artex.sh

# Background
nohup ./run-artex.sh > artex.log 2>&1 &
```

Open **http://localhost:8787** in your browser to create your admin password at `/setup`.

## Included Modular Skills (`skills/`)

Every tool lives in its own folder (`skills/<tool>/SKILL.md`) so agents only load what they need and you can toggle skills individually in **System → Skills**:

- **Built-in (3):** `api-recon`, `playwright-cli`, `scopesentry`
- **Recon & DNS (5):** `subfinder`, `amass`, `dnsx`, `puredns`, `tlsx`
- **Ports & Services (3):** `nmap`, `naabu`, `rustscan`
- **HTTP & Crawling (5):** `httpx`, `katana`, `gau`, `wafw00f`, `whatweb`
- **Content & API Discovery (5):** `ffuf`, `feroxbuster`, `kiterunner`, `arjun`, `paramspider`
- **Web, API, Auth, TLS & Traffic Auditing (9):** `nuclei`, `nikto`, `wpscan`, `testssl`, `jwt-tool`, `graphql-cop`, `interactsh`, `dalfox`, `tshark`
- **Secrets, SAST & SBOM (5):** `gitleaks`, `trufflehog`, `trivy`, `semgrep`, `grype`
- **Internal Network & AD Auditing (4):** `netexec`, `enum4linux-ng`, `certipy`, `impacket`
- **Reverse Engineering (1):** `reverse-engineer-anything` ([morluto/rea](https://github.com/morluto/rea) — native binaries, Electron/JS, Android APK, .NET, firmware via `rea` CLI / MCP)

> **Authorized Use Only:** Use ARTEX and these skills strictly within authorized environments, local labs, and legal scope. See [`README.md`](README.md) for upstream documentation and AGPL-3.0 licensing.
