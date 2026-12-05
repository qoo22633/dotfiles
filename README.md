# dotfiles

## セットアップ（新しいマシン）

dotfiles の運用は [mise](https://mise.jdx.dev/) に集約している（ツール / 環境変数 / エイリアス / タスク / セットアップ hook）。

```bash
brew install mise
git clone git@github.com:qoo22633/dotfiles.git ~/dotfiles
~/dotfiles/bootstrap.sh   # ~/.config/mise をリンクして mise install
```

`mise install` 後に postinstall hook（`.config/mise/hooks/postinstall.sh`）が以下を自動で行います（何度実行しても安全）：

- `dotfiles/.config/*` → `~/.config/*` のシンボリックリンク作成（ディレクトリ単位。herdr を除く）
- `dotfiles/home/.*` → `~/.*` のシンボリックリンク作成（`.config` / `.claude` / `.pi` は除き、下で個別に扱う）
- `dotfiles/Brewfile` → `~/.Brewfile` のシンボリックリンク作成と `brew bundle install --global`
- `dotfiles/home/.claude/statusline-command.sh` → `~/.claude/statusline-command.sh` のシンボリックリンク作成
- `dotfiles/home/.claude/hooks/daily-log.sh` → `~/.claude/hooks/daily-log.sh` のシンボリックリンク作成と、`~/.claude/settings.json` への SessionEnd フック登録（`CLAUDE_DAILY_LOG_VAULT` を設定した個人PCだけ。デイリーノートへ作業ログを追記）
- `dotfiles/.claude/commands/*.md` / `agents/*.md` → `~/.claude/` のシンボリックリンク作成（ファイル単位）
- `dotfiles/home/.pi/agent/extensions/*` / `AGENTS.md` → `~/.pi/agent/` のシンボリックリンク作成（項目単位。`auth.json` やセッションと同居するため）
- `dotfiles/.config/herdr/config.toml` → `~/.config/herdr/config.toml` のシンボリックリンク作成（ランタイムデータと同居するため）
- `herdr integration install claude` を実行
- 既存ファイルは `~/.dotfiles_backup/<timestamp>/` にバックアップ

リンクだけ再適用したいときは `mise run link`。

### 他の端末の更新

```bash
git pull
mise install                # ツールとリンクを反映
nvim -c 'Lazy restore'      # lazy-lock.json の内容にプラグインを揃える
```

`git pull` だけでは反映されない作業（パッケージの入れ替えなど）は `migrations/` に手順として残している。
Claude Code で `/dotfiles-migrate` を実行すると、未適用のものだけを順に適用する（形式は `migrations/README.md`）。

## ディレクトリ構成

```
dotfiles/
├── .config/
│   ├── nvim/          # Neovim (LazyVim)
│   ├── ghostty/       # Ghostty ターミナル
│   ├── lazygit/       # lazygit
│   ├── sheldon/       # sheldon (zsh プラグインマネージャー)
│   ├── aerospace/     # AeroSpace ウィンドウマネージャー
│   ├── borders/       # borders (アクティブウィンドウのボーダー表示)
│   ├── git/           # git 設定（ignore ファイル等）
│   ├── zeno/          # zeno.zsh (git fuzzy 補完・履歴検索)
│   ├── zsh-abbr/      # zsh-abbr (略語展開)
│   ├── herdr/         # herdr エージェントマルチプレクサ（config.toml のみ管理）
│   ├── worktrunk/     # worktrunk (git worktree 管理)
│   ├── zsh/functions/ # zsh の自作関数（1 関数 1 ファイル、autoload）
│   └── mise/          # mise（config.toml: tools/env/shell_alias、hooks/、tasks/）
├── home/
│   ├── .zshenv        # 全シェル共通の環境変数（非対話シェルでも読まれる）
│   ├── .zshrc
│   ├── .gitconfig
│   ├── .claude/
│   │   ├── statusline-command.sh  # 全PC共通のステータスライン表示スクリプト
│   │   └── hooks/daily-log.sh     # SessionEnd でデイリーノートに作業ログを追記
│   └── .pi/agent/
│       ├── AGENTS.md              # pi の全プロジェクト共通の指示（コードの書き方）
│       └── extensions/            # pi の extension（statusline, quota-router など）
├── .claude/           # Claude Code 設定
│   ├── commands/      # カスタムコマンド（/create-pr, /difit, /dotfiles-migrate など）
│   └── agents/        # カスタムエージェント
├── docs/              # 設定の詳細ドキュメント（zsh, nvim, トラブルシューティング）
├── migrations/        # 端末間の移行手順（/dotfiles-migrate で適用）
├── AGENTS.md          # AI エージェント向けガイド（CLAUDE.md はこれを読み込むだけ）
├── Brewfile           # mise Registry にないツールと GUI アプリ
└── bootstrap.sh       # 初期セットアップ（mise 設定のリンク + mise install）
```

## ツール管理

| 対象 | 管理場所 |
| --- | --- |
| CLI ツール（fzf, bat, eza, neovim, gh など）、npm グローバル | `.config/mise/config.toml` の `[tools]` |
| 環境変数 | 同 `[env]` |
| エイリアス | 同 `[shell_alias]` |
| カスタムスクリプト | `.config/mise/tasks/`（`mise run <name>`） |
| mise Registry にないもの・GUI アプリ | `Brewfile`（手書き管理。`brew bundle dump` は使わない） |

ツールを追加するときは `config.toml` を編集して `mise install`。

## ローカル固有設定

- シェル設定は `~/.zshrc.local` に記述（git 管理外）
- AeroSpace の `option + i` で起動するアプリは `~/.aerospace-terminal` に記述（git 管理外）。ファイルがない場合や空の場合は Ghostty を起動する。

この端末だけ Rex に変更するには、次のコマンドを実行する。仕事用PCでは設定不要。

```bash
printf 'Rex\n' > ~/.aerospace-terminal
```

Ghostty に戻すには、`~/.aerospace-terminal` の内容を `Ghostty` に変更する。
