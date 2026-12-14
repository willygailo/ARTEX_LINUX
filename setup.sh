#!/usr/bin/env bash
# ARTEX_LINUX turnkey bootstrap script for fresh clones (Linux amd64 / arm64).
# Usage:
#   ./setup.sh                  # Download verified artex binary, generate config.json/.env, start Postgres
#   ./setup.sh --binary-only    # Only download & SHA256-verify the Linux artex binary
#   ./setup.sh --install-tools  # Also install optional user-space CLI tools (semgrep, grype, jwt_tool, graphql-cop, bandit, checkov, osv-scanner, hadolint)
set -euo pipefail

cd "$(dirname "$0")"

BINARY_ONLY=0
INSTALL_TOOLS=0
for arg in "$@"; do
  case "$arg" in
    --binary-only)   BINARY_ONLY=1 ;;
    --install-tools) INSTALL_TOOLS=1 ;;
    -h|--help)
      sed -n '2,6p' "$0"
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

detect_arch() {
  case "$(uname -m)" in
    x86_64|amd64)  echo "amd64" ;;
    aarch64|arm64) echo "arm64" ;;
    *)
      echo "Unsupported architecture: $(uname -m)" >&2
      exit 1
      ;;
  esac
}

download_artex_binary() {
  if [ -x ./artex ] && file ./artex 2>/dev/null | grep -q 'ELF'; then
    echo "[setup] Native Linux ./artex binary already exists — skipping download."
    return 0
  fi

  for cmd in curl unzip sha256sum python3; do
    command -v "$cmd" >/dev/null 2>&1 || { echo "Missing required command: $cmd" >&2; exit 1; }
  done

  local arch tag zip_name zip_url sums_url tmpdir
  arch="$(detect_arch)"
  echo "[setup] Detecting latest official RuoJi6/ARTEX release for linux-${arch}..."

  read -r tag zip_name zip_url sums_url < <(
    curl -fsSL https://api.github.com/repos/RuoJi6/ARTEX/releases/latest | python3 -c '
import json, sys
arch = sys.argv[1]
d = json.load(sys.stdin)
tag = d.get("tag_name", "")
assets = {a["name"]: a["browser_download_url"] for a in d.get("assets", [])}
zname = next((n for n in assets if n.endswith(f"-linux-{arch}.zip")), "")
if not tag or not zname or "SHA256SUMS" not in assets:
    sys.exit("Could not locate Linux release zip or SHA256SUMS in latest release.")
print(tag, zname, assets[zname], assets["SHA256SUMS"])
' "$arch"
  )

  tmpdir="$(mktemp -d)"
  trap 'rm -rf "$tmpdir"' RETURN

  echo "[setup] Downloading ${zip_name} (${tag}) and SHA256SUMS..."
  curl -fsSL "$zip_url" -o "${tmpdir}/${zip_name}"
  curl -fsSL "$sums_url" -o "${tmpdir}/SHA256SUMS"

  echo "[setup] Verifying SHA256 checksum..."
  (cd "$tmpdir" && sha256sum --ignore-missing --check SHA256SUMS)

  echo "[setup] Extracting artex binary (preserving repo skills/ and scripts)..."
  unzip -q "${tmpdir}/${zip_name}" "*/artex" -d "$tmpdir"
  mv "${tmpdir}"/*/artex ./artex
  chmod +x ./artex ./start.sh ./run-artex.sh
  echo "[setup] Installed ./artex (${tag}, linux-${arch})."
}

setup_configs() {
  local pg_pass=""
  if [ ! -f ./.env ]; then
    pg_pass="$(openssl rand -hex 24 2>/dev/null || python3 -c 'import secrets; print(secrets.token_hex(24))')"
    umask 077
    sed "s/CHANGE_ME_STRONG_PASSWORD/${pg_pass}/" ./.env.example > ./.env
    chmod 600 ./.env
    echo "[setup] Created .env (chmod 600). Remember to set your API key in .env or in the ARTEX Web UI."
  else
    pg_pass="$(grep -E '^POSTGRES_PASSWORD=' ./.env | head -n1 | cut -d= -f2- || true)"
    echo "[setup] Existing .env found — keeping as-is."
  fi

  if [ ! -f ./config.json ]; then
    if [ -z "$pg_pass" ] || [ "$pg_pass" = "CHANGE_ME_STRONG_PASSWORD" ]; then
      pg_pass="$(openssl rand -hex 24 2>/dev/null || python3 -c 'import secrets; print(secrets.token_hex(24))')"
      if ! grep -q '^POSTGRES_PASSWORD=' ./.env 2>/dev/null; then
        printf '\nPOSTGRES_PASSWORD=%s\n' "$pg_pass" >> ./.env
      fi
    fi
    umask 077
    cat > ./config.json <<EOF
{
  "database": {
    "host": "127.0.0.1",
    "port": 5433,
    "user": "artex",
    "password": "${pg_pass}",
    "dbname": "artex",
    "sslmode": "disable"
  }
}
EOF
    chmod 600 ./config.json
    echo "[setup] Created config.json (chmod 600) pointing to PostgreSQL on 127.0.0.1:5433."
  else
    echo "[setup] Existing config.json found — keeping as-is."
  fi
}

start_postgres() {
  if command -v docker >/dev/null 2>&1; then
    echo "[setup] Starting PostgreSQL 16 container (127.0.0.1:5433)..."
    if docker compose version >/dev/null 2>&1; then
      docker compose up -d
    elif command -v docker-compose >/dev/null 2>&1; then
      docker-compose up -d
    else
      echo "[setup] Neither 'docker compose' nor 'docker-compose' found; start PostgreSQL manually." >&2
      return 0
    fi
    for _ in $(seq 1 30); do
      if docker exec artex-postgres pg_isready -U artex -d artex >/dev/null 2>&1; then
        echo "[setup] PostgreSQL is ready on 127.0.0.1:5433."
        return 0
      fi
      sleep 1
    done
    echo "[setup] Warning: PostgreSQL container did not report ready within 30s. Check 'docker logs artex-postgres'." >&2
  else
    echo "[setup] Docker not found — configure PostgreSQL locally and update config.json."
  fi
}

install_extra_tools() {
  mkdir -p "$HOME/.local/bin" "$HOME/.local/share"
  export PATH="$HOME/.local/bin:$PATH"
  command -v uv >/dev/null 2>&1 || { echo "[setup] Install 'uv' first (https://docs.astral.sh/uv/) to run --install-tools." >&2; exit 1; }

  echo "[setup] Installing semgrep..."
  uv tool install --upgrade semgrep

  echo "[setup] Installing grype..."
  curl -sSfL https://get.anchore.io/grype | sh -s -- -b "$HOME/.local/bin"

  echo "[setup] Installing jwt_tool..."
  if [ -d "$HOME/.local/share/jwt_tool/.git" ]; then
    git -C "$HOME/.local/share/jwt_tool" pull --ff-only
  else
    git clone --depth 1 https://github.com/ticarpi/jwt_tool.git "$HOME/.local/share/jwt_tool"
  fi
  uv venv --clear "$HOME/.local/share/jwt_tool/.venv"
  uv pip install --python "$HOME/.local/share/jwt_tool/.venv/bin/python" -r "$HOME/.local/share/jwt_tool/requirements.txt"
  cat > "$HOME/.local/bin/jwt_tool" <<'EOF'
#!/bin/sh
exec "$HOME/.local/share/jwt_tool/.venv/bin/python" "$HOME/.local/share/jwt_tool/jwt_tool.py" "$@"
EOF
  chmod +x "$HOME/.local/bin/jwt_tool"

  echo "[setup] Installing graphql-cop..."
  if [ -d "$HOME/.local/share/graphql-cop/.git" ]; then
    git -C "$HOME/.local/share/graphql-cop" pull --ff-only
  else
    git clone --depth 1 https://github.com/dolevf/graphql-cop.git "$HOME/.local/share/graphql-cop"
  fi
  uv venv --clear "$HOME/.local/share/graphql-cop/.venv"
  uv pip install --python "$HOME/.local/share/graphql-cop/.venv/bin/python" -r "$HOME/.local/share/graphql-cop/requirements.txt"
  cat > "$HOME/.local/bin/graphql-cop" <<'EOF'
#!/bin/sh
exec "$HOME/.local/share/graphql-cop/.venv/bin/python" "$HOME/.local/share/graphql-cop/graphql-cop.py" "$@"
EOF
  chmod +x "$HOME/.local/bin/graphql-cop"
  echo "[setup] Installing bandit & checkov..."
  uv tool install --upgrade bandit
  uv tool install --upgrade checkov

  local arch osv_asset hado_asset osv_url hado_url
  arch="$(detect_arch)"
  osv_asset="osv-scanner_linux_${arch}"
  if [ "$arch" = "amd64" ]; then
    hado_asset="hadolint-linux-x86_64"
  else
    hado_asset="hadolint-linux-arm64"
  fi

  echo "[setup] Installing osv-scanner..."
  osv_url="$(curl -fsSL https://api.github.com/repos/google/osv-scanner/releases/latest | python3 -c '
import json, sys
target = sys.argv[1]
for a in json.load(sys.stdin).get("assets", []):
    if a["name"] == target:
        print(a["browser_download_url"])
        break
' "$osv_asset")"
  if [ -n "$osv_url" ]; then
    curl -fsSL "$osv_url" -o "$HOME/.local/bin/osv-scanner"
    chmod +x "$HOME/.local/bin/osv-scanner"
  fi

  echo "[setup] Installing hadolint..."
  hado_url="$(curl -fsSL https://api.github.com/repos/hadolint/hadolint/releases/latest | python3 -c '
import json, sys
target = sys.argv[1].lower()
for a in json.load(sys.stdin).get("assets", []):
    if a["name"].lower() == target:
        print(a["browser_download_url"])
        break
' "$hado_asset")"
  if [ -n "$hado_url" ]; then
    curl -fsSL "$hado_url" -o "$HOME/.local/bin/hadolint"
    chmod +x "$HOME/.local/bin/hadolint"
  fi

  echo "[setup] Extra user-space tools installed into ~/.local/bin."
}

download_artex_binary

if [ "$BINARY_ONLY" -eq 1 ]; then
  exit 0
fi

setup_configs
start_postgres

if [ "$INSTALL_TOOLS" -eq 1 ]; then
  install_extra_tools
fi

cat <<'EOF'

Setup complete!
Next steps:
  1. Edit .env and set your LLM API key (or configure it later in the Web UI).
  2. Start ARTEX:
       ./run-artex.sh
  3. Open http://localhost:8787 to set your admin password (/setup).
EOF
