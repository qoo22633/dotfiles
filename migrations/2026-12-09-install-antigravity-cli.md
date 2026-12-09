# Google Antigravity CLI を mise で使う

- 日付: 2026-12-09

## 背景

Google Antigravity CLI（`agy`）を mise の標準ツールに追加した。

## 前提

- `git pull` で dotfiles を更新済みであること。

## 完了チェック

`mise exec -- agy --version` がバージョンを表示すれば適用済み。

## 手順

1. `mise --no-hooks install antigravity-cli` を実行する。

## 確認

「完了チェック」のコマンドを実行する。

## 注意点

- インストールではログインしない。初回は `agy` を起動し、画面の案内に従ってログインする。
