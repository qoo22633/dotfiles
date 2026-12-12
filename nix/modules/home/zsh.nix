{ config, ... }:
{
  programs.zsh = {
    enable = true;

    # ~/.zshrc / ~/.zshenv をホーム直下に配置（~/.config/zsh/functions との衝突回避 & 将来の既定変更警告を抑止）
    dotDir = config.home.homeDirectory;

    # 既存の読み込み順（~/.config/zsh/functions → compinit → vi モード → mise → zoxide → sheldon → fzf → wt → zeno）を
    # 崩さないため、compinit は下の initContent で明示制御する。
    enableCompletion = false;

    # ~/.zshenv: 非対話シェル（Claude Code の Bash ツール、スクリプト等）でも読まれる設定。
    # PATH の優先順位: mise shims（プロジェクト別ランタイム & 最新 AI CLI） > ローカル bin > Nix > system
    envExtra = ''
      for _nix_bin in \
        "/etc/profiles/per-user/$USER/bin" \
        "/run/current-system/sw/bin" \
        "/nix/var/nix/profiles/default/bin"; do
        if [ -d "$_nix_bin" ] && [[ ":$PATH:" != *":$_nix_bin:"* ]]; then
          export PATH="$_nix_bin:$PATH"
        fi
      done
      unset _nix_bin

      for _user_bin in \
        "$HOME/.cargo/bin" \
        "$HOME/.local/bin" \
        "$HOME/.local/share/mise/shims"; do
        if [ -d "$_user_bin" ]; then
          export PATH="$_user_bin:$PATH"
        fi
      done
      unset _user_bin

      typeset -U path PATH
    '';

    # エイリアス（旧 .config/mise/config.toml の [shell_alias] から移行）
    shellAliases = {
      ls = "eza --icons --git";
      la = "eza -la --icons --git";
      ll = "eza -aahl --icons --git";
      ei = "eza --icons --git";
      ea = "eza -la --icons --git";
      ee = "eza -aahl --icons --git";
      et = ''eza -T -L 3 -a -I "node_modules|.git|.cache" --icons'';
      cat = "bat";
      # origin/HEAD が未設定のリポジトリでは `git remote set-head origin --auto` が必要
      gsp = "git switch $(git symbolic-ref --short refs/remotes/origin/HEAD | sed 's@^origin/@@') && git pull --ff-only";
      # dp: PR 全体の差分（未コミット込み）。デフォルトブランチ側の進みを除くため merge-base と比較する
      dp = "difit . $(git merge-base HEAD origin/HEAD)";
    };

    initContent = ''
      # ── 関数 ──
      # ~/.config/zsh/functions/ に 1 関数 1 ファイル。初回呼び出し時に読み込まれる
      fpath=(~/.config/zsh/functions $fpath)
      autoload -Uz y ghq-fzf vi-cursor-select gh-open-pr gh-open-repo gh-pr-checkout-fzf

      # ── 補完 ──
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

      # ── ローカル固有設定（git 管理外） ──
      [ -f ~/.zshrc.local ] && . ~/.zshrc.local
    '';
  };
}
