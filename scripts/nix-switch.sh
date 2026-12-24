#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# nix-darwin 適用・検証ラッパー
#
# public リポジトリに非公開値（社用ユーザー名・社用 email・固有設定等）を
# 含めないため、~/.config/dotfiles-local/flake.nix を検出して
# `--override-input local` で注入する（flake.lock は書き換えない）。
#
# 使い方:
#   ./scripts/nix-switch.sh init-local           # ローカル設定の雛形を作成
#   ./scripts/nix-switch.sh <host>               # darwin-rebuild switch（初回も自動対応）
#   ./scripts/nix-switch.sh build <host>         # OS へ適用せずビルドのみ検証
#   ./scripts/nix-switch.sh check                # 全ホストの評価チェック
#
# host: private-macbook | work-macbook | private-macmini
# ============================================================

SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
DOTFILES_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
LOCAL_DIR="${DOTFILES_LOCAL_DIR:-$HOME/.config/dotfiles-local}"
# path: 入力はシンボリックリンクを受け付けないため、private リポジトリ等へのリンクなら実体のパスに解決する
if [[ -d "$LOCAL_DIR" ]]; then
  LOCAL_DIR="$(cd -P "$LOCAL_DIR" && pwd)"
fi
LOCAL_FLAKE="$LOCAL_DIR/flake.nix"
EXAMPLE_FLAKE="$DOTFILES_DIR/nix/local-example/flake.nix"

# 非対話シェルや Nix インストール直後でもコマンドを見つけられるように PATH を補完する
for nix_bin_dir in "/run/current-system/sw/bin" "/nix/var/nix/profiles/default/bin"; do
  if [[ -d "$nix_bin_dir" ]] && [[ ":$PATH:" != *":$nix_bin_dir:"* ]]; then
    export PATH="$nix_bin_dir:$PATH"
  fi
done

VALID_HOSTS=("private-macbook" "work-macbook" "private-macmini")

usage() {
  cat <<'EOF'
Usage:
  ./scripts/nix-switch.sh init-local
  ./scripts/nix-switch.sh <host> [--allow-example]
  ./scripts/nix-switch.sh switch <host> [--allow-example]
  ./scripts/nix-switch.sh build <host> [--allow-example]
  ./scripts/nix-switch.sh check

Hosts:
  private-macbook
  work-macbook
  private-macmini
EOF
}

is_valid_host() {
  local target="$1"
  for h in "${VALID_HOSTS[@]}"; do
    [[ "$h" == "$target" ]] && return 0
  done
  return 1
}

init_local() {
  if [[ -f "$LOCAL_FLAKE" ]]; then
    echo "[nix-switch] Already exists: $LOCAL_FLAKE"
    return 0
  fi

  local current_user
  current_user="$(id -un)"
  mkdir -p "$LOCAL_DIR"
  # 実際の clone 先を dotfilesDir に書く（既定の ghq 配置以外でも nvim / mise のリンクが壊れないようにする）
  sed \
    -e "s/username = \"yudai\";/username = \"${current_user}\";/" \
    -e "s|# dotfilesDir = \"/Users/yudai/dotfiles\";|dotfilesDir = \"${DOTFILES_DIR}\";|" \
    "$EXAMPLE_FLAKE" > "$LOCAL_FLAKE"
  echo "[nix-switch] Created: $LOCAL_FLAKE (username = \"${current_user}\")"
  echo "[nix-switch] Edit this file to set gitEmail and machine-specific overrides."
}

NIX_BIN=""
require_nix() {
  NIX_BIN="$(command -v nix || true)"
  if [[ -z "$NIX_BIN" ]]; then
    echo "[nix-switch] Error: 'nix' command not found." >&2
    echo "[nix-switch] Install Determinate Nix first (see docs/nix.md)." >&2
    exit 1
  fi
}

ACTION=""
HOST=""
ALLOW_EXAMPLE=0

if [[ $# -eq 0 ]]; then
  usage
  exit 1
fi

case "$1" in
  -h|--help|help)
    usage
    exit 0
    ;;
  init-local)
    init_local
    exit 0
    ;;
  check)
    require_nix
    exec "$NIX_BIN" --extra-experimental-features "nix-command flakes" flake check "$DOTFILES_DIR"
    ;;
  switch|build)
    ACTION="$1"
    shift
    ;;
  *)
    ACTION="switch"
    ;;
esac

if [[ $# -eq 0 ]]; then
  echo "[nix-switch] Error: host is required." >&2
  usage
  exit 1
fi

HOST="$1"
shift

while [[ $# -gt 0 ]]; do
  case "$1" in
    --allow-example)
      ALLOW_EXAMPLE=1
      shift
      ;;
    *)
      echo "[nix-switch] Unknown argument: $1" >&2
      usage
      exit 1
      ;;
  esac
done

if ! is_valid_host "$HOST"; then
  echo "[nix-switch] Error: unknown host '$HOST'." >&2
  usage
  exit 1
fi

require_nix

# Flakes は git に追跡されているファイルのみ評価するため、未追跡ファイルを事前警告する
if command -v git >/dev/null 2>&1 && git -C "$DOTFILES_DIR" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  untracked="$(git -C "$DOTFILES_DIR" ls-files --others --exclude-standard -- flake.nix nix/)"
  if [[ -n "$untracked" ]]; then
    echo "[nix-switch] Warning: untracked Nix files detected (Flakes ignores untracked files):" >&2
    echo "$untracked" | sed 's/^/  /' >&2
    echo "[nix-switch] Run 'git add flake.nix nix/' if evaluation fails." >&2
  fi
fi

OVERRIDE_ARGS=()
if [[ -f "$LOCAL_FLAKE" ]]; then
  OVERRIDE_ARGS=(--override-input local "path:$LOCAL_DIR")
  echo "[nix-switch] Using local overrides: $LOCAL_FLAKE"
elif [[ "$ALLOW_EXAMPLE" -eq 1 ]]; then
  echo "[nix-switch] Using example local config (--allow-example)"
else
  echo "[nix-switch] Error: local config not found: $LOCAL_FLAKE" >&2
  echo "[nix-switch] Run the following command first to create it:" >&2
  echo "  ./scripts/nix-switch.sh init-local" >&2
  exit 1
fi

FLAKE_REF="${DOTFILES_DIR}#${HOST}"
DARWIN_REBUILD_BIN="$(command -v darwin-rebuild || true)"

if [[ "$ACTION" == "build" ]]; then
  if [[ -n "$DARWIN_REBUILD_BIN" ]]; then
    exec "$DARWIN_REBUILD_BIN" build --flake "$FLAKE_REF" ${OVERRIDE_ARGS[@]+"${OVERRIDE_ARGS[@]}"}
  else
    exec "$NIX_BIN" --extra-experimental-features "nix-command flakes" \
      run nix-darwin/master#darwin-rebuild -- \
      build --flake "$FLAKE_REF" ${OVERRIDE_ARGS[@]+"${OVERRIDE_ARGS[@]}"}
  fi
fi

# switch はシステム設定を書き換えるため sudo が必要（macOS の sudo は PATH を絞るため絶対パスで呼ぶ）
if [[ -n "$DARWIN_REBUILD_BIN" ]]; then
  exec sudo "$DARWIN_REBUILD_BIN" switch --flake "$FLAKE_REF" ${OVERRIDE_ARGS[@]+"${OVERRIDE_ARGS[@]}"}
else
  exec sudo "$NIX_BIN" --extra-experimental-features "nix-command flakes" \
    run nix-darwin/master#darwin-rebuild -- \
    switch --flake "$FLAKE_REF" ${OVERRIDE_ARGS[@]+"${OVERRIDE_ARGS[@]}"}
fi
