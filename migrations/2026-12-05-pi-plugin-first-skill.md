# Pi の変更前に既存パッケージを確認する skill を導入する

- 日付: 2026-12-05

## 背景

既存のパッケージを調べずに Pi の機能を自作し、不要な実装とトークン消費が発生した。`pi-plugin-first` skill と共通指示で、標準機能・既存パッケージの確認を自作より先に行う。

## 前提

- この変更を含む dotfiles を `git pull` 済みであること。
- Pi を導入済みであること。

## 手順

1. dotfiles で `mise run link` を実行する。skill は個別にリンクされ、他の skill は保持される。このコマンドは既存の他のリンクと Brewfile も再適用する。
2. 起動中の Pi で `/reload` を実行するか、Pi を起動し直す。
3. `/skill:pi-plugin-first` で手順が読み込まれることを確認する。

## 完了チェック

```bash
python3 - <<'PY'
from pathlib import Path

agent = Path.home() / '.pi/agent'
skill = agent / 'skills/pi-plugin-first'
assert skill.is_symlink()
assert (skill / 'SKILL.md').is_file()
assert 'pi-plugin-first/SKILL.md' in (agent / 'AGENTS.md').read_text()
print('OK')
PY
```

Pi の変更依頼では、自作の設計・実装より先に、標準機能と既存パッケージの確認結果が示されることを確認する。skill は実行を強制するプログラムではなく、エージェントへの作業指示である。
