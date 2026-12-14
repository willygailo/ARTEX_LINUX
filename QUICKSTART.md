<div align="center">

<img src="assets/banner.svg" alt="ARTEX LINUX — Quick Start Guide" width="100%" />

<br />
<br />

# 🚀 ARTEX Linux — Step-by-Step Quick Start

[![Back to README](https://img.shields.io/badge/📖_Main-README-06B6D4?style=for-the-badge)](README.md)
[![Skills](https://img.shields.io/badge/🧩_Skills-64_Modular_Tools-10B981?style=for-the-badge)](README.md#-included-modular-skills-64-folders)
[![Platform](https://img.shields.io/badge/🐧_Linux-amd64_%7C_arm64-3B82F6?style=for-the-badge)](#step-1--clone-the-repository)

**Follow these 6 simple steps to go from a fresh `git clone` to a fully working ARTEX AI workspace on Linux / Kali.**

[📋 Prerequisites](#-prerequisites) ·
[1️⃣ Clone](#step-1--clone-the-repository) ·
[2️⃣ Setup](#step-2--run-automatic-setup) ·
[3️⃣ API Key](#step-3--add-your-llm-api-key) ·
[4️⃣ Run](#step-4--start-artex) ·
[5️⃣ Web UI](#step-5--first-time-web-ui-setup) ·
[6️⃣ Verify](#step-6--verify--daily-commands) ·
[🛠️ Troubleshooting](#️-common-troubleshooting)

</div>

---

## 📋 Prerequisites

Make sure you have the following on your Linux machine (`x86_64` or `arm64`):

- [x] **Git**, **curl**, **unzip**, and **Python 3**
- [x] **Docker** *(recommended — automatically runs PostgreSQL 16)* **or** a local PostgreSQL 15+ server
- [x] An **LLM API Key** from any supported provider:
  - 🟢 **NVIDIA NIM** — https://build.nvidia.com/settings/api-keys *(great OpenAI-compatible option)*
  - 🔵 **OpenAI** — https://platform.openai.com/api-keys
  - 🟠 **Anthropic** — https://console.anthropic.com/
  - 🦙 **Ollama Cloud** — https://ollama.com/settings/keys *(requires account credits)*

> 💡 **Quick check** — run this to verify prerequisites before starting:
> ```bash
> git --version && curl --version | head -n1 && unzip -v | head -n1 && python3 --version && docker --version
> ```

---

## Step 1 — Clone the Repository

Open your terminal and clone the repository:

```bash
git clone https://github.com/willygailo/ARTEX_LINUX.git
cd ARTEX_LINUX
```

> 📦 The repo stays ultra-lightweight (`~340 KB`) because compiled binaries, databases, and personal API keys are excluded via [`.gitignore`](.gitignore).

---

## Step 2 — Run Automatic Setup

Run the bootstrap script:

```bash
./setup.sh
```

### What `./setup.sh` does for you automatically:
| Step | Action |
| :---: | :--- |
| 1️⃣ | Detects your CPU (`linux-amd64` or `linux-arm64`) and downloads the latest official `RuoJi6/ARTEX` binary. |
| 2️⃣ | Verifies the binary checksum against official `SHA256SUMS` and keeps all **64 skills** in `skills/` intact. |
| 3️⃣ | Generates a strong random PostgreSQL password and creates private local `.env` and `config.json` files (`chmod 600`). |
| 4️⃣ | Starts a dedicated **PostgreSQL 16** container (`artex-postgres`) bound safely to `127.0.0.1:5433`. |

<details>
<summary><b>⚡ Optional: Install Extra CLI Tools (semgrep, grype, jwt_tool, graphql-cop, bandit, checkov, osv-scanner, hadolint, rea)</b></summary>

If you want all optional user-space tools used by the modular skills:

```bash
# Installs semgrep, grype, jwt_tool, graphql-cop, bandit, checkov, osv-scanner, hadolint into ~/.local/bin (requires uv)
./setup.sh --install-tools

# Installs the REA CLI for the reverse-engineer-anything skill (requires Node.js / npm)
npm install -g rea-agents
```

</details>

---

## Step 3 — Add Your LLM API Key

Open the newly created `.env` file in your editor:

```bash
nano .env
```

Replace the placeholder key with your real API key (example using **NVIDIA NIM**):

```dotenv
ARTEX_LLM_PROVIDER=openai
ARTEX_LLM_BASE_URL=https://integrate.api.nvidia.com/v1
ARTEX_LLM_MODEL=minimaxai/minimax-m3.1-flash
OPENAI_API_KEY=nvapi-YOUR_REAL_KEY_HERE
```

Save and exit (`Ctrl+O`, `Enter`, `Ctrl+X`).

> [!TIP]
> **Prefer configuring models in the browser?** You can skip editing `.env` and add one or more LLM profiles directly in the Web UI during **Step 5**!

> [!CAUTION]
> **Keep `.env` and `config.json` private:** Never share or commit them. They are automatically ignored by `.gitignore` and locked to `chmod 600`.

---

## Step 4 — Start ARTEX

Launch ARTEX using `./run-artex.sh` (it loads `.env`, adds `~/go/bin` & `~/.local/bin` to `PATH`, and delegates to the `start.sh` supervisor):

### Option A — Run in Foreground *(recommended for your first launch)*
```bash
./run-artex.sh
```
Press `Ctrl+C` anytime to stop cleanly. *(If ARTEX is already running on `:8787`, `run-artex.sh` detects it automatically instead of crash-looping.)*

### Option B — Restart or Stop an Existing Instance
```bash
./run-artex.sh --restart   # Gracefully stop & start fresh
./run-artex.sh --stop      # Cleanly stop any running instance
```

### Option C — Run in Background *(keeps running after closing terminal)*
```bash
nohup ./run-artex.sh > artex.log 2>&1 &
```

### Option D — Use Custom Ports *(optional)*
```bash
./run-artex.sh -addr :9000 -proxy 127.0.0.1:9001
```

---

## Step 5 — First-Time Web UI Setup

1. 🌐 Open **http://localhost:8787** in your browser.
2. 🔐 You will be redirected to **`/setup`** — create your **admin password** and log in.
3. 🤖 Open **LLM Configuration** (left sidebar) → click **`+ New`** to add or verify your model profile:

| Field | Example (NVIDIA NIM) | Example (OpenAI) |
| :--- | :--- | :--- |
| **Name** | `NVIDIA NIM` | `OpenAI` |
| **Format** | **`OpenAI (Chat Completions)`** ⚠️ | **`OpenAI (Chat Completions)`** |
| **Model** | `minimaxai/minimax-m3.1-flash` *(or `mistralai/mistral-large-4-1t-a52b`)* | `gpt-4o` |
| **Base URL** | `https://integrate.api.nvidia.com/v1` | `https://api.openai.com/v1` |
| **API Key** | Your `nvapi-...` key | Your `sk-...` key |
| **Streaming** | **On** | **On** |

4. ⚡ Click **Test connection** → **`+ New`** → then click **Set active** on the profile card.
5. 🧩 Go to **System → Skills** to inspect all **64 modular per-tool skills** and toggle which skills each agent can use under **System → Agents**.

---

## Step 6 — Verify & Daily Commands

Use these handy commands anytime to check status, view logs, or stop/restart services:

| Task | Command |
| :--- | :--- |
| ❤️ **Health Check** | `curl --noproxy '*' http://127.0.0.1:8787/api/health` *(expects `{"ok":true}`)* |
| 📜 **Watch Live Logs** | `tail -f artex.log` |
| 🔁 **Restart ARTEX Cleanly** | `./run-artex.sh --restart` |
| 🛑 **Stop Running ARTEX** | `./run-artex.sh --stop` |
| 🐘 **Check PostgreSQL Status** | `docker exec artex-postgres pg_isready -U artex -d artex` |
| ▶️ **Start / Stop PostgreSQL** | `docker compose up -d` / `docker compose stop` |
| 🔄 **Update ARTEX Binary** | Click **System → Settings → Version & Update** in the Web UI *(or re-run `./setup.sh --binary-only`)* |

---

## 🛠️ Common Troubleshooting

<details>
<summary><b>❌ <code>Port :8787 is already in use</code> or <code>bind: address already in use</code></b></summary>

Another ARTEX instance is already running on `:8787` / `:8788`. Use the built-in `--restart` or `--stop` flags:
```bash
./run-artex.sh --restart   # Gracefully stop old instance & start fresh
# or
./run-artex.sh --stop      # Stop running instance
```
Or launch a second instance on different ports: `./run-artex.sh -addr :9000 -proxy 127.0.0.1:9001`.

</details>

<details>
<summary><b>❌ <code>Test connection</code> fails on NVIDIA NIM or Ollama Cloud</b></summary>

1. Make sure **Format** is set to **`OpenAI (Chat Completions)`** — **not** `OpenAI (Responses API)`.
2. Verify **Base URL** includes `/v1` (e.g., `https://integrate.api.nvidia.com/v1` or `https://ollama.com/v1`).
3. If you see **`HTTP 402`** on Ollama Cloud, your account needs usage credits or a plan at `https://ollama.com/plans`.
4. If a model returns **`HTTP 503 Overloaded`** (e.g., high queue load on NVIDIA NIM), switch to another fast tool-capable model such as `minimaxai/minimax-m3.1-flash` or `mistralai/mistral-large-4-1t-a52b`.

</details>

<details>
<summary><b>❌ <code>Exec format error</code> when running <code>./artex</code></b></summary>

The binary doesn't match your Linux CPU architecture (`x86_64` vs `arm64`). Remove it and re-run `./setup.sh --binary-only` to download the verified native binary for your CPU:
```bash
rm -f ./artex
./setup.sh --binary-only
```

</details>

<details>
<summary><b>❌ <code>permission denied</code> when Docker runs inside <code>./setup.sh</code></b></summary>

Add your user to the `docker` group and re-login (or run `newgrp docker`):
```bash
sudo usermod -aG docker "$USER"
newgrp docker
./setup.sh
```

</details>

---

> [!WARNING]
> **Authorized Use Only:** Use ARTEX and its 64 modular skills strictly for authorized security assessments, defensive hardening, educational research, and isolated local labs. See [`README.md`](README.md#️-authorized-use--license) for full license terms (`AGPL-3.0` / `MIT`).
