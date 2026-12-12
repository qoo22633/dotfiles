{
  self,
  lib,
  pkgs,
  ...
}:
{
  # 個人端末（private-macbook / private-macmini）共通の home-manager 設定。
  # Vault パスなどの非公開値は ~/.config/dotfiles-local/flake.nix の homeModule
  # （または ~/.zshrc.local）に置く。

  # デイリーノートへの作業ログ追記フック（社用端末 work-macbook には配置しない）
  home.file.".claude/hooks/daily-log.sh".source = self + "/home/.claude/hooks/daily-log.sh";

  # ~/.claude/settings.json は Claude Code 自身が書き換えるためリンクせず、
  # SessionEnd フックだけ jq で冪等に追加する。
  home.activation.registerClaudeDailyLogHook = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    settings="$HOME/.claude/settings.json"
    hook_command="$HOME/.claude/hooks/daily-log.sh"
    jq_bin="${pkgs.jq}/bin/jq"

    mkdir -p "$HOME/.claude"
    [ -f "$settings" ] || echo '{}' > "$settings"

    if ! "$jq_bin" -e --arg cmd "$hook_command" \
      '[.hooks.SessionEnd[]?.hooks[]? | select(.command == $cmd)] | length > 0' \
      "$settings" >/dev/null; then
      tmp_file="$(mktemp)"
      "$jq_bin" --arg cmd "$hook_command" \
        '.hooks.SessionEnd = ((.hooks.SessionEnd // []) + [{hooks: [{type: "command", command: $cmd, timeout: 10}]}])' \
        "$settings" > "$tmp_file"
      run cp "$tmp_file" "$settings"
      rm -f "$tmp_file"
    fi
  '';
}
