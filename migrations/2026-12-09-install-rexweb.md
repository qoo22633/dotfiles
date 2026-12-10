# Rex に WebKit ブラウザペインを追加する

- 日付: 2026-12-09

## 前提

- [Rex の設定を dotfiles で管理する](2026-12-09-manage-rex-config.md)を適用済み。
- Rex を使う macOS 14 以降の端末で実行する。 `rex version` と `xcode-select -p` が成功し、`jq` が PATH にあること。必要に応じて `xcode-select --install` または `brew install jq` を実行する。

## 完了チェック

```bash
rexweb doctor
rex keymap | grep -F rexweb_open
```

期待結果は、doctor が成功し、Option+Shift+Cmd+B に `rexweb_open` が割り当てられていること。

## 手順

1. dotfiles の更新を適用し、[rexweb](https://github.com/acoyfellow/rexweb) をまだ取得していなければクローンする。

   ```bash
   git clone https://github.com/acoyfellow/rexweb "$HOME/rexweb"
   ```

2. Rex を起動し、インストーラーを実行する。RexWeb.app と CLI、Rex 用の Lua モジュールがインストールされる。設定の読み込みは dotfiles の `init.lua` が行う。

   ```bash
   (cd "$HOME/rexweb" && ./install.sh)
   rex config check && rex config reload
   ```

3. 完了チェックを実行し、Rex のターミナルペインで Option+Shift+Cmd+B を押してブラウザペインが開くことを確認する。コマンドパレットの **Open Browser Pane** や `rexweb open example.com` からも開ける。
