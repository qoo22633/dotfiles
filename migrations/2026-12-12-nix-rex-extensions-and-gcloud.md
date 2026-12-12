# Rex 拡張・rexdiff・gcloud-cli・yab CLI の宣言管理へ移行

- 日付: 2026-12-12
- 関連: `feat/nix-rex-extensions-gcloud-yab`

## 背景

手動 `git clone` や手動バイナリ配置で管理していた Rex 拡張（`rex-extensions`, `rex-worktrunk`, `rexdiff`）、全端末共通の `gcloud-cli`、および個人端末の `yab` CLI ラッパーを Nix Flakes + mise の宣言管理へ統一した。

- `rex-extensions` / `rex-worktrunk`: `flake.nix` の `inputs`（`flake = false`）として `flake.lock` で固定し、`home-manager` が `~/.config/rex/` に配置
- `rexdiff`: バイナリを mise（`github:rednafi/rexdiff`）、設定ファイル（`rexdiff.lua`）を dotfiles + `home-manager` で管理
- `gcloud-cli`: `nix/modules/darwin/homebrew.nix` の全端末共通 `casks` に追加
- `yab` CLI: `nix/modules/home/profiles/private.nix` で `~/.local/bin/yab` を配置

## 前提

- dotfiles リポジトリが最新（`git pull` 済み）であること

## 完了チェック

以下がすべて期待どおりなら適用済み。手順は不要。

```bash
readlink ~/.config/rex/rex-extensions | grep -q '/nix/store/'   # 期待: 終了コード 0
readlink ~/.config/rex/rex-worktrunk | grep -q '/nix/store/'    # 期待: 終了コード 0
readlink ~/.config/rex/rexdiff.lua | grep -q '/nix/store/'      # 期待: 終了コード 0
brew list --cask gcloud-cli >/dev/null 2>&1                     # 期待: 終了コード 0
which rexdiff | grep -q '/mise/shims/rexdiff'                   # 期待: 終了コード 0
```

## 手順

1. 既存の手動 clone 済み Rex 拡張ディレクトリ・手動 `rexdiff.lua`（および個人端末の手動 `~/.local/bin/yab`）があれば削除するか、`nix-switch` 時に `*.before-home-manager` へ退避させる。

```bash
rm -rf ~/.config/rex/rex-extensions ~/.config/rex/rex-worktrunk ~/.config/rex/rexdiff.lua
```

2. `nix-darwin` + `home-manager` を適用する（`<host>` は `private-macbook` / `work-macbook` / `private-macmini`）。

```bash
./scripts/nix-switch.sh <host>
```

3. `mise` で `rexdiff` を入れ、旧手動バイナリがあれば消して `rexdiff_toggle.lua` のパスを mise 版に更新する。

```bash
mise install
rm -f ~/.local/bin/rexdiff
rexdiff install
rex config check && rex config reload
```

## 確認

```bash
ls -la ~/.config/rex/
which rexdiff                     # 期待: ~/.local/share/mise/shims/rexdiff
rex keymap | grep -E 'github_panel|worktree|rexdiff_toggle'
brew list --cask gcloud-cli
# private 端末のみ:
readlink ~/.local/bin/yab         # 期待: /nix/store/...
```

## 注意点・トラブルシュート

- `rexweb` は Swift による `RexWeb.app` のローカルビルドを伴うため、従来どおり `migrations/2026-12-09-install-rexweb.md` の手順で導入する。
- `*.before-home-manager` に退避された旧ファイルが残っていれば、動作確認後に削除して問題ない。
