# Pi のメインモデルを OpenCode Go の DeepSeek Flash に移行する

- 日付: 2026-12-20
- 関連: [旧モデル分担の設定](2026-12-05-pi-model-fallback.md), [pi-codex-provider の導入](2026-12-09-install-pi-codex-provider.md)

## 背景

ChatGPT サブスク（`openai-codex`）の解約に伴い、Pi のメインモデルを OpenCode Go の `deepseek-v4.1-flash` に統一する。Codex 前提のフォールバック（`pi-model-fallback`）、Codex プロバイダー拡張（`pi-codex-provider`）、およびステータスラインの Codex 利用枠表示を削除する。

## 前提

- dotfiles リポジトリが最新（`git pull` 済み）であること
- 個人プロファイル端末（`private-macbook` / `private-macmini`）で Pi が導入済みであり、OpenCode Go にログイン済みであること

## 完了チェック

以下がすべて期待どおりなら適用済み。手順は不要。

```bash
python3 - <<'PY'
import json
from pathlib import Path

root = Path.home() / '.pi'
s = json.loads((root / 'agent/settings.json').read_text())
assert (s.get('defaultProvider'), s.get('defaultModel')) == ('opencode-go', 'deepseek-v4.1-flash')
pkgs = s.get('packages', [])
assert not any('pi-model-fallback' in p or 'pi-codex-provider' in p for p in pkgs), pkgs
assert not (root / 'agent/model-fallback/config.json').exists()
assert not (Path.home() / '.cache/pi/codex-rate-limits.json').exists()
print('OK')
PY
```

## 手順

1. Nix 設定を反映し、`AGENTS.md`・`statusline.ts` の更新と `model-fallback/config.json` リンクの削除を適用する。

   ```bash
   mise run nix-switch <host>
   ```

2. 不要になった Pi パッケージを削除する（入っていない場合はスキップされる）。

   ```bash
   pi remove npm:@howaboua/pi-codex-provider@0.0.1 || true
   pi remove npm:pi-model-fallback@0.6.2 || true
   ```

3. `~/.pi/agent/settings.json` の既存設定を保ったまま、デフォルトモデルを OpenCode Go の DeepSeek Flash に変更する。

   ```json
   "defaultProvider": "opencode-go",
   "defaultModel": "deepseek-v4.1-flash"
   ```

4. Codex 用のキャッシュと `model-fallback` の状態ファイルを削除する。

   ```bash
   rm -f ~/.cache/pi/codex-rate-limits.json ~/.pi/agent/model-fallback/state.json
   rmdir ~/.pi/agent/model-fallback 2>/dev/null || true
   ```

5. Pi を起動し直し、必要なら `/logout` で `openai-codex` の認証を解除する。`pi-advisor` を有効にしていた場合は `/advisor` で相談先を確認する。

## 確認

```bash
pi list
ls -la ~/.pi/agent/extensions/ ~/.pi/agent/extensions/lib/
```

Pi を起動し、フッターが 3 行（`📂` / `🧠 │ 💪 (opencode-go) deepseek-v4.1-flash` / `⏳ │ 🗓️`）で表示されることを確認する。

## 注意点・トラブルシュート

- 既存の Pi セッションを再開する場合、セッション側で前のモデルを記憶していることがあるため `/model` で `opencode-go/deepseek-v4.1-flash` を選び直す。
- `~/.pi/acp.json` と `~/.pi/agent/pstack-models.md` はすでに `opencode-go/deepseek-v4.1-flash` になっているため、そのまま利用できる。
