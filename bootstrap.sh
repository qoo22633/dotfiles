#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# dotfiles bootstrap.sh
#
# まっさらな Mac からの初期セットアップ。
# Homebrew / Determinate Nix の導入、初回 nix-darwin 向けの /etc 退避、
# 端末ローカル設定の確認、nix-switch、MISE_ENV 付きの mise install、
# rexdiff・Claude Code の導入までを冪等に実行する。
#
# 使い方:
#   ./bootstrap.sh <host>
#   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/qoo22633/dotfiles/main/bootstrap.sh)" -- <host>
#   host: private-macbook | work-macbook | private-macmini
#
# curl から直接実行した場合は、Homebrew と Xcode Command Line Tools（git を含む）を
# 導入し、~/ghq/github.com/qoo22633/dotfiles に clone してから clone 側の bootstrap.sh を実行する。
# ============================================================

log()  { echo "[bootstrap] $*"; }
warn() { echo "[bootstrap] Warning: $*" >&2; }

ensure_homebrew() {
  # GUI アプリの Cask 管理に nix-darwin が利用する。初回は Xcode Command Line Tools も入る
  if ! command -v brew >/dev/null 2>&1 && [[ ! -x /opt/homebrew/bin/brew ]]; then
    log "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  fi
  if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  fi
}

HOST="${1:-}"
LOCAL_DIR="${DOTFILES_LOCAL_DIR:-$HOME/.config/dotfiles-local}"

case "$HOST" in
  private-macbook|private-macmini)
    MISE_ENV_VALUE="private"
    ;;
  work-macbook)
    MISE_ENV_VALUE="work"
    ;;
  *)
    echo "Usage: ./bootstrap.sh <private-macbook|work-macbook|private-macmini>" >&2
    exit 1
    ;;
esac

# curl 経由で実行された場合はリポジトリ内にいないため、clone してからやり直す
SCRIPT_PATH="${BASH_SOURCE[0]:-}"
if [[ -z "$SCRIPT_PATH" || ! -f "$(dirname "$SCRIPT_PATH")/flake.nix" ]]; then
  REPO_URL="${DOTFILES_REPO_URL:-https://github.com/qoo22633/dotfiles.git}"
  # nix/modules/home/dotfiles.nix の dotfilesDir 既定値（ghq 配置）に合わせる
  CLONE_DIR="${DOTFILES_CLONE_DIR:-$HOME/ghq/github.com/qoo22633/dotfiles}"
  ensure_homebrew
  if ! command -v git >/dev/null 2>&1; then
    echo "[bootstrap] Error: git not found. Install Xcode Command Line Tools first." >&2
    exit 1
  fi
  if [[ ! -d "$CLONE_DIR/.git" ]]; then
    log "Cloning $REPO_URL -> $CLONE_DIR"
    mkdir -p "$(dirname "$CLONE_DIR")"
    git clone "$REPO_URL" "$CLONE_DIR"
  fi
  # 呼び出し元のディレクトリの mise 設定に引っ張られないよう、checkout 内で実行する
  cd "$CLONE_DIR"
  exec "$CLONE_DIR/bootstrap.sh" "$HOST"
fi

DOTFILES_DIR="$(cd "$(dirname "$SCRIPT_PATH")" && pwd)"
# 呼び出し元のプロジェクトの mise 設定で dotfiles のツール版が上書きされないようにする
cd "$DOTFILES_DIR"

# 1. Homebrew（GUI アプリの Cask 管理に nix-darwin が利用）
ensure_homebrew

# 2. Determinate Nix
if ! command -v nix >/dev/null 2>&1 && [[ ! -x /nix/var/nix/profiles/default/bin/nix ]]; then
  log "Installing Determinate Nix..."
  curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install
fi

# 3. 初回 nix-darwin 適用前に Determinate Nix が生成した /etc/* を安全に退避
if ! command -v darwin-rebuild >/dev/null 2>&1 && [[ ! -x /run/current-system/sw/bin/darwin-rebuild ]]; then
  for etc_file in /etc/bashrc /etc/zshenv /etc/zshrc; do
    if [[ -f "$etc_file" && ! -L "$etc_file" && ! -e "${etc_file}.before-nix-darwin" ]]; then
      log "Backing up ${etc_file} -> ${etc_file}.before-nix-darwin"
      sudo mv "$etc_file" "${etc_file}.before-nix-darwin"
    fi
  done
fi

# 4. 端末ローカル設定（~/.config/dotfiles-local/flake.nix）の確認・準備
if [[ ! -f "$LOCAL_DIR/flake.nix" ]]; then
  sibling_local="$(dirname "$DOTFILES_DIR")/dotfiles-local/$HOST"
  if [[ -f "$sibling_local/flake.nix" && ! -e "$LOCAL_DIR" ]]; then
    mkdir -p "$(dirname "$LOCAL_DIR")"
    ln -s "$sibling_local" "$LOCAL_DIR"
    log "Linked local overrides: $LOCAL_DIR -> $sibling_local"
  else
    "$DOTFILES_DIR/scripts/nix-switch.sh" init-local
    cat <<EOF

[bootstrap] Local override file was created at: $LOCAL_DIR/flake.nix
[bootstrap] Edit it now (set gitEmail and machine-specific overrides), or replace
[bootstrap] $LOCAL_DIR with a symlink to your private dotfiles-local/<host> repo.
[bootstrap] After editing, return here and press Enter to continue.
EOF
    if [[ -t 0 ]]; then
      read -r -p "[bootstrap] Press Enter to continue (Ctrl-C to abort): " _
    else
      echo "[bootstrap] Non-interactive run: edit the file, then re-run: ./bootstrap.sh $HOST"
      exit 0
    fi
  fi
fi

# 5. nix-darwin + home-manager 適用（macOS 設定・GUI Cask・安定 CLI・dotfiles 配置）
log "Applying nix-darwin + home-manager for '$HOST'..."
"$DOTFILES_DIR/scripts/nix-switch.sh" "$HOST"

# 6. mise による言語ランタイム・最新 AI CLI の導入（MISE_ENV を明示）
USER_BIN="/etc/profiles/per-user/$(id -un)/bin"
export PATH="$HOME/.local/share/mise/shims:$HOME/.local/bin:$USER_BIN:/run/current-system/sw/bin:$PATH"
export MISE_ENV="$MISE_ENV_VALUE"

if command -v mise >/dev/null 2>&1; then
  log "Running 'mise install' (MISE_ENV=$MISE_ENV)..."
  mise install
  mise reshim
else
  warn "mise not found on PATH. Open a new terminal and run 'mise install'."
fi

# 7. rexdiff の Rex トグルアクションを配置（冪等）
if command -v rexdiff >/dev/null 2>&1; then
  log "Configuring rexdiff for Rex..."
  rexdiff install
fi

# 8. Pi パッケージとデフォルトモデル初期設定の同期（個人端末のみ・冪等）
if [[ "$MISE_ENV_VALUE" == "private" ]] && command -v pi >/dev/null 2>&1; then
  log "Syncing Pi packages and defaults..."
  "$DOTFILES_DIR/scripts/pi-sync.sh"
fi

# 9. Claude Code 本体（ネイティブインストーラー）
if ! command -v claude >/dev/null 2>&1 && [[ ! -x "$HOME/.local/bin/claude" ]]; then
  log "Installing Claude Code (native)..."
  curl -fsSL https://claude.ai/install.sh | bash
fi

cat <<'EOF'

[bootstrap] Setup complete!
Next steps:
  1. Open a new terminal to load the updated shell environment.
  2. Sync Neovim plugins: nvim -c 'Lazy restore'
  3. (Private only) For Pi, run 'pi' and execute '/login' to authenticate.
  4. (Optional) If using Mac App Store apps (masApps), sign in to the App Store and re-run nix-switch.
  5. (Optional) For rexweb, follow migrations/2026-12-09-install-rexweb.md.
EOF
