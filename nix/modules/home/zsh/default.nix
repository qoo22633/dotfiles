{ config, lib, ... }:
{
  programs.zsh = {
    enable = true;

    # ~/.zshrc / ~/.zshenv をホーム直下に配置（~/.config/zsh/functions との衝突回避 & 将来の既定変更警告を抑止）
    dotDir = config.home.homeDirectory;

    # 読み込み順（init → tools → keybinds）を明示制御するため compinit は init.zsh で呼ぶ
    enableCompletion = false;

    # ~/.zshenv: 非対話シェル（Claude Code の Bash ツール等）でも読まれる PATH 優先順位
    # mise shims（プロジェクト別ランタイム & 最新 AI CLI） > ローカル bin > Nix > system
    envExtra = ''
      typeset -U path
      path=(
        "$HOME/.local/share/mise/shims"(N-/)
        "$HOME/.local/bin"(N-/)
        "$HOME/.cargo/bin"(N-/)
        "/etc/profiles/per-user/$USER/bin"(N-/)
        "/run/current-system/sw/bin"(N-/)
        "/nix/var/nix/profiles/default/bin"(N-/)
        $path
      )
    '';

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

    # 読み込み順に依存関係があるため、役割ごとの .zsh ファイルを上から順に結合する
    initContent = lib.concatMapStringsSep "\n\n" builtins.readFile [
      ./init.zsh
      ./tools.zsh
      ./keybinds.zsh
    ];
  };
}
