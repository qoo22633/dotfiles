# yomiyasu と pstack を共通スキルに追加

- 日付: 2026-12-13

## 背景

[yomiyasu](https://github.com/nanaism/yomiyasu) と [Cursor 版 pstack](https://github.com/cursor/plugins/tree/main/pstack) のスキルを `flake.lock` に固定した。pstack のプラグイン本体や自動化は配置しない。

## 完了チェック

```bash
(
  set -e
  for skill in yomiyasu poteto-mode unslop; do
    shared="$HOME/.agents/skills/$skill/SKILL.md"
    claude="$HOME/.claude/skills/$skill/SKILL.md"
    test -f "$shared"
    test -f "$claude"
    test "$shared" -ef "$claude"
  done
)
```

## 手順

1. dotfiles をこの移行を含むリビジョンに更新する。
2. すでに同名のスキルを手動で配置していたら、差分を確認してから Home Manager の配置先を空ける。Pi の `pstack-claude` を残す場合は、必要に応じて [Pi 側の除外設定](../docs/nix.md#agent-skills-の配置先) を追加する。除外しなければ、同名のスキルでは共通配置の Cursor 版が優先される。
3. `./scripts/nix-switch.sh <host>` を実行する。`<host>` は `private-macbook`、`work-macbook`、`private-macmini` のいずれか。
4. 完了チェックを実行する。CLI を起動し直し、スキル一覧で `yomiyasu` と `poteto-mode` を確認する。
