# Rex の設定を dotfiles で管理する

- 日付: 2026-12-09

## 背景

端末ごとに置いていた Rex のキーバインドを `.config/rex/init.lua` に揃える。リンク対象は `init.lua` だけ。

## 前提

- `git pull` 済みで、Rex をインストールしていること。
- `REX_CONFIG` で読み込み先を変更している場合は、先に Rex サーバーの設定を確認すること。

## 完了チェック

dotfiles リポジトリのルートで実行する。

```bash
test "$(readlink "${XDG_CONFIG_HOME:-$HOME/.config}/rex/init.lua")" = "$PWD/.config/rex/init.lua" && rex config check
```

期待結果: 終了コードが `0` で、`bindings:` が 2 件以上と表示される。

## 手順

1. 既存の `init.lua` に残したい設定があれば、リンク作成前に確認する。`mise run link` は既存ファイルを `~/.dotfiles_backup/` に退避してからリンクを作る。
2. dotfiles リポジトリのルートで `mise run link` を実行する。
3. 完了チェックを実行し、Rex サーバーが動いている端末で `rex config reload` を実行する。

## 確認

Rex の端末で、`Cmd+↑` と `Cmd+↓` がページスクロールになることを確認する。
