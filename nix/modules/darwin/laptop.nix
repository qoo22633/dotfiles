{ ... }:
{
  # MacBook（ノート PC）固有の macOS 設定
  system.defaults = {
    NSGlobalDomain = {
      # トラックパッドのカーソル速度
      "com.apple.trackpad.scaling" = 0.875;
    };

    trackpad = {
      # タップでクリック
      Clicking = true;
      # 2 本指タップ/クリックで副ボタン
      TrackpadRightClick = true;
      # 3 本指ドラッグは無効
      TrackpadThreeFingerDrag = false;
    };
  };
}
