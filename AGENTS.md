# dotfiles エージェント向けガイド

AI エージェント（pi / Claude Code など）向けの共通ドキュメント。pi は `AGENTS.md` を、Claude Code は `CLAUDE.md`（中身は `@AGENTS.md` の読み込みだけ）を経由してこのファイルを読む。内容はこのファイルにだけ書く。

## ドキュメント一覧

| ファイル | 内容 |
|---|---|
| `AGENTS.md` | このファイル。構成・リンク処理・運用ルール・禁止操作 |
| `README.md` | 人間向けのセットアップ手順とディレクトリ構成 |
| `docs/zsh.md` | Zsh 設定の詳細（読み込み順・キーバインド・自作関数・プラグイン・略語） |
| `docs/nvim.md` | Neovim 設定の詳細（プラグイン一覧・キーマップ・重複キー・LSP） |
| `docs/nix.md` | Nix (`nix-darwin`) の構成・導入手順・端末別管理 |
| `docs/troubleshooting.md` | よくある問題と対処 |
| `migrations/README.md` | 端末間の移行手順の書き方 |
| `home/.pi/agent/AGENTS.md` | pi の全プロジェクト共通の指示（コードの書き方）。`~/.pi/agent/AGENTS.md` にリンクされる |

## プロジェクト概要

個人的な開発環境設定を管理するdotfilesプロジェクトです。

## 主要コンポーネント

- **mise**: ツール・環境変数・エイリアス・セットアップの管理を集約（`.config/mise/`）
- **Zsh**: シェル環境（mise、sheldon、fzf、zoxide、zeno使用）
- **Neovim**: LazyVimベースの設定 + sidekick.nvim による AI CLI 統合
- **Rex**: ターミナル（Homebrew cask `rex-app`）
- **Git**: lazygitを使用

## 重要なファイル

- `home/.zshenv`: 全シェル共通の環境変数（mise shims の PATH 追加）
- `home/.zshrc`: Zsh設定（条件付きツール読み込み）
- `.config/nvim/lua/plugins/sidekick.lua`: Neovim から AI CLI（Claude）を開く設定
- `.config/mise/config.toml`: mise 設定（`[tools]` `[env]` `[shell_alias]` `[hooks]`）
- `.config/mise/hooks/postinstall.sh`: `mise install` 後に走るリンク作成スクリプト（旧 install.sh）
- `bootstrap.sh`: 新規マシンの初期セットアップ（`~/.config/mise` をリンクして `mise install`）
- `Brewfile`: mise Registry にないツールと GUI アプリ（`~/.Brewfile` にリンク）

## mise によるツール管理

CLI ツール・環境変数・エイリアス・セットアップは `.config/mise/config.toml` に集約している
（`~/.config/mise` は dotfiles の `.config/mise` へのシンボリックリンク）。

- `[tools]`: CLI ツール（mise Registry にあるもの）と `npm:` バックエンドのグローバルパッケージ
- `[env]`: 環境変数と PATH 追加（`_.path`）。`.zshrc` には書かない
- `[shell_alias]`: エイリアス。`.zsh_aliases` は廃止
- `tasks/`: File Tasks（`mise run <name>`）。`#MISE description=...` で説明を書く
- `[hooks] postinstall`: `mise install` 後に `hooks/postinstall.sh` を実行（`experimental = true` が必要）

```bash
# 初回セットアップ
brew install mise && ./bootstrap.sh

# ツール追加・更新後
mise install
mise run link   # リンクと Brewfile だけ再適用したいとき
mise env        # 設定済みの環境変数を確認
```

ツールを追加するときは、まず mise Registry にあるか確認し（`mise registry | grep <name>`）、あれば
`config.toml` の `[tools]` に追加する。無いものだけ `Brewfile` に追加する。

## Homebrew パッケージ管理（Brewfile）

`Brewfile` には **mise Registry にないツールと GUI アプリ（cask）だけ**を置く。mise 自体もブートストラップ用に brew で入れる。

**Brewfile は手書きで管理する。`brew bundle dump` による自動生成・上書きは行わない**
（日本語コメントとセクション構成が失われ、`borders` が出力から脱落し、業務プロジェクト固有の
パッケージが混入するため）。パッケージを追加するときは Brewfile を直接編集する。

```bash
brew bundle install --global   # postinstall hook からも実行される
brew bundle check --global
```

## postinstall hook の仕組み

`hooks/postinstall.sh` が `mise install` の後に走り、シンボリックリンクを作成して `brew bundle` を実行する。
何度実行しても安全（冪等）。

**Phase 1: `~/.config/*`**
`.config/` 以下のディレクトリを自動検出して `~/.config/<tool>` にリンク。
新ツール追加時は `dotfiles/.config/<tool>/` を作成するだけでOK。
herdr と Rex は例外。`config.toml` と `init.lua` だけをそれぞれファイル単位でリンクする。

**Phase 2: `~/.*`（home dotfiles）**
`home/` 以下のドットファイルをホームディレクトリにリンク。
`home/.config/` は `[[ "$base" == ".config" ]] && continue` で**明示的にスキップ**（Phase 1 で管理）。

**Phase 3: Brewfile**
`Brewfile` を `~/.Brewfile` にリンクし、`brew bundle install --global` を実行。

**Phase 4: Claude Code ファイル**
`.claude/commands/*.md` と `.claude/agents/*.md` を**ファイル単位**でリンク。
`~/.claude/` はランタイムデータを含むため、ディレクトリ丸ごとはリンクしない。

**Phase 5: pi ファイル**
`home/.pi/agent/extensions/` 直下の extension（`*.ts`）と共通部品（`lib/`）を `~/.pi/agent/extensions/` に**項目単位**でリンク。
`home/.pi/agent/skills/` の各 skill を `~/.pi/agent/skills/<name>` にリンク（他の skill を残すため、skills 全体はリンクしない）。
`home/.pi/agent/AGENTS.md` を `~/.pi/agent/AGENTS.md` にリンク（pi が全プロジェクトで読む共通の指示）。
`home/.pi/agent/model-fallback/config.json` を `~/.pi/agent/model-fallback/config.json` にリンク（同じディレクトリの `state.json` は実行時に書き換わる端末固有データなのでリンクしない）。
`~/.pi/agent/` には `auth.json`（API キー・OAuth トークン）やセッションが同居するため、`home/` ループでは `.pi` をスキップしている。

**safe_link() の動作:**
- 正しいリンクが既に存在 → 何もしない（`Already linked:`）
- 既存ファイル/ディレクトリ/リンクがある → `~/.dotfiles_backup/<timestamp>/` にバックアップして置き換え
- ソースが存在しない → スキップ（警告表示）

## ⚠️ 重大インシデントの教訓（commit ba2c63a）

**経緯**: Claude が `~/.config` 全体をシンボリックリンクしようとし、`~/.config/` 配下のツール別個別リンク群を丸ごと置き換えかけた。

### 絶対にやってはいけない操作

1. **`~/.config/` をディレクトリ丸ごとシンボリックリンクしない**
   - `~/.config/` 配下には各ツールが自動生成したファイルが混在している
   - 管理は常に `~/.config/<tool>/` 単位で行う

2. **`~/.claude/` をディレクトリ丸ごとシンボリックリンクしない**
   - Claude Code のメモリ・プロジェクトキャッシュ・ランタイムデータが含まれる
   - 管理は常にファイル単位（`commands/*.md`, `agents/*.md`）で行う

3. **`~/.config/` 配下で `rm -rf` や `mv` を使った破壊的操作をしない**
   - 既存リンクや他ツールの設定を巻き込む危険がある

### postinstall.sh の防止策（現在のコード）

```bash
# home/ ループで .config を明示的にスキップ
[[ "$base" == ".config" ]] && continue  # .config は別途 .config/*/ ループで管理

# .config は個別ツールディレクトリ単位でリンク
for src_dir in "$DOTFILES_DIR/.config"/*/; do
    safe_link "$src_dir" "$HOME/.config/$tool_name"  # ~/.config 自体はリンクしない
done

# .claude はファイル単位でリンク
for f in "$DOTFILES_DIR/.claude/commands"/*.md; do
    safe_link "$f" "$HOME/.claude/commands/$(basename "$f")"
done
```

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

```bash
mkdir .config/<tool>
# 設定ファイルを配置
mise run link  # 自動検出してリンク作成
```

### CLI ツールの追加

`.config/mise/config.toml` の `[tools]` に追記して `mise install`。

### 既存設定の変更

dotfiles リポジトリ内のファイルを直接編集するだけでOK（シンボリックリンクなので即反映）。

### リンクの再適用

`mise run link`（または `mise install`）。何度実行しても安全。

## テストコマンド

```bash
# リンク作成の冪等動作確認（Already linked: が表示されればOK）
mise run link

# シンボリックリンク確認
ls -la ~/.config/ | grep '\->'
ls -la ~ | grep '\->'
ls -la ~/.claude/commands/ | grep '\->'

# mise 設定リンク・Brewfile リンク確認
ls -la ~/.config/mise ~/.Brewfile

# mise 設定の確認
mise ls
mise env

# Homebrew パッケージ一括インストール
brew bundle install --global

# Zsh設定確認
source ~/.zshrc

# 各ツール動作確認
mise --version
sheldon --version
fzf --version
zoxide --version
echo "$ZENO_LOADED"   # 1 なら zeno が読み込まれている
```

## Zsh の設定ファイルの使い分け

| ファイル | 読まれるタイミング | 書くもの |
|---|---|---|
| `home/.zshenv` | **毎回**（非対話シェル・スクリプト・Claude Code の Bash ツール含む） | PATH など軽量な環境変数のみ |
| `home/.zshrc` | 対話シェルのみ | 補完、プロンプト、`mise activate`、キーバインドなど（環境変数・エイリアスは mise の `[env]` `[shell_alias]`） |

- Claude Code の Bash ツールは非対話シェルのため `.zshrc` を読まない。
  mise 管理のツール（`vercel` 等）が使えるよう、`.zshenv` で `~/.local/share/mise/shims` を PATH に追加している
- `.zshenv` には重い処理（外部コマンド呼び出し）や標準出力への出力を書かない（全スクリプトの起動が遅くなる・出力が壊れる）

## 注意点

- 各ツールは条件付きで読み込み（インストール済みの場合のみ）
- ローカル固有設定は `~/.zshrc.local` で管理（git 管理外）
- `home/.config/` は git 管理外（`gcloud` クレデンシャル等を含む可能性があるため）
