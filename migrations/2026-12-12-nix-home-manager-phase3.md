# home-manager への dotfiles リンク移行とレガシー整理（Phase 3）

- 日付: 2026-12-12
- 関連: `feat/nix-home-manager-phase3`

## 背景

残っていた `.config/*`・Claude Code・pi のシンボリックリンク管理および `private` 端末の `daily-log.sh` フック登録を `home-manager`（`dotfiles.nix` / `agents.nix` / `profiles/private.nix`）へ移行した。
これにより不要になった `Brewfile`・`.config/mise/hooks/postinstall.sh`・`.config/mise/tasks/link` を削除し、リンク管理を Nix へ一本化した。

## 前提

- dotfiles リポジトリが最新（`git pull` 済み）であること
- Phase 2（`home-manager` 導入）が完了していること

## 完了チェック

以下がすべて期待どおりなら適用済み。手順は不要。

```bash
readlink ~/.config/aerospace | grep -q '/nix/store/'            # 期待: 終了コード 0
readlink ~/.config/nvim | grep -q '/nix/store/'                 # 期待: 終了コード 0（home-manager 経由の out-of-store symlink）
readlink ~/.claude/statusline-command.sh | grep -q '/nix/store/' # 期待: 終了コード 0
[ ! -L ~/.Brewfile ]                                            # 期待: 終了コード 0（旧 Brewfile リンクが整理済み）
```

## 手順

1. `nix-darwin` + `home-manager` を適用する（旧 `postinstall.sh` のシンボリックリンクは `cleanupLegacyDotfilesLinks` が自動整理する）。

```bash
./scripts/nix-switch.sh <host>
```

## 確認

```bash
ls -la ~/.config/aerospace ~/.config/nvim ~/.config/mise ~/.config/rex/init.lua
ls -la ~/.claude/commands/ ~/.pi/agent/AGENTS.md ~/.pi/agent/model-fallback/config.json
# private 端末のみ:
ls -la ~/.claude/hooks/daily-log.sh
# work 端末のみ（存在しないことを確認）:
[ ! -e ~/.claude/hooks/daily-log.sh ] && echo "OK (work has no daily-log hook)"
```

## 注意点・トラブルシュート

- リポジトリを既定の `~/ghq/github.com/qoo22633/dotfiles` 以外に配置している端末は、`~/.config/dotfiles-local/flake.nix` に `dotfilesDir = "/path/to/dotfiles";` を追記してから `nix-switch` を実行する（`nvim` と `mise` の out-of-store symlink に使われる）。
- `mise run link` は廃止された。今後は `mise run nix-switch <host>`（または `./scripts/nix-switch.sh <host>`）を使う。
