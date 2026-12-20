{
  self,
  pkgs,
  local,
  ...
}:
{
  # Determinate Nix インストーラーが Nix 本体とデーモンを管理するため無効化する。
  # 標準 Nix インストーラーを使う場合はここを true に変更する。
  nix.enable = false;

  # nixpkgs でプロプライエタリなパッケージも許可（Phase 2 以降の拡張を見据えて有効化）
  nixpkgs.config.allowUnfree = true;

  # OS 全体で使うツール（AeroSpace から起動する borders など）
  environment.systemPackages = [
    pkgs.jankyborders
  ];

  # nix-darwin の programs.zsh は /etc/zshenv 管理のため有効のままにしつつ、
  # /run/current-system/sw/bin/zsh のみ除外して macOS 標準の /bin/zsh を使わせる
  environment.extraSetup = ''
    rm -f $out/bin/zsh $out/bin/zsh-*
  '';

  # nix-darwin のユーザー依存オプション（homebrew, system.defaults 等）の対象ユーザー
  system.primaryUser = local.username;

  users.users.${local.username} = {
    name = local.username;
    home = "/Users/${local.username}";
  };

  # 適用済みリビジョンを `darwin-version` で追跡できるようにする
  system.configurationRevision = self.rev or self.dirtyRev or null;

  # 初回導入時のスキーマバージョン（既存環境に合わせて固定）
  system.stateVersion = 6;

  # ターミナルでの sudo に Touch ID を使えるようにする（macOS アップデート後も維持）
  security.pam.services.sudo_local.touchIdAuth = true;
}
