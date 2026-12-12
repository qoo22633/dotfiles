# difit を削除する

- 日付: 2026-12-13

## 背景

使っていない `difit` を mise の設定から削除した。Zsh の略語とエイリアス、Claude Code の `/difit` コマンドも削除した。Git の `delta` は変更しない。

## 前提

- dotfiles リポジトリを更新済みであること。

## 完了チェック

```bash
mise ls --installed npm:difit                  # 期待: バージョンが表示されない
zsh -ic 'alias dp'                              # 期待: dp が表示されない
rg -n 'difit' ~/.config/zsh-abbr/user-abbreviations  # 期待: 一致なし
ls -d ~/.claude/commands/difit.md               # 期待: ファイルが存在しない
```

## 手順

1. `mise ls --installed npm:difit` にバージョンが表示される場合は、`mise uninstall --all npm:difit` を実行する。
2. Zsh の設定または Claude Code のコマンドが残っている場合は、dotfiles リポジトリで `./scripts/nix-switch.sh <host>` を実行する。`<host>` はこの端末のプロファイル名に置き換える。
3. ターミナルと Claude Code を起動し直し、完了チェックを再実行する。
