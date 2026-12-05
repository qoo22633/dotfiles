# pi の利用率ベースのモデル切り替えを廃止する

- 日付: 2026-12-05

## 背景

Codex の利用率が90%以上になると DeepSeek の直接APIへ切り替える `quota-router.ts` を削除した。
ACP の調査役・レビュー役も旧ルーターの指定を外す。新しいモデル分担は [pi-model-fallback の導入](2026-12-05-pi-model-fallback.md) に従う。
Codex の利用率表示とキャッシュは `statusline.ts` に残す。

## 前提

- この変更を含む dotfiles を `git pull` 済みであること。

## 完了チェック

以下が成功し、`OK` を表示すれば適用済み。

```bash
python3 - <<'PY'
import json
from pathlib import Path

extension = Path.home() / '.pi/agent/extensions/quota-router.ts'
assert not extension.exists() and not extension.is_symlink()
config = Path.home() / '.pi/acp.json'
data = json.loads(config.read_text()) if config.exists() else {}
for role in data.get('delegate', {}).get('agents', {}).values():
    assert role.get('model') not in ('router/auto', 'router/auto-light')
print('OK')
PY
```

## 手順

1. 旧 extension のリンクを削除する。

   ```bash
   rm -f "$HOME/.pi/agent/extensions/quota-router.ts"
   ```

2. `~/.pi/acp.json` の旧ルーター指定を削除する。他の設定は残す。

   ```bash
   python3 - <<'PY'
   import json
   from pathlib import Path

   path = Path.home() / '.pi/acp.json'
   if path.exists():
       data = json.loads(path.read_text())
       has_changes = False
       for role in data.get('delegate', {}).get('agents', {}).values():
           if role.get('model') in ('router/auto', 'router/auto-light'):
               del role['model']
               has_changes = True
       if has_changes:
           path.write_text(json.dumps(data, indent=2) + '\n')
   PY
   ```

3. 起動中の pi で `/model` を開き、実際に使うモデルを選ぶ。
4. pi を終了し、起動し直す。

## 確認

「完了チェック」を再実行する。pi の `/model` に `router/auto` と `router/auto-light` がないことを確かめる。

## 注意点

- 既存セッションには古いモデル選択が保存されている。再開時にルーターが見つからない場合は、`pi --model <provider>/<model-id> --resume` で起動する。
- DeepSeek の認証情報は削除しない。直接APIを手動で選ぶと従量課金になる。
- Go だけを使う場合は `opencode-go/<model-id>` を選ぶ。
