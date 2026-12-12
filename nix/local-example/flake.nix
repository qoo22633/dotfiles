{
  description = "Example local overrides (copy to ~/.config/dotfiles-local/flake.nix and customize per machine)";

  outputs = _: {
    # この端末の macOS ユーザー名（`id -un` で確認）
    username = "yudai";

    # Phase 2（home-manager 導入後）に Git 設定で利用
    gitName = "Yudai Yamashita";
    gitEmail = "example@example.com";

    # 既定の ~/ghq/github.com/qoo22633/dotfiles 以外に clone している場合のみ指定
    # dotfilesDir = "/Users/yudai/dotfiles";

    # 端末固有の nix-darwin 追加設定（例: 社用・個人固有の Homebrew Cask など）
    darwinModule =
      { ... }:
      {
        # homebrew.casks = [ ];
      };

    # Phase 2（home-manager 導入後）に利用する端末固有の home-manager 追加設定
    # （例: CLAUDE_DAILY_LOG_VAULT、社用固有の env / alias / packages など）
    homeModule = { ... }: { };
  };
}
