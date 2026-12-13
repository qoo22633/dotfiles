# Google 公式の gcloud skill を Pi に追加する

- 日付: 2026-12-05

> この移行は [共通スキルへの移行](2026-12-13-share-agent-skills.md) に置き換わりました。現行リビジョンでは以下の完了チェック・手順はスキップしてください。

## 背景

Google Cloud CLI の操作で、構文・対象プロジェクトの確認と変更操作の承認手順を使う。Google 公式の skill と参照ファイルを `home/.pi/agent/skills/gcloud/` に収録した。取得元と固定リビジョンは同ディレクトリの `UPSTREAM.md` に記録している。

## 前提

- この変更を含む dotfiles を `git pull` 済みであること。
- Pi を導入済みであること。

## 手順

1. dotfiles で `mise run link` を実行する。ほかのリンクと Brewfile も再適用される。
2. 起動中の Pi で `/reload` を実行するか、Pi を起動し直す。
3. `/skill:gcloud` で skill が読み込まれることを確認する。

MCP の設定、gcloud 本体の導入、認証、IAM の変更は行わない。skill は操作手順であり、権限を強制する仕組みではない。

## 完了チェック

```bash
python3 - <<'PY'
from pathlib import Path

source = Path.cwd() / 'home/.pi/agent/skills/gcloud'
skill = Path.home() / '.pi/agent/skills/gcloud'
assert skill.is_symlink()
assert skill.resolve() == source.resolve()
for name in ('SKILL.md', 'references/cli-usage.md',
             'references/mcp-usage.md', 'references/attribution.md'):
    assert (skill / name).is_file(), name
assert 'name: gcloud' in (skill / 'SKILL.md').read_text()
print('OK')
PY
```
