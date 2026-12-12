{ pkgs, ... }:
{
  # Nix で管理する安定した CLI ツール（flake.lock で全端末のバージョンを揃える）。
  # 言語ランタイム（node / python / go / ruby / terraform）と更新の速い AI 系 CLI は mise に残す。
  # ※ git / delta は git.nix 側の programs.git / programs.delta から導入される。
  home.packages = with pkgs; [
    mise
    neovim
    sheldon
    fzf
    zoxide
    atuin
    yazi
    bat
    fd
    eza
    ripgrep
    ghq
    lazygit
    gh
    pandoc
    deno
    jq
  ];
}
