# 共通 GUI アプリを Homebrew Cask で管理する

- 日付: 2026-12-12
- 関連: `feat/nix-common-casks`

## 背景

全端末で使う GUI アプリ（Chrome / Notion / Obsidian / Raycast / Slack / TablePlus）を
`nix/modules/darwin/homebrew.nix` の `casks` に追加した。

公式サイトから直接入れたアプリが `/Applications` にあると、`nix-switch` の中で走る `brew bundle` が
「すでに App がある」エラーで失敗する。nix-darwin の cask 設定には adopt のオプションがないため、
既存のアプリは先に `brew install --cask --adopt` で Homebrew の管理下に取り込む。
adopt はアプリを置き換えず、そのまま Homebrew に登録するだけ（自動更新で cask より新しい版でも取り込める）。

## 前提

- dotfiles リポジトリが最新（`git pull` 済み）であること

## 完了チェック

以下がすべて期待どおりなら適用済み。手順は不要。

```bash
for c in google-chrome notion obsidian raycast slack tableplus; do brew list --cask "$c" &>/dev/null || echo "未管理: $c"; done  # 期待: 何も出力されない
```

## 手順

1. すでに入っているアプリを Homebrew に取り込む（入っていないものはスキップされ、手順 2 でインストールされる）。

```bash
while read -r cask app; do
  if [ -d "/Applications/$app.app" ] && ! brew list --cask "$cask" &>/dev/null; then
    brew install --cask --adopt "$cask"
  fi
done <<'EOF'
google-chrome Google Chrome
notion Notion
obsidian Obsidian
raycast Raycast
slack Slack
tableplus TablePlus
EOF
```

2. `nix-darwin` を適用する（`<host>` は `private-macbook` / `work-macbook` / `private-macmini`）。

```bash
./scripts/nix-switch.sh <host>
```

## 確認

```bash
brew list --cask   # 期待: google-chrome notion obsidian raycast slack tableplus が含まれる
```

## 注意点・トラブルシュート

- Mac App Store から入れたアプリは adopt できない。App Store 版を削除してから手順 2 を実行する。
- 端末固有のアプリ（社用だけのアプリ等）は `~/.config/dotfiles-local/flake.nix` の `darwinModule` に `homebrew.casks` として書き、同じように adopt してから適用する。
