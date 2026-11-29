# pi の共通指示（~/.pi/agent/AGENTS.md）のリンク

- 日付: 2026-11-29
- 関連: `home/.pi/agent/AGENTS.md`、postinstall の pi セクション

## 背景

AI エージェントを Claude Code から pi に移すため、Claude Code の `~/.claude/CLAUDE.md` に書いていた
全プロジェクト共通の指示（コードの書き方）を `home/.pi/agent/AGENTS.md` として dotfiles で管理し、
`~/.pi/agent/AGENTS.md` にリンクするようにした。pi はこのファイルをどのディレクトリでも読む。

リポジトリの指示も `CLAUDE.md` から `AGENTS.md` に移した（`CLAUDE.md` は `@AGENTS.md` を読み込むだけ）。
こちらは `git pull` だけで反映される。

## 前提

- dotfiles リポジトリが最新（`git pull` 済み）であること
- pi が入っていること（`migrations/2026-11-21-pi-statusline.md`）

## 完了チェック

以下がすべて期待どおりなら適用済み。手順は不要。

```bash
test -L ~/.pi/agent/AGENTS.md && echo linked || echo missing   # 期待: linked
grep -qx '@~/.pi/agent/AGENTS.md' ~/.claude/CLAUDE.md && echo shared || echo separate   # 期待: shared
```

## 手順

1. `~/.pi/agent/AGENTS.md` が既にリンクでないファイルとしてあるなら、中身を `home/.pi/agent/AGENTS.md` に取り込むか確認する
   （次の手順で `~/.dotfiles_backup/<timestamp>/` に退避されてから置き換わる）
2. `mise run link` を実行する
3. `~/.claude/CLAUDE.md` を、共通の指示を読み込むだけの内容にする（Claude Code と pi で同じ指示を使うため）。
   元のファイルは退避しておく。pstack を使っていない端末では2行目は不要

   ```bash
   cp ~/.claude/CLAUDE.md ~/.claude/CLAUDE.md.bak-$(date +%Y%m%d)
   printf '@~/.pi/agent/AGENTS.md\n\n@~/.claude/pstack-models.md\n' > ~/.claude/CLAUDE.md
   ```

   退避したファイルに `home/.pi/agent/AGENTS.md` にない指示があれば、そちらに移す

## 確認

```bash
readlink ~/.pi/agent/AGENTS.md   # 期待: <dotfiles>/home/.pi/agent/AGENTS.md
```

`pi` を起動して、起動時のヘッダーに読み込んだ context file として `~/.pi/agent/AGENTS.md` が出れば成功（`Ctrl+O` で展開）。

## 注意点・トラブルシュート

- `~/.pi/agent/` には `auth.json` やセッションがあるので、ディレクトリごと削除・リンクしない
- 共通の指示は `home/.pi/agent/AGENTS.md` だけを直す。`~/.claude/CLAUDE.md` は dotfiles 管理外で、読み込みの行だけを置く
