# Rex に rexdiff を追加する

- 日付: 2026-12-09

## 前提

- [Rex の設定を dotfiles で管理する](2026-12-09-manage-rex-config.md)を適用済み。Rex サーバー側の Mac で実行する。
- `gh` が使え、`gh auth status` が成功すること。
- rexdiff を使う端末だけに適用する。未導入の端末では、Rex は rexdiff を読み込まない。

## 完了チェック

```bash
rexdiff --version
rex keymap | grep -F rexdiff_toggle
```

期待結果: バージョンが表示され、`alt+cmd+r` に `rexdiff_toggle` が割り当てられている。

## 手順

1. `rexdiff` が未導入なら、[v0.5.3 の公式リリース](https://github.com/rednafi/rexdiff/releases/tag/v0.5.3)から取得し、SHA-256 を照合して `~/.local/bin` に置く。

   ```bash
   (
     set -eu
     case "$(uname -m)" in
       arm64) arch=arm64; digest=1e00875af662d294e618159e1c741d2c9da9d5ec3066ee3b6a0417faddfe1a62 ;;
       x86_64) arch=amd64; digest=2580f7640a69d85150580f916fe14d6daf1a8afbebaeb3688320ad875e460604 ;;
       *) exit 1 ;;
     esac
     stage=$(mktemp -d)
     asset="rexdiff-v0.5.3-darwin-$arch.tar.gz"
     gh release download v0.5.3 --repo rednafi/rexdiff --pattern "$asset" --dir "$stage"
     printf '%s  %s\n' "$digest" "$stage/$asset" | shasum -a 256 -c -
     tar -xzf "$stage/$asset" -C "$stage" rexdiff
     mkdir -p "$HOME/.local/bin"
     install -m 0755 "$stage/rexdiff" "$HOME/.local/bin/rexdiff"
   )
   ```

2. `rexdiff install` を実行する。dotfiles の `init.lua` に読み込み行があるため、インストーラーはそのファイルを書き換えない。
3. `rex config check` が成功したら `rex config reload` を実行し、完了チェックを実行する。Rex で Git リポジトリ内のペインを選び、`Option+Cmd+R` で差分ペインが開くことを確認する。
