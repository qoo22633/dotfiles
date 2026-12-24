{
  self,
  inputs,
  config,
  local,
  profile,
  pkgs,
  lib,
  ...
}:
let
  # 書き込みやリポジトリ相対パス解決が必要な設定（nvim, mise）向けのリポジトリ実体パス。
  # 既定の ghq 配置と異なる場所に clone した端末は ~/.config/dotfiles-local/flake.nix で dotfilesDir を上書きできる。
  dotfilesDir =
    local.dotfilesDir or "${config.home.homeDirectory}/ghq/github.com/qoo22633/dotfiles";
in
{
  xdg.configFile = {
    # 書き込みが起きる・リポジトリ相対パスに依存する設定は out-of-store symlink で管理
    # - nvim: LazyVim が lazy-lock.json を書き換える + Lua の即時編集を維持
    # - mise: tasks/nix-switch がリポジトリルートを辿る + mise use -g に対応
    "nvim".source = config.lib.file.mkOutOfStoreSymlink "${dotfilesDir}/.config/nvim";
    "mise".source = config.lib.file.mkOutOfStoreSymlink "${dotfilesDir}/.config/mise";

    # 静的設定は Nix store 経由で宣言的に管理（darwin-rebuild --rollback で巻き戻し可能）
    # AeroSpace は単一ファイルしか読まないため、private 端末だけ追加ルールを連結する
    "aerospace/aerospace.toml".source = pkgs.writeText "aerospace.toml" (
      builtins.readFile (self + "/.config/aerospace/aerospace.toml")
      + lib.optionalString (profile == "private") (
        builtins.readFile (self + "/.config/aerospace/aerospace.private.toml")
      )
    );
    "borders".source = self + "/.config/borders";
    "lazygit".source = self + "/.config/lazygit";
    "sheldon".source = self + "/.config/sheldon";
    "worktrunk".source = self + "/.config/worktrunk";
    "zeno".source = self + "/.config/zeno";
    "zsh/functions".source = self + "/.config/zsh/functions";
    "zsh-abbr".source = self + "/.config/zsh-abbr";

    # Rex はランタイムデータと同居するため設定と拡張をファイル／拡張単位で管理
    "rex/init.lua".source = self + "/.config/rex/init.lua";
    "rex/rexdiff.lua".source = self + "/.config/rex/rexdiff.lua";
    "rex/rex-extensions".source = inputs.rex-extensions;
    "rex/rex-worktrunk".source = inputs.rex-worktrunk;
    "rex/leaf".source = inputs.leaf + "/lua/leaf";
  };
}
