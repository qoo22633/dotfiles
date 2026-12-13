# Worktrunk 公式 skill を Pi に追加する

- 日付: 2026-12-05

> この移行は [共通スキルへの移行](2026-12-13-share-agent-skills.md) に置き換わりました。現行リビジョンでは以下の完了チェック・手順はスキップしてください。

## 背景

`wt` の操作で迷いやすい点（どの worktree を対象にするか、個人設定とプロジェクト設定の区別、hook の承認）を使えるようにする。Worktrunk 公式の skill と参照ファイルを `home/.pi/agent/skills/worktrunk/` に収録した。取得元と固定リビジョンは同ディレクトリの `UPSTREAM.md` に記録している。

## 前提

- この変更を含む dotfiles を `git pull` 済みであること。
- Pi と `wt`（worktrunk）を導入済みであること。

## 手順

1. dotfiles で `mise run link` を実行する。ほかのリンクと Brewfile も再適用される。
2. 起動中の Pi で `/reload` を実行するか、Pi を起動し直す。
3. `/skill:worktrunk` で skill が読み込まれることを確認する。

`wt config plugins pi install` は実行しない。これは `wt list` に活動マーカーを出す extension で、skill とは別物である。

## 完了チェック

```bash
python3 - <<'PY'
from pathlib import Path

source = Path.cwd() / 'home/.pi/agent/skills/worktrunk'
skill = Path.home() / '.pi/agent/skills/worktrunk'
assert skill.is_symlink()
assert skill.resolve() == source.resolve()
for name in ('SKILL.md', 'reference/config.md', 'reference/hook.md',
             'reference/tips-patterns.md'):
    assert (skill / name).is_file(), name
assert 'name: worktrunk' in (skill / 'SKILL.md').read_text()
print('OK')
PY
```
