{ ... }:
{
  # 社用端末（work-macbook）共通の home-manager 設定。
  # 社用 email や社内固有ツールなどの非公開値は ~/.config/dotfiles-local/flake.nix の homeModule に置く。
  home.sessionVariables = {
    # 将来 ~/.config/mise/config.work.toml を置いたときに自動読み込みする
    MISE_ENV = "work";
    # zeno: Deno が macOS システム証明書ストアを使用（SSL inspection プロキシ対策）
    DENO_TLS_CA_STORE = "system";
  };
}
