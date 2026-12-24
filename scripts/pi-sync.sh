#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# Pi パッケージ & 初期モデル設定の同期スクリプト
#
# home/.pi/agent/packages.txt に宣言されたユーザーパッケージのうち
# 未導入のものだけを `pi install` し、~/.pi/agent/settings.json の
# defaultProvider / defaultModel が未設定の場合のみ初期値を設定する。
#
# 使い方:
#   ./scripts/pi-sync.sh              # 未導入パッケージの導入と初期設定
#   ./scripts/pi-sync.sh --dry-run    # 変更せず実行予定の内容だけ表示
#   ./scripts/pi-sync.sh --force      # 導入済みでも全パッケージを再インストール
# ============================================================

SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
DOTFILES_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PACKAGES_FILE="$DOTFILES_DIR/home/.pi/agent/packages.txt"

PI_AGENT_DIR="${PI_AGENT_DIR:-$HOME/.pi/agent}"
SETTINGS_FILE="$PI_AGENT_DIR/settings.json"
AUTH_FILE="$PI_AGENT_DIR/auth.json"

DEFAULT_PROVIDER="opencode-go"
DEFAULT_MODEL="deepseek-v4.1-flash"

DRY_RUN=0
FORCE=0

log()  { echo "[pi-sync] $*"; }
warn() { echo "[pi-sync] Warning: $*" >&2; }

usage() {
  cat <<'EOF'
Usage:
  ./scripts/pi-sync.sh [--dry-run] [--force]

Options:
  --dry-run   変更を行わず、実行予定の操作だけを表示する
  --force     導入済みでも packages.txt の全パッケージを再インストールする
  -h, --help  このヘルプを表示する
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    --force)
      FORCE=1
      shift
      ;;
    -h|--help|help)
      usage
      exit 0
      ;;
    *)
      echo "[pi-sync] Error: unknown argument '$1'" >&2
      usage >&2
      exit 1
      ;;
  esac
done

# 非対話シェルや bootstrap 直後でも pi / jq を見つけられるように PATH を補完する
USER_BIN="/etc/profiles/per-user/$(id -un)/bin"
for bin_dir in "$HOME/.local/share/mise/shims" "$HOME/.local/bin" "$USER_BIN" "/run/current-system/sw/bin"; do
  if [[ -d "$bin_dir" ]] && [[ ":$PATH:" != *":$bin_dir:"* ]]; then
    export PATH="$bin_dir:$PATH"
  fi
done

if [[ ! -f "$PACKAGES_FILE" ]]; then
  echo "[pi-sync] Error: packages list not found: $PACKAGES_FILE" >&2
  exit 1
fi

if ! command -v pi >/dev/null 2>&1; then
  echo "[pi-sync] Error: 'pi' command not found." >&2
  echo "[pi-sync] Run 'MISE_ENV=private mise install' first (private profile only)." >&2
  exit 1
fi

# 宣言パッケージを読み込む（コメント・前後空白・空行を除去）
PACKAGES=()
while IFS= read -r raw_line || [[ -n "$raw_line" ]]; do
  line="${raw_line%%#*}"
  line="${line#"${line%%[![:space:]]*}"}"
  line="${line%"${line##*[![:space:]]}"}"
  [[ -z "$line" ]] && continue
  PACKAGES+=("$line")
done < "$PACKAGES_FILE"

# 導入済みユーザーパッケージ一覧を取得する（プロジェクト固有設定の影響を避けるため HOME で実行）
INSTALLED_TOKENS=()
if pi_list_output="$(cd "$HOME" && pi list 2>/dev/null)"; then
  in_project_section=0
  while IFS= read -r line; do
    trimmed="${line#"${line%%[![:space:]]*}"}"
    if [[ "$trimmed" == "Project packages"* ]]; then
      in_project_section=1
      continue
    elif [[ "$trimmed" == "User packages"* ]]; then
      in_project_section=0
      continue
    fi
    [[ "$in_project_section" -eq 1 ]] && continue
    token="${trimmed%%[[:space:]]*}"
    [[ -z "$token" ]] && continue
    INSTALLED_TOKENS+=("$token")
  done <<< "$pi_list_output"
else
  warn "'pi list' failed; falling back to installing all declared packages."
fi

is_version_pinned() {
  local pkg="$1"
  if [[ "$pkg" == npm:* ]]; then
    local spec="${pkg#npm:}"
    # scoped package (@scope/name) の先頭 @ は除外してバージョン指定の有無を判定する
    [[ "${spec:1}" == *"@"* ]]
    return
  fi
  [[ "$pkg" == *"@"* ]]
}

is_installed() {
  local target="$1"
  local pinned=0
  if is_version_pinned "$target"; then
    pinned=1
  fi

  local token
  for token in ${INSTALLED_TOKENS[@]+"${INSTALLED_TOKENS[@]}"}; do
    if [[ "$token" == "$target" ]]; then
      return 0
    fi
    # バージョン未指定の宣言は、バージョン付き表示（例: npm:pi-vim@0.16.0）も導入済みとみなす
    if [[ "$pinned" -eq 0 && "$token" == "${target}@"* ]]; then
      return 0
    fi
  done
  return 1
}

# 1. パッケージのインストール
installed_count=0
skipped_count=0
for pkg in ${PACKAGES[@]+"${PACKAGES[@]}"}; do
  if [[ "$FORCE" -eq 0 ]] && is_installed "$pkg"; then
    log "Already installed: $pkg"
    skipped_count=$((skipped_count + 1))
    continue
  fi

  if [[ "$DRY_RUN" -eq 1 ]]; then
    log "[dry-run] Would run: pi install $pkg"
  else
    log "Installing: $pkg"
    pi install "$pkg"
  fi
  installed_count=$((installed_count + 1))
done

# 2. デフォルトモデルの初期設定（未設定時のみ。既存設定は上書きしない）
ensure_default_model() {
  if ! command -v jq >/dev/null 2>&1; then
    warn "'jq' not found; skipping default model initialization."
    return 0
  fi

  local current_provider=""
  local current_model=""
  if [[ -f "$SETTINGS_FILE" ]]; then
    if ! jq empty "$SETTINGS_FILE" >/dev/null 2>&1; then
      warn "Invalid JSON in $SETTINGS_FILE; skipping default model initialization."
      return 0
    fi
    current_provider="$(jq -r '.defaultProvider // ""' "$SETTINGS_FILE")"
    current_model="$(jq -r '.defaultModel // ""' "$SETTINGS_FILE")"
  fi

  if [[ -n "$current_provider" || -n "$current_model" ]]; then
    log "Default model already configured: ${current_provider:-<unset>}/${current_model:-<unset>}"
    return 0
  fi

  if [[ "$DRY_RUN" -eq 1 ]]; then
    log "[dry-run] Would set default model in $SETTINGS_FILE: ${DEFAULT_PROVIDER}/${DEFAULT_MODEL}"
    return 0
  fi

  mkdir -p "$PI_AGENT_DIR"
  local tmp_file
  tmp_file="$(mktemp "${SETTINGS_FILE}.tmp.XXXXXX")"
  if [[ -f "$SETTINGS_FILE" ]]; then
    jq --arg provider "$DEFAULT_PROVIDER" --arg model "$DEFAULT_MODEL" \
      '.defaultProvider = $provider | .defaultModel = $model' \
      "$SETTINGS_FILE" > "$tmp_file"
  else
    jq -n --arg provider "$DEFAULT_PROVIDER" --arg model "$DEFAULT_MODEL" \
      '{defaultProvider: $provider, defaultModel: $model}' > "$tmp_file"
  fi
  mv "$tmp_file" "$SETTINGS_FILE"
  log "Initialized default model: ${DEFAULT_PROVIDER}/${DEFAULT_MODEL}"
}

ensure_default_model

log "Done (installed: $installed_count, skipped: $skipped_count)."

if [[ ! -f "$AUTH_FILE" ]]; then
  log "Note: $AUTH_FILE does not exist yet. Run 'pi' and execute '/login' to authenticate."
fi
