# dotfiles

macOS 用の個人開発環境設定。**Nix (`nix-darwin` + `home-manager`)** で OS 設定・GUI アプリ・安定 CLI・dotfiles 配置・端末別プロファイルを宣言的に管理し、**mise** でプロジェクト別言語ランタイムと最新 AI CLI を管理する構成です。

## セットアップ（新規 Mac）

まっさらな Mac では、次の1コマンドで Homebrew・Xcode Command Line Tools・Determinate Nix の導入、dotfiles の clone、nix-darwin 適用、mise install までを実行します（途中で sudo パスワードや確認の入力があります）。

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/qoo22633/dotfiles/main/bootstrap.sh)" -- private-macmini
# host: private-macbook | work-macbook | private-macmini
```

- リポジトリは `~/ghq/github.com/qoo22633/dotfiles` に clone されます（場所は `DOTFILES_CLONE_DIR` で変更可能。`init-local` が作成する設定に clone 先が書き込まれます）
- 初回は端末ローカル設定 `~/.config/dotfiles-local/flake.nix` を作成して入力待ちになります。別のターミナルで `gitEmail` 等を編集してから Enter を押すと、そのまま `nix-darwin` 適用と `mise install` まで続行します（非公開リポジトリの設定を使う場合は、先に `~/.config/dotfiles-local` をリンクしておきます）
- 終わったら新しいターミナルを開き、`nvim -c 'Lazy restore'` と（個人端末なら）`pi` の `/login` を済ませます

clone 済みなら `~/ghq/github.com/qoo22633/dotfiles` に移動して `./bootstrap.sh <host>` でも同じ処理を実行できます。手動で進める場合は clone してから `docs/nix.md` の手順に従ってください（社用 PC 向けプロキシ対策も同じページにあります）。

### 他の端末の更新

```bash
git pull
mise run nix-switch <host>   # Nix 設定・安定 CLI・dotfiles リンクを反映
mise install                 # mise 側の言語ランタイム・AI CLI を同期
mise run pi-sync             # 個人端末のみ: Pi パッケージ・初期モデル設定を同期
nvim -c 'Lazy restore'       # lazy-lock.json の内容にプラグインを揃える
```

`git pull` だけでは反映されない作業（パッケージの入れ替えなど）は `migrations/` に手順として残しています。
Claude Code で `/dotfiles-migrate` を実行すると、未適用のものだけを順に適用します（形式は `migrations/README.md`）。

## 役割分担

- **`nix-darwin`（`nix/modules/darwin/`）**: macOS `system.defaults`、Touch ID `sudo`、`jankyborders`、Homebrew Cask（`aerospace`, `rex-app`, `google-chrome`, `slack`, `obsidian`, `raycast` 等。個人端末のみ `bitwarden`, `yab`）、ノート / 据え置き差分
- **`home-manager`（`nix/modules/home/`）**: 安定 CLI（`git`, `delta`, `mise`, `neovim`, `sheldon`, `fzf`, `zoxide`, `atuin`, `yazi`, `bat`, `fd`, `eza`, `ripgrep`, `ghq`, `lazygit`, `gh`, `pandoc`, `deno`, `jq`。個人端末のみ `bitwarden-cli`）、Zsh、Git、env / alias、dotfiles 配置、`private` / `work` プロファイル差分
- **`mise`（`.config/mise/`）**: 言語ランタイム（`node`, `python`, `go`, `terraform`）と更新が速い AI 系・独自配布 CLI（`worktrunk`, `vercel`, `sentry-cli`, `gwscli`, `rexdiff`, `leaf`, `mole`。個人端末のみ `pi`, `antigravity-cli`）

## ディレクトリ構成

```text
dotfiles/
├── flake.nix                  # nix-darwin + home-manager のエントリ（3 ホスト定義）
├── flake.lock                 # Nix inputs のバージョン固定
├── bootstrap.sh               # 新規 Mac の初期セットアップスクリプト
├── scripts/
│   ├── nix-switch.sh          # --override-input local 付きで darwin-rebuild を実行
│   └── pi-sync.sh             # Pi パッケージ（packages.txt）と初期モデル設定を冪等同期
├── nix/
│   ├── local-example/         # 端末ローカル設定（~/.config/dotfiles-local）のテンプレート
│   ├── hosts/                 # private-macbook / work-macbook / private-macmini
│   └── modules/
│       ├── darwin/            # base, defaults, homebrew, laptop, desktop
│       └── home/              # base, packages, git, zsh/, dotfiles, agents, pi, profiles/
├── .config/
│   ├── nvim/                  # Neovim (LazyVim) ※ out-of-store symlink
│   ├── mise/                  # mise (config.toml, config.private.toml, tasks/) ※ out-of-store symlink
│   ├── aerospace/             # AeroSpace ウィンドウマネージャー
│   ├── borders/               # JankyBorders 設定
│   ├── lazygit/               # lazygit
│   ├── rex/                   # Rex ターミナル（init.lua のみ管理）
│   ├── sheldon/               # sheldon (zsh プラグインマネージャー)
│   ├── worktrunk/             # worktrunk (git worktree 管理)
│   ├── zeno/                  # zeno.zsh (git fuzzy 補完・履歴検索)
│   ├── zsh/functions/         # zsh の自作関数（1 関数 1 ファイル、autoload）
│   └── zsh-abbr/              # zsh-abbr (略語展開)
├── home/
│   ├── .agents/skills/        # Pi・agy・Claude Code 共通スキル
│   ├── .claude/               # statusline-command.sh, hooks/daily-log.sh (private のみ)
│   ├── .config/zsh/           # 補完定義
│   └── .pi/agent/             # Pi 専用 AGENTS.md, extensions, skills, packages.txt
├── .claude/                   # Claude Code のカスタムコマンド・エージェント・設定
├── migrations/                # 端末間の移行手順（/dotfiles-migrate で適用）
└── docs/                      # 詳細ドキュメント
```

## 詳細ドキュメント

| ドキュメント | 内容 |
|---|---|
| [docs/nix.md](docs/nix.md) | Nix (`nix-darwin` + `home-manager`) の構成・導入手順・端末別管理 |
| [docs/zsh.md](docs/zsh.md) | Zsh の読み込み順・キーバインド・自作関数・プラグイン・略語 |
| [docs/nvim.md](docs/nvim.md) | Neovim のプラグイン一覧・キーマップ・重複キー・LSP |
| [docs/troubleshooting.md](docs/troubleshooting.md) | よくある問題と対処 |
| [AGENTS.md](AGENTS.md) | AI エージェント向けガイド（運用ルール・禁止操作など） |
