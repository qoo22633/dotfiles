# Rex に GitHub パネルを追加する

- 日付: 2026-12-09

## 前提

- [Rex の設定を dotfiles で管理する](2026-12-09-manage-rex-config.md)を適用済み。Rex サーバー側の端末で実行する。
- `node` と `gh` が使え、`gh auth status` が成功すること。GitLab で使う場合は `gh` の代わりに `glab` を使う。

## 完了チェック

```bash
rex keymap | grep -F github_panel
```

期待結果: `shift+cmd+g` に `github_panel` が割り当てられている。

## 手順

1. パネルを使う端末で、まだ取得していなければ [rex-extensions](https://github.com/luongnv89/rex-extensions/tree/main/github) をクローンする。

   ```bash
   rex_extensions="${XDG_CONFIG_HOME:-$HOME/.config}/rex/rex-extensions"
   git clone https://github.com/luongnv89/rex-extensions "$rex_extensions"
   ```

2. `rex config check` でエラーがないことを確かめ、`rex config reload` を実行する。
3. Rex で GitHub リポジトリを開き、`Cmd+Shift+G` で PR・Issue 一覧が開くことを確認する。

`github/install.js` は実行しない。パネルの読み込みとキー割り当ては、dotfiles の `.config/rex/init.lua` に設定済み。クローンしていない端末ではパネルだけが無効になる。
