# Rex に rex-worktrunk を追加する

- 日付: 2026-12-09

## 前提

- [Rex の設定を dotfiles で管理する](2026-12-09-manage-rex-config.md)を適用済み。Rex サーバー側の端末で実行する。
- ログインシェルの `PATH` に `wt` 0.60 以上、`fzf`、`jq` があること。Rex のパレットで候補を表示するにはサーバー API revision 17 以上が必要。

## 完了チェック

```bash
rex keymap | grep -E '^shift\+cmd\+b +worktree +'
```

期待結果: `shift+cmd+b` に `worktree` が割り当てられている。

## 手順

1. プラグインを使う端末で、まだ取得していなければ [rex-worktrunk](https://github.com/haxybaxy/rex-worktrunk) をクローンする。

   ```bash
   git clone https://github.com/haxybaxy/rex-worktrunk "${XDG_CONFIG_HOME:-$HOME/.config}/rex/rex-worktrunk"
   ```

2. `rex config check` が成功したら `rex config reload` を実行する。読み込みとキー割り当ては `.config/rex/init.lua` に設定済み。
3. Git リポジトリ内の Rex ペインで `Cmd+Shift+B` を押し、候補が表示されることを確認する。削除する場合はコマンドパレットの **Worktree: remove…** を使う。

既存 worktree の切り替えは、対応する Rex のパレットから Remote Control なしで使える。作成や削除、または fzf 画面から別セッションを表示するときに Remote Control を求められたら、必要に応じて **Rex → Settings → Rex Server → Remote Control** を有効にする。
