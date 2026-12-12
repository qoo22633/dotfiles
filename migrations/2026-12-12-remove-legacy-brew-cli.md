# Brewfile 廃止で残った Homebrew の CLI を削除する

- 日付: 2026-12-12
- 関連: `fix/aerospace-nix-borders`

## 背景

Phase 3 で `Brewfile` を削除したが、`homebrew.nix` は `cleanup = "none"` のため、
`Brewfile` で入れた `mise` / `git` / `openssl@3` / `borders` は Homebrew に残り続ける。
これらは Nix（`packages.nix` / `programs.git` / `pkgs.jankyborders`）で入るようになったので重複している。

また AeroSpace は GUI アプリの PATH（`/opt/homebrew/bin` は含むが Nix のパスは含まない）で
`borders` を探していたため、Homebrew 版を消すと borders が起動しなくなる。
`aerospace.toml` で Nix 版を絶対パス（`/run/current-system/sw/bin/borders`）で起動するよう変更した。

## 前提

- dotfiles リポジトリが最新（`git pull` 済み）であること
- Phase 3（`migrations/2026-12-12-nix-home-manager-phase3.md`）が完了していること

## 完了チェック

以下がすべて期待どおりなら適用済み。手順は不要。

```bash
grep -q '/run/current-system/sw/bin/borders' ~/.config/aerospace/aerospace.toml  # 期待: 終了コード 0
for f in mise git openssl@3 borders; do brew list --formula "$f" &>/dev/null && echo "残っている: $f"; done  # 期待: 何も出力されない
```

## 手順

1. `nix-darwin` + `home-manager` を適用し、新しい `aerospace.toml` を配置する（`<host>` は `private-macbook` / `work-macbook` / `private-macmini`）。

```bash
./scripts/nix-switch.sh <host>
```

2. 重複している Homebrew の CLI を削除する（入っていないものはエラーになるだけなので 1 つずつ実行する）。

```bash
for f in mise git openssl@3 borders; do brew uninstall --formula "$f" || true; done
brew untap FelixKratz/formulae || true
```

3. 実行中の borders を Nix 版に入れ替える（次回ログイン時は AeroSpace が Nix 版を起動する）。

```bash
pkill -x borders; /run/current-system/sw/bin/borders &>/dev/null & disown
```

## 確認

```bash
which -a mise git borders   # 期待: Homebrew（/opt/homebrew/bin）のものが出てこない
pgrep -fl borders           # 期待: borders が動いている
```

## 注意点・トラブルシュート

- 端末固有の Homebrew パッケージは `~/.config/dotfiles-local/flake.nix` の `darwinModule` に `homebrew.brews` / `homebrew.casks` として書く（public リポジトリには書かない）。
