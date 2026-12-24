# aerospace の tap を外す

- 日付: 2026-12-24
- 関連: fix/aerospace-untrusted-tap

## 背景

Homebrew が `nikitabobko/tap` を untrusted tap として拒否し、`nix-switch` が失敗した。`aerospace` は homebrew-cask 本体にあるため、tap をやめた。

## 前提

- dotfiles リポジトリが最新（`git pull` 済み）であること

## 完了チェック

```bash
brew tap | grep nikitabobko/tap   # 期待: 何も出力されない
```

## 手順

1. `brew untap nikitabobko/tap`
2. `./scripts/nix-switch.sh <host>`

## 確認

```bash
brew list --cask aerospace   # 期待: エラーなし
```

## 注意点・トラブルシュート

- untap すると tap 由来の aerospace が外れる場合は、switch で本体の cask が入り直す。
