{ ... }:
{
  # 全 Mac（private / work）共通の macOS 設定
  system.defaults = {
    NSGlobalDomain = {
      # キーリピート（最速・最短）
      InitialKeyRepeat = 15;
      KeyRepeat = 2;
      # 長押しでアクセント候補ではなく連続入力にする
      ApplePressAndHoldEnabled = false;

      # 拡張子を常に表示
      AppleShowAllExtensions = true;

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

    dock = {
      # Dock を自動的に隠す
      autohide = true;
      # 最近使ったアプリを Dock に表示しない
      show-recents = false;
      # 右下ホットコーナー: クイックメモ (14)
      wvous-br-corner = 14;
      # persistent-apps は端末ごとに異なるため宣言で上書きしない
    };

    finder = {
      # 拡張子変更時の警告を出さない
      FXEnableExtensionChangeWarning = false;
      # パスバーを表示
      ShowPathbar = true;
    };

    # スクリーンショットの影を無効化したい場合などは screencapture に追記する
    # screencapture.disable-shadow = true;
  };
}
