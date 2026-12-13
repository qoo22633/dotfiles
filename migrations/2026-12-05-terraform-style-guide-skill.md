# HashiCorp 公式の terraform-style-guide skill を Pi に追加する

- 日付: 2026-12-05

> この移行は [共通スキルへの移行](2026-12-13-share-agent-skills.md) に置き換わりました。現行リビジョンでは以下の完了チェック・手順はスキップしてください。

## 背景

Pi で Terraform の設定を書くときやレビューするときに、HashiCorp 公式のスタイル指針を参照できるようにする。取得元と固定リビジョンは `home/.pi/agent/skills/terraform-style-guide/UPSTREAM.md` に記録した。

## 前提

- この変更を含む dotfiles を `git pull` 済みであること。
- Pi を導入済みであること。

## 完了チェック

```bash
readlink "$HOME/.pi/agent/skills/terraform-style-guide"
```

dotfiles の `home/.pi/agent/skills/terraform-style-guide` を指していれば適用済み。

## 手順

1. dotfiles で `mise run link` を実行する。ほかのリンクと Brewfile も再適用される。
2. 起動中の Pi で `/reload` を実行するか、Pi を起動し直す。

## 確認

Pi で `/skill:terraform-style-guide` が候補に出ることを確認する。
