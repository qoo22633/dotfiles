# ── 関数 ──
# ~/.config/zsh/functions/ に 1 関数 1 ファイル。初回呼び出し時に読み込まれる
fpath=(~/.config/zsh/functions $fpath)
autoload -Uz y ghq-fzf vi-cursor-select gh-open-pr gh-open-repo gh-pr-checkout-fzf port-kill-fzf

# ── 補完 ──
# Homebrew で入れたツール（docker / colima / brew / aerospace / rex 等）の補完。
# 旧 ~/.zprofile の brew shellenv が足していたもの。Nix 側の補完を優先するため末尾に追加する
fpath+=(/opt/homebrew/share/zsh/site-functions(N-/))
autoload -Uz compinit
compinit

# ── vi モード ──
# bindkey -v はキーマップを切り替えるため、fzf / zeno などの bindkey より前に置く
bindkey -v
KEYTIMEOUT=10  # Esc 後の待ち時間（0.1 秒）。既定の 0.4 秒だとモード切替が遅い

# モードをカーソル形状で見分ける（normal: ブロック / insert: 縦棒）
zle -N zle-keymap-select vi-cursor-select
zle -N zle-line-init vi-cursor-select
# コマンド実行中は既定のブロックに戻す
preexec_functions+=(vi-cursor-block)
vi-cursor-block() { print -n '\e[2 q' }
