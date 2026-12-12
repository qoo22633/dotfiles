# Nix (`nix-darwin` + `home-manager`) 管理ガイド

macOS のシステム設定・Homebrew Cask・安定 CLI・dotfiles 配置・端末別構成を `nix-darwin` + `home-manager`（Flakes）で宣言的に管理するためのドキュメントです。

## 役割分担（Nix と mise の共存）

| 層 | 担当 | 管理するもの |
|---|---|---|
| OS・GUI | `nix-darwin` | macOS `system.defaults`、Touch ID sudo、`jankyborders`、Homebrew Cask（`aerospace`, `rex-app`）、ホスト差分 |
| 安定 CLI・環境・dotfiles | `home-manager` | 安定 CLI 19 種、Zsh、Git + delta、env / alias、`.config/*`・Claude Code・pi の設定配置、`private` / `work` 切替 |
| 動的ランタイム・最新 CLI | `mise` | 言語ランタイム（Node / Python / Go / Ruby / Terraform）、更新の速い AI 系・独自配布 CLI |

### dotfiles 配置の使い分け（`nix/modules/home/dotfiles.nix`）

- **`mkOutOfStoreSymlink`（編集即時反映・書き込み発生）**: `nvim`（`lazy-lock.json` 書き換え + Lua 即時編集）、`mise`（`tasks/nix-switch` の相対パス解決 + `mise use -g`）
- **Nix store 管理（`darwin-rebuild --rollback` で巻き戻し可能）**: `aerospace`, `borders`, `lazygit`, `sheldon`, `worktrunk`, `zeno`, `zsh/functions`, `zsh-abbr`, `rex/init.lua`、Claude Code（`commands/*.md`, `agents/*.md`, `statusline-command.sh`）、pi（`AGENTS.md`, `extensions/*`, `skills/*`, `model-fallback/config.json`）

## ホスト構成（2 軸のモジュール合成）

| ホスト名 | 用途 (`profile`) | 形態 (`formFactor`) | 主な違い |
|---|---|---|---|
| `private-macbook` | `private` | `laptop` | MacBook トラックパッド設定 + 個人用（`MISE_ENV=private`, `pi`, OrbStack, Obsidian CLI, `daily-log.sh` フック等） |
| `work-macbook` | `work` | `laptop` | MacBook トラックパッド設定 + 社用（`MISE_ENV=work`, `DENO_TLS_CA_STORE = "system"` 等、`pi` / `daily-log.sh` 無効） |
| `private-macmini` | `private` | `desktop` | 据え置き設定（トラックパッド設定なし） + 個人用 |

## 非公開値の扱い（public リポジトリ対応）

このリポジトリは public のため、**社用ユーザー名・社用 email・社用固有ツール・Vault パス** などの非公開値はコミットしません。

- リポジトリ内にはダミーの `nix/local-example/flake.nix` のみを置く
- 各端末の `~/.config/dotfiles-local/flake.nix`（このリポジトリの git 管理外）に端末固有の値を置く
- `~/.config/dotfiles-local` は、別の private リポジトリにあるホスト別ディレクトリへのシンボリックリンクにしてもよい（`nix-switch.sh` がリンクを実体のパスに解決する）。新しい Mac でも同じ設定を再現できる
- `./scripts/nix-switch.sh` が `--override-input local path:$HOME/.config/dotfiles-local` を自動付与して適用する（`flake.lock` は書き換わらない）

## 新規 Mac のセットアップ手順

### 1. Homebrew と Determinate Nix をインストールする

```bash
# Homebrew（GUI Cask 用）
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Determinate Nix
curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install
```

> **社用 PC で SSL inspection プロキシが入っている場合**
> `nix flake metadata` 等で TLS 証明書エラーが出る場合は、社内のルート証明書を `/etc/nix/nix.custom.conf` に指定してから Nix デーモンを再起動してください。
> ```text
> ssl-cert-file = /path/to/corporate-root-ca.pem
> ```

### 2. 端末ローカル設定ファイルを作成する

```bash
./scripts/nix-switch.sh init-local
```

`~/.config/dotfiles-local/flake.nix` が現在のユーザー名 (`id -un`) で生成されます。**適用前に `gitEmail` をこの端末用のメールアドレス（個人用 / 社用）に書き換えてください。** 必要に応じて `darwinModule`（端末固有の Cask）や `homeModule`（`CLAUDE_DAILY_LOG_VAULT`、社用固有の env / alias 等）も追記できます。

端末ローカル設定を private リポジトリで管理している場合は、`init-local` の代わりに clone して自分のホストのディレクトリをリンクします。

```bash
ghq get <owner>/<private-repo>
ln -s ~/ghq/github.com/<owner>/<private-repo>/<host> ~/.config/dotfiles-local
```

> **秘密情報は置かない**: `darwinModule` / `homeModule` に書いた値は `/nix/store` に入り、Mac の全ユーザーから読めます。トークン等は `~/.zshrc.local` に置いてください。

### 3. ビルド検証 → 適用 → `mise install`

```bash
./scripts/nix-switch.sh build private-macbook   # 適用せずビルドのみ検証
./scripts/nix-switch.sh private-macbook         # OS・home-manager へ反映
mise install                                    # 言語ランタイムと最新 AI CLI を導入
```

※ 新規 Mac で上記 1〜3（Homebrew・Determinate Nix 導入、初回 `/etc/*` 退避、`dotfiles-local` 確認、`nix-switch`、`MISE_ENV` 付き `mise install`、`rexdiff install`、Claude Code 導入）をまとめて実行したい場合は `./bootstrap.sh <host>` を使います。

## 日常の運用コマンド

```bash
# 変更を反映（mise タスクならどこからでも実行可能）
./scripts/nix-switch.sh private-macbook
mise run nix-switch private-macbook

# 反映せずにビルドだけ検証
./scripts/nix-switch.sh build private-macbook

# 全ホストの評価チェック（local-example を使用）
./scripts/nix-switch.sh check

# Nix inputs（nixpkgs / nix-darwin / home-manager）の更新
nix flake update
```

## 注意事項

- `nix/modules/darwin/base.nix` は Determinate Nix 前提で `nix.enable = false;` にしています。標準 Nix インストーラーを使う場合は `true` にしてください。
- `nix/modules/darwin/homebrew.nix` は `onActivation.cleanup = "none";` にしており、社用 PC 等で手動導入した Homebrew パッケージを削除しません。
- `~/.claude/` や `~/.pi/agent/`、`${XDG_CONFIG_HOME}/rex/` はランタイムデータ・認証情報と同居するため、必ずファイル／項目単位で管理しています。
