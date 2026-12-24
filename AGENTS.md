# dotfiles エージェント向けガイド

AI エージェント（pi / Claude Code など）向けの共通ドキュメント。pi は `AGENTS.md` を、Claude Code は `CLAUDE.md`（中身は `@AGENTS.md` の読み込みだけ）を経由してこのファイルを読む。内容はこのファイルにだけ書く。

## ドキュメント一覧

| ファイル | 内容 |
|---|---|
| `AGENTS.md` | このファイル。構成・リンク処理・運用ルール・禁止操作 |
| `README.md` | 人間向けのセットアップ手順とディレクトリ構成 |
| `docs/nix.md` | Nix (`nix-darwin` + `home-manager`) の構成・導入手順・端末別管理 |
| `docs/zsh.md` | Zsh 設定の詳細（読み込み順・キーバインド・自作関数・プラグイン・略語） |
| `docs/nvim.md` | Neovim 設定の詳細（プラグイン一覧・キーマップ・重複キー・LSP） |
| `docs/troubleshooting.md` | よくある問題と対処 |
| `migrations/README.md` | 端末間の移行手順の書き方 |
| `home/.pi/agent/AGENTS.md` | pi の全プロジェクト共通の指示（コードの書き方）。`~/.pi/agent/AGENTS.md` にリンクされる |

## プロジェクト概要

個人的な開発環境設定を管理する dotfiles プロジェクトです。**public リポジトリ**のため、社用ユーザー名・社用 email・社内固有ツール・Vault パスなどの非公開情報はコミットせず、端末ローカル（`~/.config/dotfiles-local/flake.nix`）に分離しています。

## 主要コンポーネント

- **Nix (`nix-darwin` + `home-manager`)**: macOS 設定・Homebrew Cask・安定 CLI・Zsh・Git・dotfiles 配置・端末別プロファイル（`private-macbook` / `work-macbook` / `private-macmini`）
- **mise**: プロジェクト別言語ランタイムと更新の速い AI 系・独自配布 CLI（`.config/mise/config.toml`）
- **Zsh**: シェル環境（`nix/modules/home/zsh/`、sheldon、fzf、zoxide、zeno）
- **Neovim**: LazyVim ベースの設定 + sidekick.nvim による AI CLI 統合（`.config/nvim/`）
- **Rex**: ターミナル（Homebrew cask `rex-app`）
- **Git**: `home-manager` で `programs.git` + `programs.delta` を管理、lazygit を使用

## 重要なファイル

- `flake.nix` / `flake.lock`: `nix-darwin` + `home-manager` のエントリと依存バージョン固定
- `scripts/nix-switch.sh`: `~/.config/dotfiles-local/flake.nix` を `--override-input local` で注入して `darwin-rebuild` を実行するラッパー（`mise run nix-switch` からも呼べる）
- `scripts/pi-sync.sh` / `home/.pi/agent/packages.txt`: 個人端末向け Pi ユーザーパッケージと初期デフォルトモデルの冪等同期（`mise run pi-sync` / `bootstrap.sh` から呼ぶ）
- `nix/local-example/flake.nix`: 端末ローカル非公開設定のテンプレート
- `nix/modules/darwin/`: `base.nix`, `defaults.nix`, `homebrew.nix`, `laptop.nix`, `desktop.nix`
- `nix/modules/home/`: `base.nix`, `packages.nix`, `git.nix`, `zsh/`, `dotfiles.nix`, `agents.nix`, `pi.nix`, `profiles/{private,work}.nix`
- `.config/mise/config.toml` / `config.private.toml`: mise 管理ツール（言語ランタイム & 最新 AI CLI。`MISE_ENV` で `private` / `work` 分離）
- `.config/nvim/lua/plugins/sidekick.lua`: Neovim から AI CLI（Claude）を開く設定
- `bootstrap.sh`: 新規マシンの初期セットアップ

## Nix と mise の使い分け（判断ルール）

ツールや設定を追加するときは、以下の 3 層で配置先を決める。

1. **OS 設定・GUI アプリ** → `nix/modules/darwin/`（`system.defaults` / `homebrew.casks`）
   - `homebrew.onActivation.cleanup = "none"` を維持する（社用 PC で業務固有の brew パッケージを削除しないため）。
2. **普段使いの安定 CLI・Zsh・Git・env / alias・dotfiles 配置・端末差分** → `nix/modules/home/`
   - `nixpkgs` にある安定した CLI は `nix/modules/home/packages.nix` に追加する。
   - `private` / `work` で公開してよい差分は `nix/modules/home/profiles/{private,work}.nix` に書く。
   - 社用 email・ユーザー名・Vault パスなどの非公開値は `~/.config/dotfiles-local/flake.nix` に書く。
3. **プロジェクトで版が変わる言語ランタイム & 更新が激しい最新ツール / nixpkgs 外** → `.config/mise/config.toml`
   - 言語ランタイム（`node`, `python`, `go`, `ruby`, `terraform`）や AI 系 CLI（`pi`, `antigravity-cli`, `worktrunk`, `http:gwscli` 等）。

## dotfiles リンク管理（home-manager）

すべての設定ファイル配置は `nix/modules/home/dotfiles.nix` と `nix/modules/home/agents.nix` が宣言的に行う。

- **`mkOutOfStoreSymlink`（書き込み発生・相対パス依存）**:
  - `~/.config/nvim`（`lazy-lock.json` の更新 + Lua 即時編集）
  - `~/.config/mise`（`tasks/nix-switch` の相対パス解決 + `mise use -g`）
- **Nix store 管理（`darwin-rebuild --rollback` で巻き戻し可能）**:
  - `~/.config/{aerospace,borders,lazygit,sheldon,worktrunk,zeno,zsh/functions,zsh-abbr}`
  - `~/.config/rex/init.lua`（ファイル単位）
  - Claude Code: `~/.claude/statusline-command.sh`, `~/.claude/commands/*.md`, `~/.claude/agents/*.md`（自動検出してファイル単位）。`private` プロファイルのみ `~/.claude/hooks/daily-log.sh` と `~/.claude/settings.json` の `SessionEnd` フック登録（`home.activation` + `jq`）を有効化。
  - 共通 Agent Skills（`nix/modules/home/agents.nix`）: `home/.agents/skills/<name>` を `~/.agents/skills/<name>` と `~/.claude/skills/<name>` にスキル単位でリンク。社用限定スキルは [端末ローカルで管理](docs/nix.md#agent-skills-の配置先)。
  - pi（`private` プロファイルのみ・`nix/modules/home/pi.nix`）: `~/.pi/agent/AGENTS.md`, `~/.pi/agent/extensions/*`（項目単位）, `~/.pi/agent/skills/<name>`（`SKILL.md` を持つ自作スキル単位）。本体は `.config/mise/config.private.toml`、ユーザーパッケージと初期モデル設定は `home/.pi/agent/packages.txt` + `mise run pi-sync`（`scripts/pi-sync.sh`）で管理。

> **Flakes の注意点**: Nix Flakes は git に追跡されているファイルのみ評価する。新規ファイルを追加したら `git add` してから `nix-switch` を実行すること。

## ⚠️ 重大インシデントの教訓（commit ba2c63a）

**経緯**: Claude が `~/.config` 全体をシンボリックリンクしようとし、`~/.config/` 配下のツール別個別リンク群を丸ごと置き換えかけた。

### 絶対にやってはいけない操作

1. **`~/.config/` をディレクトリ丸ごとシンボリックリンクしない**
   - `~/.config/` 配下には各ツールが自動生成したファイルが混在している
   - 管理は常に `xdg.configFile."<tool>"` またはファイル単位（`xdg.configFile."rex/init.lua"`）で行う

2. **`~/.claude/` や `~/.pi/agent/` をディレクトリ丸ごとシンボリックリンクしない**
   - 認証情報（`auth.json`）・メモリ・プロジェクトキャッシュ・ランタイムデータが含まれる
   - 管理は常にファイル／項目単位（`commands/*.md`, `agents/*.md`, `extensions/*`, `skills/<name>`）で行う

3. **`~/.config/` 配下で `rm -rf` や `mv` を使った破壊的操作をしない**
   - 既存リンクや他ツールの設定を巻き込む危険がある

4. **public リポジトリに非公開値（社用ユーザー名・社用 email・社内 URL・Vault パス等）をコミットしない**
   - `flake.lock` の `local` input が常に `path:./nix/local-example` だけを指していることを確認する

## Neovim プラグイン管理（lazy-lock.json）

`lazy-lock.json` は**git 管理下に置く**。`config/lazy.lua` で `version = false`
（常に最新コミットを使う）としているため、**このロックファイルが唯一のバージョン固定手段**であり、
外すと壊れた upstream コミットを踏んだときに戻る先がなくなる。

1プラグイン1行の JSON なので、**複数の端末で更新すると同一行のコンフリクト**になる。
これを避けるため、更新は1台に集約する運用とし、`checker` は無効化してある。

```bash
# 母艦（更新する端末）
nvim -c 'Lazy update'   # → lazy-lock.json をコミットする

# それ以外の端末
git pull
nvim -c 'Lazy restore'  # ロックファイルの内容を強制適用して同期
```

`lazy-lock.json` はプラグインの構成が変わったとき（install / update / sync / clean）に
自動で書き換わる。起動のたびに変わるわけではないが、PR を出す前に `git status` で
意図しない差分が乗っていないか確認すること。

## 端末間の移行作業（migrations/）

`git pull` だけでは他の端末に反映されない作業（パッケージの入れ替え、インストール方法の変更など）は
`migrations/YYYY-MM-DD-<summary>.md` に手順として残す。形式は `migrations/README.md` と
`migrations/_template.md` を参照。

- **そうした変更をしたら、同じ PR で移行ファイルを追加する**（最初の端末での作業をもとに、他の端末で必要な手順を書く）
- 他の端末では `/dotfiles-migrate` を実行すると、各移行の「完了チェック」で適用状況を判定し、未適用のものを順に実行する
- 状態ファイルは持たず、完了チェックだけで判定する。手順は冪等に書く

## 開発フロー

### 新しいツールの設定を追加

1. `.config/<tool>/` に設定ファイルを配置
2. `nix/modules/home/dotfiles.nix` にエントリを追加して `git add`
3. `./scripts/nix-switch.sh build <host>` → `./scripts/nix-switch.sh <host>`

### CLI ツールの追加

- 安定 CLI（nixpkgs にある）: `nix/modules/home/packages.nix` に追記 → `./scripts/nix-switch.sh <host>`
- 言語ランタイム・最新 AI CLI: `.config/mise/config.toml` に追記 → `mise install`

### 既存設定の変更

- `nvim` / `mise`: out-of-store symlink のため編集で即反映
- その他の Nix 管理設定: 編集後に `./scripts/nix-switch.sh <host>`（または `mise run nix-switch <host>`）で反映

## テストコマンド

```bash
# Flake 全ホストの評価チェック
./scripts/nix-switch.sh check

# OS へ反映せずビルドのみ検証
./scripts/nix-switch.sh build private-macbook
./scripts/nix-switch.sh build work-macbook
./scripts/nix-switch.sh build private-macmini

# 反映
./scripts/nix-switch.sh <host>

# シンボリックリンク確認
ls -la ~/.config/ | grep '\->'
ls -la ~/.claude/commands/ | grep '\->'
ls -la ~/.pi/agent/ | grep '\->'

# flake.lock にローカルパスが混入していないか確認
grep -n "/Users/" flake.lock || echo "clean"

# mise 設定の確認
mise ls

# 各ツール動作確認
which nvim sheldon git delta mise   # /etc/profiles/per-user/<user>/bin/...
which node pi                       # ~/.local/share/mise/shims/...
echo "$ZENO_LOADED"                 # 1 なら zeno が読み込まれている
```

## Zsh の設定ファイルの使い分け（`nix/modules/home/zsh/`）

| 定義場所 | 出力先 / 読まれるタイミング | 書くもの |
|---|---|---|
| `default.nix` (`envExtra`) + `home.sessionVariables` | `~/.zshenv`（**毎回**。非対話シェル・スクリプト・Claude Code の Bash ツール含む） | PATH（`mise shims` 優先）と軽量な環境変数のみ |
| `default.nix` (`shellAliases` / `initContent`) + `aliases.nix` / `init.zsh` / `tools.zsh` / `keybinds.zsh` | `~/.zshrc`（対話シェルのみ） | エイリアス、関数 autoload、補完、vi モード、ツール初期化、キーバインド |

- Claude Code の Bash ツールは非対話シェルのため `.zshrc` を読まない。
  mise 管理のツール（`vercel` 等）が使えるよう、`envExtra` で `~/.local/share/mise/shims` を PATH の最優先に追加している
- `envExtra` には重い処理（外部コマンド呼び出し）や標準出力への出力を書かない（全スクリプトの起動が遅くなる・出力が壊れる）

## 注意点

- 各ツールは条件付きで読み込み（インストール済みの場合のみ）
- 端末ローカルの非公開設定は `~/.config/dotfiles-local/flake.nix`（および `~/.zshrc.local`）で管理（git 管理外）
- `home/.config/` は git 管理外（`gcloud` クレデンシャル等を含む可能性があるため）
