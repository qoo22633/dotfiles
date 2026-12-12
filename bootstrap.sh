#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# dotfiles bootstrap.sh
#
# 新規 Mac の初期セットアップ。
# Homebrew / Determinate Nix を確認し、nix-darwin + home-manager の適用と
# mise による言語ランタイム・AI CLI のインストールを順に実行する。
# 何度実行しても安全。
#
# 使い方:
#   ./bootstrap.sh <host>
#   host: private-macbook | work-macbook | private-macmini
# ============================================================

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOST="${1:-}"

if [[ -z "$HOST" ]]; then
  echo "Usage: ./bootstrap.sh <private-macbook|work-macbook|private-macmini>" >&2
  exit 1
fi

# 1. Homebrew（GUI アプリの Cask 管理に nix-darwin が利用）
if ! command -v brew >/dev/null 2>&1 && [[ ! -x /opt/homebrew/bin/brew ]]; then
  echo "[bootstrap] Homebrew not found. Install Homebrew first:" >&2
  echo '  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"' >&2
  exit 1
fi

# 2. Determinate Nix
if ! command -v nix >/dev/null 2>&1 && [[ ! -x /nix/var/nix/profiles/default/bin/nix ]]; then
  echo "[bootstrap] Nix not found. Installing Determinate Nix..."
  curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install
fi

# 3. 端末ローカル設定（~/.config/dotfiles-local/flake.nix）
"$DOTFILES_DIR/scripts/nix-switch.sh" init-local
echo "[bootstrap] Make sure ~/.config/dotfiles-local/flake.nix has the right username and gitEmail."

# 4. nix-darwin + home-manager 適用（macOS 設定・GUI Cask・安定 CLI・dotfiles 配置）
"$DOTFILES_DIR/scripts/nix-switch.sh" "$HOST"

# 5. mise による言語ランタイム・最新 AI CLI の導入
export PATH="/etc/profiles/per-user/$(id -un)/bin:/run/current-system/sw/bin:$PATH"
if command -v mise >/dev/null 2>&1; then
  mise install
else
  echo "[bootstrap] Open a new terminal and run 'mise install'."
fi

echo "[bootstrap] Done! Open a new terminal to load the updated environment."
