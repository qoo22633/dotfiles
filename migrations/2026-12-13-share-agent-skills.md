# Pi・agy・Claude Code の共通スキルへ移行

- 日付: 2026-12-13

## 背景

`gcloud`、`terraform-style-guide`、`worktrunk` を Pi 専用から共通スキルに移した。`pi-plugin-first` は Pi 専用のまま。

## 前提

- dotfiles がこの移行を含むリビジョンに更新済みであること。
- agy で読む場合は 1.5.16 以上であること。

## 完了チェック

次のスクリプトが終了コード 0 なら適用済み。両方の配置先が同じソースを指し、Pi の旧配置に重複がないことを確認する。

```bash
(
  set -e
  for skill in gcloud terraform-style-guide worktrunk; do
    shared="$HOME/.agents/skills/$skill/SKILL.md"
    claude="$HOME/.claude/skills/$skill/SKILL.md"
    legacy="$HOME/.pi/agent/skills/$skill"
    test -f "$shared"
    test -f "$claude"
    test "$shared" -ef "$claude"
    test ! -e "$legacy" && test ! -L "$legacy" || exit 1
  done
)
```

## 手順

1. `~/.agents/skills/` または `~/.claude/skills/` に同名の手動版があれば、差分を確認してからスキル検索対象外の場所へ退避する。Pi の旧配置に手動版が残っている場合も同様。現在 Home Manager が管理している旧リンクは `switch` で解除されるので手動で消さない。
2. `./scripts/nix-switch.sh <host>` を実行する。`<host>` は `private-macbook`、`work-macbook`、`private-macmini` のいずれか。
3. CLI を起動し直し、完了チェックを実行する。Pi では `/skill:worktrunk`、agy では `/skills` の一覧、Claude Code では `/worktrunk` の補完で確認する。

社用限定スキルの置き方は [Agent Skills の配置先](../docs/nix.md#agent-skills-の配置先) を参照。
