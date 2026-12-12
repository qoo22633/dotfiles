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
    ./zsh
    ./dotfiles.nix
    ./agents.nix
  ];

  home.username = local.username;
  home.homeDirectory = "/Users/${local.username}";
  home.stateVersion = "25.11";

  xdg.enable = true;

  # 全端末共通の環境変数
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

  # 旧 postinstall.sh が作成したシンボリックリンク（リンク先が */dotfiles/* のものだけ）を
  # home-manager のリンク検証前に安全に解除し、*.before-home-manager の残骸を出さずに移行する。
  # 実体は dotfiles リポジトリ内に残るためデータ損失は起きない。
  home.activation.cleanupLegacyDotfilesLinks = lib.hm.dag.entryBefore [ "checkLinkTargets" ] ''
    unlink_if_dotfiles() {
      local path="$1"
      if [ -L "$path" ]; then
        local target
        target="$(readlink "$path")"
        case "$target" in
          */dotfiles/*)
            run rm "$path"
            ;;
        esac
      fi
    }

    for p in \
      "$HOME/.Brewfile" \
      "$HOME/.gitconfig" \
      "$HOME/.config/git" \
      "$HOME/.config/aerospace" \
      "$HOME/.config/borders" \
      "$HOME/.config/lazygit" \
      "$HOME/.config/mise" \
      "$HOME/.config/nvim" \
      "$HOME/.config/sheldon" \
      "$HOME/.config/worktrunk" \
      "$HOME/.config/zeno" \
      "$HOME/.config/zsh" \
      "$HOME/.config/zsh-abbr" \
      "$HOME/.config/rex/init.lua" \
      "$HOME/.claude/statusline-command.sh" \
      "$HOME/.claude/hooks/daily-log.sh" \
      "$HOME/.pi/agent/AGENTS.md" \
      "$HOME/.pi/agent/model-fallback/config.json"; do
      unlink_if_dotfiles "$p"
    done

    for dir in \
      "$HOME/.claude/commands" \
      "$HOME/.claude/agents" \
      "$HOME/.pi/agent/extensions" \
      "$HOME/.pi/agent/skills"; do
      if [ -d "$dir" ]; then
        for entry in "$dir"/*; do
          [ -L "$entry" ] && unlink_if_dotfiles "$entry"
        done
      fi
    done
  '';
}
