# gwscli と sentry-cli を mise で使う

- 日付: 2026-12-07

## 背景

Google Workspace の公式 CLI `gwscli` と Sentry の `sentry-cli` を標準ツールに追加した。`gwscli` は Google の配布バイナリを使う。コミュニティ版の `gws` とは別のツール。

## 前提

- `git pull` で dotfiles を更新済みであること。

## 完了チェック

両方のコマンドがバージョンを表示すれば適用済み。

```bash
gwscli version
sentry-cli --version
```

## 手順

1. `mise install` を実行する。2つの CLI だけ追加する場合は `mise --no-hooks install http:gwscli sentry-cli` を実行する。

## 確認

「完了チェック」のコマンドを実行する。

## 注意点

- `gwscli` の配布 URL にはバージョンがない。更新するときは `mise --no-hooks install --force http:gwscli` を実行する。
- ログインは自動化しない。Google Workspace に接続する場合は、[Google 公式の認証手順](https://developers.google.com/workspace/guides/workspace-cli#authentication)に従って端末ごとに設定する。
