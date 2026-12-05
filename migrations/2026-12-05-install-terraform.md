# Terraform CLI を mise で使う

- 日付: 2026-12-05

## 背景

Terraform CLI を `.config/mise/config.toml` に追加した。この端末では Homebrew 版を削除せず、mise 版を有効にした。

## 前提

- `git pull` で dotfiles を更新済みで、`~/.config/mise` が dotfiles の `.config/mise` にリンクされていること。

## 完了チェック

Terraform のバージョンをプロジェクトで上書きしていないディレクトリで実行する。

```bash
mise current terraform   # 期待: mise で有効なバージョンを表示
terraform version       # 期待: 同じバージョンを表示
```

## 手順

```bash
mise install terraform
```

## 確認

完了チェックをもう一度実行する。`terraform version` が Homebrew 版を表示する場合は、新しいシェルで再確認する。

## 注意点・トラブルシュート

既存の Homebrew 版を削除する必要はない。プロジェクトで Terraform のバージョンが指定されている場合は、その指定に従う。
