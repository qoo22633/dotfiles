# ── キーバインド ──
# zeno は sheldon と fzf のロード後に設定する（^r は fzf --zsh を上書きする）
if [[ -n $ZENO_LOADED ]]; then
  export ZENO_COMPLETION_FALLBACK="fzf-tab-complete"
  bindkey '^i'  zeno-completion         # Tab: git fuzzy 補完 → fallback fzf-tab
  bindkey '^r'  zeno-history-selection  # Ctrl-R: プレビュー付き履歴検索
  bindkey '^xs' zeno-insert-snippet     # Ctrl-X s: スニペットピッカー
fi

# ghq + fzf によるリポジトリ移動 (Ctrl+G)
if (( $+commands[ghq] && $+commands[fzf] )); then
  zle -N ghq-fzf
  bindkey '^G' ghq-fzf
fi

# GitHub をブラウザで開く (Ctrl-X p: 今のブランチの PR / Ctrl-X r: リポジトリ)
if (( $+commands[gh] )); then
  zle -N gh-open-pr
  zle -N gh-open-repo
  bindkey '^xp' gh-open-pr
  bindkey '^xr' gh-open-repo
fi

# PR を fzf で選んでブラウザで開く / checkout (Ctrl-O)
if (( $+commands[gh] && $+commands[fzf] )); then
  zle -N gh-pr-checkout-fzf
  bindkey '^O' gh-pr-checkout-fzf
fi

# worktree・ローカルブランチを選んで移動 (Ctrl-B)
if (( $+functions[wt] )); then
  wt-switch-picker() {
    zle -I
    wt switch --branches </dev/tty
    zle reset-prompt
  }
  zle -N wt-switch-picker
  bindkey '^B' wt-switch-picker
fi

# port を使っているプロセスを選んで kill (Ctrl-K)
# ^H は vi-backward-delete-char（Backspace 扱い）なので使わない
if (( $+commands[lsof] && $+commands[fzf] )); then
  zle -N port-kill-fzf
  bindkey '^K' port-kill-fzf
fi

# ── ローカル固有設定（git 管理外） ──
[ -f ~/.zshrc.local ] && . ~/.zshrc.local
