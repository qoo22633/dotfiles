# ── ツール初期化（上から順に読む。後ろのものが前のものに依存する） ──
# mise: 以降のツールが PATH に載るよう最初に activate する（Nix / Homebrew どちらの mise にも対応）
if (( $+commands[mise] )); then
  eval "$(mise activate zsh)"
fi

if (( $+commands[zoxide] )); then
  eval "$(zoxide init zsh --cmd cd)"
fi

if (( $+commands[sheldon] )); then
  eval "$(sheldon source)"
fi

if (( $+commands[fzf] )); then
  source <(fzf --zsh)
fi

# worktrunk: wt switch 時に自動でディレクトリ移動する
if (( $+commands[wt] )); then
  eval "$(command wt config shell init zsh)"
fi
