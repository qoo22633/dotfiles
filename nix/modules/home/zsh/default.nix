{ config, lib, ... }:
{
  programs.zsh = {
    enable = true;

    # ~/.zshrc / ~/.zshenv をホーム直下に配置（~/.config/zsh/functions との衝突回避 & 将来の既定変更警告を抑止）
    dotDir = config.home.homeDirectory;

    # 読み込み順（init → tools → keybinds）を明示制御するため compinit は init.zsh で呼ぶ
    enableCompletion = false;

    # ~/.zshenv: 非対話シェル（Claude Code の Bash ツール等）でも読まれる PATH 優先順位
    # mise shims（プロジェクト別ランタイム & 最新 AI CLI） > ローカル bin > Nix > system > Homebrew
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
        "/opt/homebrew/bin"(N-/)
        "/opt/homebrew/sbin"(N-/)
        "/Applications/Obsidian.app/Contents/MacOS"(N-/)
      )
    '';

    # ~/.zprofile: ログインシェル固有のツール統合（存在するときだけ読む）
    profileExtra = ''
      [ -f "$HOME/.orbstack/shell/init.zsh" ] && source "$HOME/.orbstack/shell/init.zsh" 2>/dev/null || :
    '';

    shellAliases = import ./aliases.nix;

    # 読み込み順に依存関係があるため、役割ごとの .zsh ファイルを上から順に結合する
    initContent = lib.concatMapStringsSep "\n\n" builtins.readFile [
      ./init.zsh
      ./tools.zsh
      ./keybinds.zsh
    ];
  };
}
