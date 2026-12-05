# pi に pi-vim を導入する

- 日付: 2026-12-05
- 関連: https://github.com/lajarre/pi-vim

## 背景

pi の入力欄で Vim のモード切り替え・移動・編集を使うため、`pi-vim` を導入する。
最初の端末では `pi install npm:pi-vim` で v0.16.0 をインストールした。
パッケージ設定は Git 管理外の `~/.pi/agent/settings.json` に保存されるため、他の端末でも導入が必要。

## 前提

- pi がインストール済みであること
- `@earendil-works/pi-tui` が 1.0.0 以上であること。最初の端末の pi は 1.5.2

## 完了チェック

```bash
pi list
```

User packages に `npm:pi-vim` とインストール先が表示されれば適用済み。

## 手順

1. 個人用のパッケージとしてインストールする。再実行しても設定は重複しない。

   ```bash
   pi install npm:pi-vim
   ```

2. pi を再起動する。

## 確認

1. `pi list` で User packages に `npm:pi-vim` があることを確認する。
2. pi の入力欄で `Esc` を押し、`NORMAL` 表示になることを確認する。
3. `i` を押し、`INSERT` 表示に戻って文字を入力できることを確認する。

## 注意点・トラブルシュート

- 初期状態は INSERT。`Esc` で NORMAL、`i` で INSERT、`v` で VISUAL に切り替わる。
- NORMAL で再度 `Esc` を押すと pi にキーが渡り、既定の設定ではエージェントの処理を中断する。
- 既定ではヤンク・削除した内容を OS のクリップボードにも書き込む。
- 解除する場合は `pi remove npm:pi-vim` を実行し、pi を再起動する。
