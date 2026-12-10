# Pi に pi-advisor を追加する

- 日付: 2026-12-10
- 関連: [pi-advisor](https://pi.dev/packages/pi-advisor)

## 背景

Pi が作業方針や行き詰まりの切り分けを別モデルに相談できるようにする。最初の端末では `pi-advisor` 0.3.0 をユーザー設定に追加した。既存のモデルとフォールバック設定は変更していない。

## 前提

- Pi がインストール済みであること。

## 完了チェック

```bash
pi list | grep -F 'npm:pi-advisor@0.3.0'
```

`User packages` に `npm:pi-advisor@0.3.0` が表示されれば適用済み。

## 手順

1. `pi install npm:pi-advisor@0.3.0` を実行する。
2. Pi を開き直して `/advisor` を実行し、設定が表示されることを確認する。

## 注意点

- 新規インストール直後は無効。利用を始めるときは `pi --list-models` で利用可能なモデルを確認し、`/advisor on provider/model` で相談先を指定する。
- 有効にすると Pi が自動で相談することがある。相談時は会話やツール実行結果の一部が選択したモデルのプロバイダーに送信され、その利用枠を消費する。停止するには `/advisor off` を実行する。
