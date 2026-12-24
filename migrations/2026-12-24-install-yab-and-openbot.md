# yab と OpenBot を Nix 管理に追加する

- 日付: 2026-12-24
- 関連: `feat/private-apps-yab-openbot`

## 背景

個人端末で使っていた yab と OpenBot が Nix 管理外だった。

- yab: アプリ本体は手動インストールだった（Nix は `~/.local/bin/yab` の CLI ラッパーだけを配置）。
  Homebrew cask `yab` があるため、private プロファイルの端末（private-macbook / private-macmini）向けに
  `nix/modules/darwin/homebrew.nix` の `homebrew.casks` へ追加した。cask が
  `/opt/homebrew/bin/yab` の CLI ラッパーも配置するので、`~/.local/bin/yab` の自作ラッパーは廃止した。
- OpenBot: Homebrew cask が存在しない（upstream の issue #26499 で要望中）。Home Manager の activation で
  `/Applications/OpenBot.app` が無いときだけ公式サイト（`https://openbot.run/download/macos/latest`）から
  DMG を取得して配置する。アプリ内蔵の自動更新に任せるため、導入済みなら上書きしない。

## 前提

- dotfiles リポジトリが最新（`git pull` 済み）であること
- private プロファイル端末（private-macbook / private-macmini）が対象。work-macbook ではこの手順は不要

## 完了チェック

以下がすべて期待どおりなら適用済み。手順は不要。

```bash
brew list --cask yab &>/dev/null && echo managed || echo unmanaged   # 期待: managed（private 端末のみ）
test -d /Applications/OpenBot.app && echo installed || echo missing  # 期待: installed（private 端末のみ）
```

## 手順

1. すでに yab が `/Applications` にある端末は Homebrew に取り込む（無い端末はスキップされ、手順 3 で入る）。

```bash
if [ -d /Applications/yab.app ] && ! brew list --cask yab &>/dev/null; then
  brew install --cask --adopt yab
fi
```

2. 廃止したラッパーが残っていれば消す（`/opt/homebrew/bin/yab` は cask が配置する）。

```bash
rm -f ~/.local/bin/yab
```

3. `nix-darwin` を適用する（OpenBot は未導入ならこのとき配置される）。

```bash
./scripts/nix-switch.sh <host>
```

## 確認

```bash
which yab && brew list --cask yab
test -d /Applications/OpenBot.app && echo OpenBot installed
```

## 注意点・トラブルシュート

- adopt をせずに適用すると、既存の `/Applications/yab.app` が邪魔をして `brew bundle` が失敗する
- OpenBot の初回ダウンロードは約 300MB。インストール済みなら activation では何もしない
- OpenBot のインストールに失敗すると `nix-switch` も失敗する。ネットワークを確認して再実行する
- OpenBot はアプリ自身が自動更新するため、Nix のロールバックでは古い版には戻らない
