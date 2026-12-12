{
  config,
  lib,
  local,
  ...
}:
{
  imports = [
    ./packages.nix
    ./git.nix
    ./zsh.nix
  ];

  home.username = local.username;
  home.homeDirectory = "/Users/${local.username}";
  home.stateVersion = "25.11";

  xdg.enable = true;

  # 全端末共通の環境変数（旧 .config/mise/config.toml の [env] から移行）
  home.sessionVariables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
    # zsh-abbr: ユーザー略語ファイル
    ABBR_USER_ABBREVIATIONS_FILE = "${config.xdg.configHome}/zsh-abbr/user-abbreviations";
    # zeno: ファイルプレビューに bat を使用
    ZENO_GIT_CAT = "bat";
    # zeno: Deno がカレントの package.json を拾い、プロジェクトの node_modules に依存をインストールするのを防ぐ
    DENO_NO_PACKAGE_JSON = "1";
  };

  # Phase 1 以前の postinstall.sh が作成した旧シンボリックリンクが
  # home-manager の管理対象（~/.config/git/config, ~/.gitconfig）と衝突しないよう事前整理する。
  # 実体は dotfiles リポジトリ内に残るためデータ損失は起きない。
  home.activation.cleanupLegacyDotfilesLinks = lib.hm.dag.entryBefore [ "checkLinkTargets" ] ''
    if [ -L "$HOME/.config/git" ]; then
      target="$(readlink "$HOME/.config/git")"
      case "$target" in
        */dotfiles/.config/git|*/dotfiles/.config/git/)
          run rm "$HOME/.config/git"
          ;;
      esac
    fi

    if [ -L "$HOME/.gitconfig" ]; then
      target="$(readlink "$HOME/.gitconfig")"
      case "$target" in
        */dotfiles/home/.gitconfig)
          run rm "$HOME/.gitconfig"
          ;;
      esac
    fi
  '';
}
