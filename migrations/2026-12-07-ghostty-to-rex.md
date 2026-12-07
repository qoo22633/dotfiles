# ターミナルを Ghostty から Rex に置き換える

- 日付: 2026-12-07

## 背景

Rex（https://www.superlogical.com/rex）は GUI アプリで mise Registry にないため、`Brewfile` に `cask "rex-app"` を追加し、`cask "ghostty"` を削除した。AeroSpace の `Option + I` も Rex だけを開くようにした。

`brew bundle install` は Brewfile から消えたパッケージを削除しないので、Ghostty は手動でアンインストールする。

## 前提

- `git pull` で dotfiles を更新済みで、`~/.Brewfile` が dotfiles の `Brewfile` にリンクされていること。
- macOS 15 以降であること。

## 完了チェック

```bash
brew list --cask rex-app >/dev/null && echo ok          # 期待: ok
brew list --cask ghostty >/dev/null 2>&1 || echo ok     # 期待: ok
```

## 手順

Ghostty の中で実行しないこと（アンインストール時に自分自身を消すことになる）。Rex か macOS 標準のターミナルで実行する。

```bash
brew bundle install --global
brew list --cask ghostty >/dev/null 2>&1 && brew uninstall --cask ghostty
```

## 確認

完了チェックをもう一度実行し、`/Applications/Rex.app` があり `/Applications/Ghostty.app` がないことを確かめる。

## 注意点・トラブルシュート

- 公式サイトから dmg で手動インストール済みの場合、`rex-app` のインストールが「既に存在する」で失敗する。`/Applications/Rex.app` を削除してから手順を再実行する。
- `--zap` は付けない。`.config/ghostty/` の削除は [2026-12-07-remove-ghostty-config.md](2026-12-07-remove-ghostty-config.md) で行う。
