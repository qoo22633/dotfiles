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

    taps = [
      "nikitabobko/tap" # aerospace
    ];

    casks = [
      "aerospace"
      "rex-app"
    ];
  };
}
