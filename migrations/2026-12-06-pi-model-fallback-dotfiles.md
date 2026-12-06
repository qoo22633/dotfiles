# pi-model-fallback の設定を dotfiles 管理にする

- 日付: 2026-12-06
- 関連: [pi-model-fallback の導入](2026-12-05-pi-model-fallback.md)

## 背景

`~/.pi/agent/model-fallback/config.json` は各端末で手作業により作っていたため、ルールの変更が他端末に伝わらず、端末ごとに挙動がずれていた。秘匿情報を含まない設定なので dotfiles に置き、`mise run link` でリンクする。

同時に Codex の 429 に対する `cooldownMs` を 65 分（`3900000`）にした。従来は既定の 72 時間が適用され、ChatGPT の 5 時間ローリング枠の上限（`You have hit your ChatGPT usage limit (plus plan). Try again in ~58 min.`）でも 3 日間 Codex に戻らなかった。この文言は拡張がクォータ枯渇として扱い（`usage limit` を含むため）、本文中の `~N min` は読まれないため、ルール側で明示的に上書きする。

## 前提

- dotfiles リポジトリが最新（`git pull` 済み）で `mise install` 実行済みであること
- `pi-model-fallback` がインストール済みであること（`pi install npm:pi-model-fallback@0.6.2`）

## 完了チェック

以下がすべて期待どおりなら適用済み。手順は不要。

```bash
[[ -L ~/.pi/agent/model-fallback/config.json ]] \
  && [[ "$(readlink ~/.pi/agent/model-fallback/config.json)" == "$HOME/ghq/github.com/qoo22633/dotfiles/home/.pi/agent/model-fallback/config.json" ]] \
  && python3 -c "
import json, pathlib
c = json.loads((pathlib.Path.home() / '.pi/agent/model-fallback/config.json').read_text())
assert c['rules'][0]['cooldownMs'] == 3900000
print('OK')
"
# 期待: OK
```

## 手順

1. `mise run link` を実行する。`~/.pi/agent/model-fallback/config.json` が dotfiles へのリンクになり、既存のファイルは `~/.dotfiles_backup/<timestamp>/` に退避される。

2. `~/.pi/agent/model-fallback/state.json` に Codex の古い persistent entry が残っている場合は消す（消さないと 72 時間の cooldown がそのまま効き続ける）。Pi 上で `/model-fallback:reset` を実行するか、次を実行する。

   ```bash
   [[ -f ~/.pi/agent/model-fallback/state.json ]] \
     && printf '{\n  "version": 1,\n  "entries": []\n}\n' > ~/.pi/agent/model-fallback/state.json
   ```

3. Pi を終了し、新しく起動する。

## 確認

```bash
ls -la ~/.pi/agent/model-fallback/   # 期待: config.json が -> ...dotfiles/... のリンク、state.json は通常ファイル
```

Pi 上で `/model-fallback:status` を実行し、`Rules: 1`、`Persistent entries: 0` が表示されることを確認する。

## 注意点・トラブルシュート

- `state.json` は端末ごとの実行時データなのでリンクしない。`model-fallback/` ディレクトリごとリンクすると他端末の cooldown 状態を共有してしまうため、`config.json` だけをファイル単位で管理している。
- `model_fallback_config save` はシンボリックリンクを通して書き込むため、Pi 上で設定を保存すると dotfiles 側のファイルが書き換わる。保存後は `git status` で差分を確認し、意図した変更ならコミットする。
- ChatGPT の週次上限に達した場合は 65 分おきに 1 回 Codex を試して失敗する（すぐ DeepSeek Flash に戻る）。Codex の枠が回復して手動で戻したいときは `/model-fallback:reset` を使う。
