{ ... }:
{
  # Homebrew 管理（Phase 1 では既存の Brewfile と内容を揃えている）
  # Phase 2 で sheldon / borders 等を Nix へ移行したら、ここには GUI アプリ（casks）だけを残す。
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

    brews = [
      "mise"
      "git"
      "openssl@3" # Phase 2 で sheldon を Nix 化したら削除予定
    ];

    casks = [
      "aerospace"
      "rex-app"
    ];
  };
}
