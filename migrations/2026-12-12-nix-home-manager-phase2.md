# home-manager 導入と安定 CLI の Nix 移行（Phase 2）

- 日付: 2026-12-12
- 関連: `feat/nix-home-manager-phase2`

## 背景

安定 CLI ツール・Zsh・Git（+ delta）・環境変数・エイリアスを `home-manager` 管理へ移行し、`private` / `work` プロファイルで設定を切り替えられるようにした。
既存の mise 環境から移行する場合、`~/.config/dotfiles-local/flake.nix` の `gitEmail` 設定、`nix-switch` の再適用、および mise 側に残った旧バイナリ・shims の削除が必要になる。

## 前提

- dotfiles リポジトリが最新（`git pull` 済み）であること
- Phase 1（Determinate Nix 導入と `~/.config/dotfiles-local/flake.nix` の作成）が完了していること

## 完了チェック

以下がすべて期待どおりなら適用済み。手順は不要。

```bash
readlink ~/.zshrc | grep -q '/nix/store/'        # 期待: 終了コード 0
readlink ~/.config/git/config | grep -q '/nix/store/'  # 期待: 終了コード 0
which nvim | grep -q '/etc/profiles/per-user/'   # 期待: 終了コード 0
git config user.email | grep -vq 'example@example.com' # 期待: 終了コード 0（端末の正しい email）
```

## 手順

1. `~/.config/dotfiles-local/flake.nix` を開き、`gitEmail` をこの端末用のメールアドレス（個人用 / 社用）に更新する。必要に応じて `homeModule` に端末固有の非公開設定（`CLAUDE_DAILY_LOG_VAULT` 等）を追記する。

2. `nix-darwin` + `home-manager` を適用する（`<host>` は `private-macbook` / `work-macbook` / `private-macmini`）。

```bash
./scripts/nix-switch.sh <host>
```

3. mise 側に残っている移行済み CLI および廃止した `herdr` の旧インストールと shims を削除する（`deno` は zeno のバックグラウンドプロセスが使用中の場合があるため、shim の再生成で Nix 版へ切り替える）。

```bash
mise uninstall neovim sheldon fzf zoxide atuin yazi bat fd eza ripgrep ghq lazygit gh pandoc herdr || true
mise reshim --force
rm -f ~/.config/herdr/config.toml
```

4. 新しいターミナル（またはシェル）を開き直す。

## 確認

```bash
which nvim sheldon git delta mise   # 期待: いずれも /etc/profiles/per-user/<user>/bin/...
which node pi                       # 期待: ~/.local/share/mise/shims/...
git config user.email               # 期待: dotfiles-local に設定したメールアドレス
```

## 注意点・トラブルシュート

- `~/.zshrc` や `~/.zshenv` の既存リンクは `home-manager` により `*.before-home-manager` へ自動退避される。不要であれば動作確認後に削除して問題ない。
- 旧 `~/.gitconfig` と `~/.config/git` シンボリックリンクは `home.activation.cleanupLegacyDotfilesLinks` により自動で整理される。
- `deno` のプロセスが掴まれていて `mise uninstall deno` できない場合は、シェルを開き直した後に `mise uninstall deno`（または `mise prune`）を実行すればよい。
