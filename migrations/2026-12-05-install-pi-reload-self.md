# pi に pi-reload-self を導入する

- 日付: 2026-12-05
- 関連: https://pi.dev/packages/pi-reload-self

## 背景

エージェントが pi の拡張をリロードし、同じセッションで作業を続けられるようにする。
最初の端末では `pi install npm:pi-reload-self` で v0.1.1 をインストールした。
パッケージ設定は Git 管理外の `~/.pi/agent/settings.json` に保存されるため、他の端末でも導入が必要。

## 前提

- pi がインストール済みであること。最初の端末の pi は 1.5.2

## 完了チェック

```bash
pi list
```

User packages に `npm:pi-reload-self` とインストール先が表示されれば適用済み。

## 手順

1. 個人用のパッケージとしてインストールする。再実行しても設定は重複しない。

   ```bash
   pi install npm:pi-reload-self
   ```

2. pi で `/reload` を実行するか、pi を再起動する。

## 確認

1. `pi list` で User packages に `npm:pi-reload-self` があることを確認する。
2. リロード後、エージェントが使えるツールに `pi_extension_dev_reload_self` があることを確認する。

## 注意点・トラブルシュート

- リロードで拡張のメモリ内の状態、タイマー、監視処理がリセットされることがある。
- ツールの実行には `continuation_prompt` と `confirm_state_loss: true` が必要。
- 自動リロードに対応しない環境では、入力欄に設定される `/pi-reload-self-run ...` を手動で送信する。
- 解除する場合は `pi remove npm:pi-reload-self` を実行し、pi を再起動する。
