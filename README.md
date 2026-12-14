<div align="center">

<img src="assets/banner.svg" alt="ARTEX LINUX — Autonomous AI Security Workspace" width="100%" />

<br />
<br />

[![Platform](https://img.shields.io/badge/Platform-Linux%20amd64%20%7C%20arm64-06B6D4?style=for-the-badge&logo=linux&logoColor=white)](QUICKSTART.md)
[![Skills](https://img.shields.io/badge/Modular%20Skills-64%20Tools-10B981?style=for-the-badge&logo=kalilinux&logoColor=white)](#-included-modular-skills-64-folders)
[![Database](https://img.shields.io/badge/PostgreSQL-16%20Alpine-336791?style=for-the-badge&logo=postgresql&logoColor=white)](docker-compose.yml)
[![Contributors](https://img.shields.io/github/contributors/willygailo/ARTEX_LINUX?style=for-the-badge&color=8B5CF6&logo=github)](https://github.com/willygailo/ARTEX_LINUX/graphs/contributors)
[![License](https://img.shields.io/badge/License-AGPL--3.0-F59E0B?style=for-the-badge)](https://www.gnu.org/licenses/agpl-3.0.html)

**Turnkey Linux & Kali workspace for [ARTEX](https://github.com/RuoJi6/ARTEX) — an autonomous multi-agent security assessment platform powered by a Dual-Graph engine (Exploration Graph + Asset Graph), MITM traffic recording, and 64 isolated per-tool skills.**

[🚀 Quick Start](#-quick-start-3-commands) ·
[✨ Key Features](#-key-features) ·
[🧩 64 Modular Skills](#-included-modular-skills-64-folders) ·
[🤖 LLM Setup](#-llm-provider-configuration) ·
[🏗️ Architecture](#️-architecture-overview) ·
[🤝 Contributors](#-contributors) ·
[⚖️ License & Ethics](#️-authorized-use--license)

</div>

---

## ✨ Key Features

| Pillar | Capabilities |
| :--- | :--- |
| 🧠 **Dual-Graph AI Engine** | Separates **Asset Graph** (global deduplicated domains, subdomains, IPs, services, endpoints) from **Exploration Graph** (per-task goals, intents, facts, findings, and lineage) so planner and worker agents collaborate systematically. |
| 🧩 **64 Complete Per-Tool Skills** | Every CLI tool lives in its own isolated folder (`skills/<tool>/`) with `SKILL.md`, a deep `reference.md` manual, and an executable Python 3 `scripts/run_<tool>.py` wrapper/parser (`--dry-run`, `run`, `parse`)—toggleable per agent in **System → Skills**. |
| ⚡ **One-Command Bootstrap (`setup.sh`)** | Auto-detects `linux-amd64` / `linux-arm64`, downloads the latest official `RuoJi6/ARTEX` release binary, verifies `SHA256SUMS`, provisions PostgreSQL 16 via Docker Compose, and creates `chmod 600` local configs with zero leaked secrets. |
| 🔍 **MITM Traffic Recording & Guardrails** | Built-in recording proxy (`127.0.0.1:8788`), interactive human-in-the-loop approval gates, manual vulnerability retesting (`retester`), and AI finding deduplication/unified reporting. |
| 🤖 **Multi-LLM Flexibility** | Works with **NVIDIA NIM (`build.nvidia.com`)**, **OpenAI**, **Anthropic**, **Gemini**, and **Ollama Cloud** via `.env` or live multi-profile pools inside the Web UI. |
| 🔄 **Built-in Supervisor & Updates** | Supervised by `start.sh` via `run-artex.sh` (`PATH`-hardened for `~/go/bin` and `~/.local/bin`) with automatic crash backoff and one-click UI self-updates/rollbacks. |

---

## 🚀 Quick Start (3 Commands)

> **Prerequisites:** Linux (`x86_64` or `arm64`, e.g., Kali / Ubuntu / Debian), `curl`, `unzip`, `python3`, and Docker (or local PostgreSQL 15+).

```bash
# 1. Clone the lightweight repository
git clone https://github.com/willygailo/ARTEX_LINUX.git
cd ARTEX_LINUX

# 2. Download SHA256-verified artex binary, start Postgres 16, and create .env + config.json
./setup.sh

# 3. Launch ARTEX (Web UI on :8787, traffic proxy on 127.0.0.1:8788)
./run-artex.sh
```

Then open **http://localhost:8787** in your browser to create your admin password at `/setup`.

### ⚙️ Useful Script Options

| Command | Description |
| :--- | :--- |
| `./setup.sh` | Full setup: downloads & SHA256-verifies latest Linux `artex`, creates `.env` & `config.json` (`chmod 600`), and starts `artex-postgres` on `127.0.0.1:5433`. |
| `./setup.sh --binary-only` | Only downloads and verifies the latest native Linux `artex` binary (keeps existing configs and `skills/`). |
| `./setup.sh --install-tools` | Also installs extra user-space tools (`semgrep`, `grype`, `jwt_tool`, `graphql-cop`, `bandit`, `checkov`, `osv-scanner`, `hadolint`) into `~/.local/bin` via `uv`. |
| `./run-artex.sh` | Loads `.env`, prepends `$HOME/go/bin:$HOME/.local/bin:/usr/local/bin` to `PATH`, checks for duplicate instances on `:8787`, and starts ARTEX in the foreground (`Ctrl+C` to stop). |
| `./run-artex.sh --restart` | Gracefully stops any running ARTEX instance and starts fresh. |
| `./run-artex.sh --stop` | Cleanly stops any running ARTEX supervisor and backend process. |
| `nohup ./run-artex.sh > artex.log 2>&1 &` | Runs ARTEX persistently in the background. |
| `./run-artex.sh -addr :9000 -proxy 127.0.0.1:9001` | Runs ARTEX on custom Web UI and traffic-proxy ports. |

---

## 🤖 LLM Provider Configuration

You can configure your LLM either in **`.env`** (loaded automatically by `./run-artex.sh`) or directly inside the Web UI (**LLM Configuration → + New → Set active**).

> 💡 **Important for OpenAI-compatible gateways (NVIDIA NIM, Ollama Cloud, OpenRouter, LiteLLM):** Always select **`OpenAI (Chat Completions)`** (`ARTEX_LLM_PROVIDER=openai`) rather than `OpenAI (Responses API)`.

| Provider | Format (`ARTEX_LLM_PROVIDER`) | Base URL (`ARTEX_LLM_BASE_URL`) | Example Model (`ARTEX_LLM_MODEL`) |
| :--- | :--- | :--- | :--- |
| 🟢 **NVIDIA NIM** (`build.nvidia.com`) | `openai` | `https://integrate.api.nvidia.com/v1` | `minimaxai/minimax-m3.1-flash` · `mistralai/mistral-large-4-1t-a52b` |
| 🔵 **OpenAI** | `openai` | `https://api.openai.com/v1` | `gpt-4o` |
| 🟠 **Anthropic** | `anthropic` | `https://api.anthropic.com` | `claude-sonnet-4-6` |
| 🦙 **Ollama Cloud** (`ollama.com`) | `openai` | `https://ollama.com/v1` | `deepseek-v4.1-flash` · `kimi-k3.1-pro` *(requires credits)* |

See [`.env.example`](.env.example) for ready-to-copy environment variable blocks. Never commit `.env` or `config.json`—both are protected by [`.gitignore`](.gitignore).

---

## 🧩 Included Modular Skills (64 Folders)

Each tool has its own dedicated folder under [`skills/`](skills/) so ARTEX agents load only the exact skill needed without bloating context windows. You can enable/disable skills individually per agent under **System → Skills** or **System → Agents**.

| Category | Count | Included Skill Folders |
| :--- | :---: | :--- |
| 🛠️ **Built-in Platform Skills** | `3` | `api-recon` · `playwright-cli` · `scopesentry` |
| 🌐 **Recon, DNS & TLS** | `5` | `subfinder` · `amass` · `dnsx` · `puredns` · `tlsx` |
| 🛰️ **OSINT, ASN & Visual Recon** | `6` | `asnmap` · `cdncheck` · `gowitness` · `uncover` · `shodan` · `theharvester` |
| 🔌 **Port & Service Discovery** | `3` | `nmap` · `naabu` · `rustscan` |
| 🕷️ **HTTP Probing & Crawling** | `5` | `httpx` · `katana` · `gau` · `wafw00f` · `whatweb` |
| 📂 **Directory, API & Parameters** | `5` | `ffuf` · `feroxbuster` · `kiterunner` · `arjun` · `paramspider` |
| 🛡️ **Web, API, Auth, TLS, CVE & Traffic** | `12` | `nuclei` · `nikto` · `wpscan` · `testssl` · `sslyze` · `jwt-tool` · `graphql-cop` · `interactsh` · `dalfox` · `tshark` · `mitmproxy` · `cvemap` |
| 🔐 **Secrets, SAST, IaC & SBOM** | `9` | `gitleaks` · `trufflehog` · `trivy` · `semgrep` · `grype` · `osv-scanner` · `bandit` · `checkov` · `hadolint` |
| ☁️ **Multi-Cloud Posture** | `3` | `cloudlist` · `aws-audit` · `gcloud-audit` |
| 📱 **Mobile (APK), Firmware & Metadata** | `4` | `jadx` · `apktool` · `binwalk` · `exiftool` |
| 🔍 **Binary, YARA, Forensics & Host** | `4` | `radare2` · `yara` · `volatility` · `lynis` |
| 🏢 **Internal Network & AD Audit** | `4` | `netexec` · `enum4linux-ng` · `certipy` · `impacket` |
| 🔬 **Reverse Engineering** | `1` | `reverse-engineer-anything` *(powered by [morluto/rea](https://github.com/morluto/rea) — install CLI with `npm install -g rea-agents`)* |

<details>
<summary><b>📋 Expand detailed tool-by-tool breakdown (all 64 skills)</b></summary>

- **Built-in (3):** `api-recon` (static/runtime JS API discovery), `playwright-cli` (browser automation), `scopesentry` (ScopeSentry MCP asset sync)
- **Recon & DNS (5):** `subfinder`, `amass`, `dnsx`, `puredns` (`massdns` + `alterx`), `tlsx`
- **OSINT, ASN & Visual Recon (6):** `asnmap`, `cdncheck`, `gowitness`, `uncover`, `shodan`, `theharvester`
- **Ports & Services (3):** `nmap`, `naabu`, `rustscan`
- **HTTP & Crawling (5):** `httpx`, `katana`, `gau` (`waybackurls` + `uro`), `wafw00f`, `whatweb`
- **Content & API (5):** `ffuf`, `feroxbuster`, `kiterunner` (`kr`), `arjun`, `paramspider`
- **Web, API, TLS, CVE & Traffic (12):** `nuclei`, `nikto`, `wpscan`, `testssl`, `sslyze`, `jwt-tool`, `graphql-cop`, `interactsh`, `dalfox`, `tshark`, `mitmproxy`, `cvemap`
- **Secrets, SAST, IaC & SBOM (9):** `gitleaks`, `trufflehog`, `trivy`, `semgrep`, `grype` (`syft`), `osv-scanner`, `bandit`, `checkov`, `hadolint`
- **Multi-Cloud Posture (3):** `cloudlist`, `aws-audit`, `gcloud-audit`
- **Mobile, Firmware & Metadata (4):** `jadx`, `apktool`, `binwalk`, `exiftool`
- **Binary, Forensics & Host Hardening (4):** `radare2`, `yara`, `volatility`, `lynis`
- **Internal & Active Directory (4):** `netexec` (`nxc`), `enum4linux-ng`, `certipy`, `impacket`
- **Reverse Engineering (1):** `reverse-engineer-anything` (`rea` CLI / MCP — native binaries, Electron/JS, Android APKs, .NET, firmware)

</details>

---

## 🏗️ Architecture Overview

```mermaid
flowchart LR
  subgraph LOCAL["💻 Local Workspace (ARTEX_LINUX)"]
    SETUP["setup.sh<br/>SHA256 Bootstrap"] -.-> BIN
    ENV[".env (chmod 600)<br/>LLM Keys & Config"] --> RUN["run-artex.sh<br/>PATH + Env Loader"]
    RUN --> SUP["start.sh<br/>Supervisor Loop"]
    SUP --> BIN["artex (Go + Next.js)<br/>:8787 UI/API · :8788 Proxy"]
    CFG["config.json (chmod 600)"] --> BIN
    SKILLS["skills/ (64 Folders)"] --> BIN
  end

  subgraph INFRA["🗄️ Data & External Services"]
    PG[("PostgreSQL 16<br/>127.0.0.1:5433")]
    LLM["LLM API Gateway<br/>NVIDIA NIM / OpenAI / Anthropic"]
  end

  BIN <--> PG
  BIN <--> LLM
```

### 🔄 Dual-Graph Exploration Loop

```mermaid
flowchart LR
  subgraph EG["Exploration Graph (Per Task)"]
    G["🎯 Goal"] -->|spawns| I["🧭 Intent"]
    I -->|yields| F["📌 Fact"]
    F -->|derived_from| I2["🧭 Next Intent"]
    I2 -->|proves| FD["🚨 Finding"]
  end
  subgraph AG["Asset Graph (Global Truth)"]
    RD["Root Domain"] --> SD["Subdomain"] --> SV["Service"] --> EP["Endpoint"]
  end
  I -. anchor .-> SD
  F -. anchor .-> SV
  FD -. anchor .-> EP
```

---

## 📁 Repository Structure

```text
ARTEX_LINUX/
├── assets/
│   └── banner.svg          # Hero README banner
├── skills/                 # 64 complete per-tool folders (SKILL.md + reference.md + scripts/)
├── setup.sh                # One-command Linux bootstrap (amd64/arm64 + SHA256 verify)
├── run-artex.sh            # PATH-hardened launcher loading .env -> start.sh
├── start.sh                # Official supervisor script (handles self-update exit 75)
├── docker-compose.yml      # Dedicated PostgreSQL 16 service (127.0.0.1:5433)
├── config.example.json     # Database & skill_dir template (copy to config.json)
├── .env.example            # Safe LLM & DB password template (copy to .env)
├── .gitignore              # Blocks secrets (.env, config.json, jwt.key), data/, binaries
├── QUICKSTART.md           # Concise clone-and-run reference
└── README.md               # Project overview & documentation
```

---

## 🔧 Operations & Maintenance

- **Check health:** `curl --noproxy '*' http://127.0.0.1:8787/api/health` → `{"ok":true}`
- **Tail logs:** `tail -f artex.log`
- **Restart cleanly:** `./run-artex.sh --restart`
- **Stop running server:** `./run-artex.sh --stop`
- **Start/stop PostgreSQL:** `docker compose up -d` / `docker compose stop`
- **One-click upgrade:** Open **System → Settings → Version & Update** in the Web UI (supported automatically because `./run-artex.sh` delegates to `./start.sh`).
- **Backup & Restore:** Available inside **System → Settings → Backup & Migration** (`artex-backup-*.tar.zst`).

---

## 🤝 Contributors

Thanks to everyone helping improve **ARTEX LINUX** and its modular skill ecosystem! Want to add a new per-tool skill (`skills/<tool>/SKILL.md`) or improve `setup.sh`? Pull requests and issues are welcome.

<div align="center">

<table>
  <tr>
    <td align="center">
      <a href="https://github.com/willygailo">
        <img src="https://avatars.githubusercontent.com/u/187465154?v=4&s=100" width="90px;" alt="willygailo" /><br />
        <sub><b>@willygailo</b></sub>
      </a><br />
      <sub>Maintainer · ARTEX Linux</sub>
    </td>
    <td align="center">
      <a href="https://github.com/RuoJi6/ARTEX">
        <img src="https://github.com/RuoJi6.png?size=100" width="90px;" alt="RuoJi6" /><br />
        <sub><b>@RuoJi6</b></sub>
      </a><br />
      <sub>Upstream ARTEX</sub>
    </td>
    <td align="center">
      <a href="https://github.com/morluto/rea">
        <img src="https://github.com/morluto.png?size=100" width="90px;" alt="morluto" /><br />
        <sub><b>@morluto</b></sub>
      </a><br />
      <sub>REA Skill</sub>
    </td>
  </tr>
</table>

[![View All Contributors](https://img.shields.io/badge/View_Contributor_Graph-GitHub-8B5CF6?style=for-the-badge&logo=github)](https://github.com/willygailo/ARTEX_LINUX/graphs/contributors)

</div>

---

## ⚖️ Authorized Use & License

> [!WARNING]
> **Authorized Use Only:** This workspace and its skills are intended **strictly for authorized security assessments, educational research, defensive hardening, and isolated local lab testing**. Never run automated scanners or security tools against systems, networks, or applications without explicit written authorization. You are solely responsible for complying with all applicable laws and regulations.

- **Upstream Project:** [RuoJi6/ARTEX](https://github.com/RuoJi6/ARTEX) (forked from [Autumn-27/ARTEX](https://github.com/Autumn-27/ARTEX), maintained by [ChainReactors](https://www.chainreactors.ai)) — licensed under **GNU Affero General Public License v3.0 (AGPL-3.0)**.
- **Reverse Engineering Skill:** [`skills/reverse-engineer-anything`](skills/reverse-engineer-anything) is sourced from [morluto/rea](https://github.com/morluto/rea) under the **MIT License**.
