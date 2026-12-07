# Ghostty の設定ディレクトリを削除する

- 日付: 2026-12-07

## 背景

ターミナルを Rex に置き換えた（[2026-12-07-ghostty-to-rex.md](2026-12-07-ghostty-to-rex.md)）ので、dotfiles から `.config/ghostty/` を削除した。`git pull` 後も `~/.config/ghostty` はリンク先のないシンボリックリンクとして残るため、手動で消す。

## 前提

- `git pull` で dotfiles を更新済みであること。

## 完了チェック

```bash
[ -e ~/.config/ghostty ] || [ -L ~/.config/ghostty ] || echo ok   # 期待: ok
```

## 手順

シンボリックリンクだけを消す。`-r` を付けたり、末尾に `/` を付けたりしない。

```bash
[ -L ~/.config/ghostty ] && rm ~/.config/ghostty
```

## 確認

完了チェックをもう一度実行する。

## 注意点・トラブルシュート

`~/.config/ghostty` がシンボリックリンクではなく実体のディレクトリの場合、dotfiles の管理外なので手順は何もしない。不要なら中身を確認してから手で消す。
