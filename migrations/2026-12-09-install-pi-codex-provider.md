# Pi に pi-codex-provider を追加する

- 日付: 2026-12-09
- 関連: [pi-codex-provider の npm ページ](https://www.npmjs.com/package/@howaboua/pi-codex-provider)

## 背景

既存の Codex ログインを使い、Pi で利用枠とキャッシュの状態を確認する。モデルが使うツールは変えないため、`pi-codex-conversion` は追加しない。

## 前提

- Pi 1.8.0 以上と Node.js 22.19 以上を使用していること。
- Pi で Codex にログイン済みであること。

## 完了チェック

```bash
pi list | grep -F 'npm:@howaboua/pi-codex-provider@0.0.1'
```

パッケージが表示されたら適用済み。表示されなければ、次の手順に進む。

## 手順

1. `pi install npm:@howaboua/pi-codex-provider@0.0.1` を実行する。
2. 開いている Pi で `/reload` を実行するか、Pi を起動し直す。

## 確認

Pi で `/codex-provider` を実行し、設定画面が開くことを確認する。

## 注意点

- Codex の利用制限時に OpenCode Go へ切り替える設定は変更しない。切り替え先でも会話の要約を使えるよう、圧縮方式は既定の `Pi summary` のままにする。
