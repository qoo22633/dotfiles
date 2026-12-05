# GPT をメイン、Go の DeepSeek を子と切替先にする

- 日付: 2026-12-05

## 背景

自作ルーターの代わりに `pi-model-fallback` を使う。メインは Codex の契約枠、子エージェントは OpenCode Go の DeepSeek Flash を使う。Codex の利用制限エラー（429）が出たら Go へ切り替えて会話を継続する。Go から別の課金先への切替ルールは作らない。

## 前提

- [旧ルーターの削除](2026-12-05-remove-pi-quota-router.md) が完了していること。
- Pi 1.1 以降で Codex と OpenCode Go にログイン済みであること。
- Go の Extra Usage は Console で OFF にする。

## 手順

1. `pi install npm:pi-model-fallback@0.6.2` を実行する。
2. `~/.pi/agent/settings.json` の既存設定を残し、次の2項目を設定する。

   ```json
   "defaultProvider": "openai-codex",
   "defaultModel": "gpt-6.1-sol"
   ```

3. `~/.pi/agent/model-fallback/config.json` を作成する。

   ```json
   {
     "version": 1,
     "enabled": true,
     "autoRetry": true,
     "rules": [{
       "name": "codex-to-opencode-go",
       "matchProviders": ["openai-codex"],
       "statuses": [429],
       "fallback": {"provider": "opencode-go", "model": "deepseek-v4.1-flash"}
     }]
   }
   ```

4. `~/.pi/acp.json` の `delegate.agents` で `researcher`、`reviewer`、`worker`、`planner`、`oracle` の `model` をすべて `opencode-go/deepseek-v4.1-flash` にする。他の設定は残す。
5. `~/.pi/agent/pstack-models.md` の子エージェントの各役割を同じモデルにする。`pi models:` の `opus`、`fable`、`sonnet`、`haiku` もこのモデルに割り当てる。一般の Agent 呼び出しでもモデルを明示する。
6. Pi を終了し、新しく起動する。既存セッションを再開する場合は `/model` で `openai-codex/gpt-6.1-sol` を選ぶ。

## 完了チェック

```bash
python3 - <<'PY'
import json
from pathlib import Path
root = Path.home() / '.pi'
s = json.loads((root / 'agent/settings.json').read_text())
assert (s['defaultProvider'], s['defaultModel']) == ('openai-codex', 'gpt-6.1-sol')
assert 'npm:pi-model-fallback@0.6.2' in s['packages']
c = json.loads((root / 'agent/model-fallback/config.json').read_text())
assert c['enabled'] and c['autoRetry']
assert c['rules'] == [{'name': 'codex-to-opencode-go', 'matchProviders': ['openai-codex'], 'statuses': [429], 'fallback': {'provider': 'opencode-go', 'model': 'deepseek-v4.1-flash'}}]
a = json.loads((root / 'acp.json').read_text())
for name in ('researcher', 'reviewer', 'worker', 'planner', 'oracle'):
    assert a['delegate']['agents'][name]['model'] == 'opencode-go/deepseek-v4.1-flash'
print('OK')
PY
```

Pi の `/model-fallback:status` で `enabled`、`Auto retry: enabled`、`Rules: 1` が表示されることも確認する。

## 注意点

- Codex の枠が回復して手動で戻したい場合は `/model-fallback:reset` を使う。再起動後など元モデルの記憶がない場合は、続けて `/model` で GPT を選ぶ。
- Extra Usage の設定や実際の利用上限到達は、上の完了チェックでは確認しない。
