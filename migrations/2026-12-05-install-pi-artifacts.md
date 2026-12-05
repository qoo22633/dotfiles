# Pi に @nicknisi/pi-artifacts を追加する

- 日付: 2026-12-05

## 背景

Pi が作った HTML をブラウザでプレビューし、コメントを Pi に返すために、ユーザー単位で `@nicknisi/pi-artifacts` を追加する。

## 前提

- Pi がインストール済みであること。

## 完了チェック

`pi list` の `User packages` に `npm:@nicknisi/pi-artifacts` があれば適用済み。

## 手順

1. `pi install npm:@nicknisi/pi-artifacts` を実行する。
2. 開いている Pi セッションでは `/reload` を実行するか、新しいセッションを開く。

## 確認

Pi で `/artifacts` がコマンド候補に表示されることを確認する。
