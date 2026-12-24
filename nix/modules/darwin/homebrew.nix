{ lib, profile, ... }:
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

    # 全端末共通の GUI アプリ。個人用アプリは profile で条件分岐し、
    # 公開したくない端末固有アプリは ~/.config/dotfiles-local/flake.nix の darwinModule に書く。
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
    ]
    ++ lib.optionals (profile == "private") [
      # 個人用パスワードマネージャー
      "bitwarden"
      # 個人用ブラウザ。cask が /opt/homebrew/bin/yab の CLI ラッパーも配置する
      "yab"
    ];
  };
}
