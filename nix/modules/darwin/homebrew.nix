{ ... }:
{
  # Homebrew 管理（GUI アプリ専用）
  # CLI ツールは nix/modules/home/packages.nix（安定 CLI）と mise（ランタイム・最新 AI CLI）へ移行済み。
  homebrew = {
    enable = true;

    onActivation = {
      # 社用 PC 等で業務固有のパッケージを手動導入している場合があるため、自動削除しない
      cleanup = "none";
      # switch のたびに brew update / upgrade が走って遅くなるのを防ぐ
      autoUpdate = false;
      upgrade = false;
    };

    # aerospace は homebrew-cask 本体に入ったため、サードパーティ tap は不要
    # （untrusted tap として brew に拒否されるのを避ける）
    taps = [ ];

    # 全端末共通の GUI アプリ。端末固有のもの（社用だけのアプリ等）は
    # ~/.config/dotfiles-local/flake.nix の darwinModule に homebrew.casks として書く。
    casks = [
      "aerospace"
      "rex-app"
      "gcloud-cli"
      "google-chrome"
      "notion"
      "obsidian"
      "raycast"
      "slack"
      "tableplus"
    ];
  };
}
