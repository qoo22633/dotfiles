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
- **Nix store 管理（`darwin-rebuild --rollback` で巻き戻し可能）**: `aerospace`, `borders`, `lazygit`, `sheldon`, `worktrunk`, `zeno`, `zsh/functions`, `zsh-abbr`, `rex/init.lua`、Claude Code（`commands/*.md`, `agents/*.md`, `statusline-command.sh`）、共通スキル（`~/.agents/skills/*` と `~/.claude/skills/*`）、pi（`AGENTS.md`, `extensions/*`, 専用 `skills/*`）

## ホスト構成（2 軸のモジュール合成）

| ホスト名 | 用途 (`profile`) | 形態 (`formFactor`) | 主な違い |
|---|---|---|---|
| `private-macbook` | `private` | `laptop` | MacBook トラックパッド設定 + 個人用（`MISE_ENV=private`, `pi`, OrbStack, Obsidian CLI, `daily-log.sh` フック, yab cask, OpenBot 等） |
| `work-macbook` | `work` | `laptop` | MacBook トラックパッド設定 + 社用（`MISE_ENV=work`, `DENO_TLS_CA_STORE = "system"` 等、`pi` / `daily-log.sh` 無効） |
| `private-macmini` | `private` | `desktop` | 据え置き設定（トラックパッド設定なし） + 個人用 |

## 非公開値の扱い（public リポジトリ対応）

このリポジトリは public のため、**社用ユーザー名・社用 email・社用固有ツール・Vault パス** などの非公開値はコミットしません。

- リポジトリ内にはダミーの `nix/local-example/flake.nix` のみを置く
- 各端末の `~/.config/dotfiles-local/flake.nix`（このリポジトリの git 管理外）に端末固有の値を置く
- `~/.config/dotfiles-local` は、別の private リポジトリにあるホスト別ディレクトリへのシンボリックリンクにしてもよい（`nix-switch.sh` がリンクを実体のパスに解決する）。新しい Mac でも同じ設定を再現できる
- `./scripts/nix-switch.sh` が `--override-input local path:$HOME/.config/dotfiles-local` を自動付与して適用する（`flake.lock` は書き換わらない）

## 新規 Mac のセットアップ手順

### 1コマンドでセットアップする（推奨）

まっさらな Mac では、次の1コマンドで Homebrew・Xcode Command Line Tools・Determinate Nix の導入、dotfiles の clone、nix-darwin 適用、`mise install`、`rexdiff install`、Claude Code 導入までを実行します。

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/qoo22633/dotfiles/main/bootstrap.sh)" -- private-macmini
# host: private-macbook | work-macbook | private-macmini
```

- リポジトリは `~/ghq/github.com/qoo22633/dotfiles` に clone されます（`DOTFILES_CLONE_DIR` で変更可能）。clone 済みなら `./bootstrap.sh <host>` で同じ処理を実行できます
- 初回は `~/.config/dotfiles-local/flake.nix` を作成して入力待ちになります。別のターミナルで `gitEmail` 等を編集してから Enter を押すと、そのまま `nix-switch` と `mise install` まで続行します（非対話実行では一度終了するので再実行してください）
- 非公開リポジトリの設定を使う場合は、先に `~/.config/dotfiles-local` をリンクしておきます
- 終わったら新しいターミナルを開き、`nvim -c 'Lazy restore'` と（個人端末なら）`pi` の `/login` を済ませます

### 手動でセットアップする場合

#### 1. リポジトリを clone して移動する

```bash
mkdir -p ~/ghq/github.com/qoo22633
git clone https://github.com/qoo22633/dotfiles.git ~/ghq/github.com/qoo22633/dotfiles
cd ~/ghq/github.com/qoo22633/dotfiles
```

まっさらな Mac では最初の `git clone` で Xcode Command Line Tools のインストール画面が出ることがあります。別の場所に clone した場合は、後の手順で作成する `~/.config/dotfiles-local/flake.nix` に `dotfilesDir = "<clone 先>";` を追記してください（既定は `~/ghq/github.com/qoo22633/dotfiles`）。

#### 2. Homebrew と Determinate Nix をインストールする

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

#### 3. 端末ローカル設定ファイルを作成する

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

#### 4. ビルド検証 → 適用 → `mise install`

```bash
./scripts/nix-switch.sh build private-macbook   # 適用せずビルドのみ検証
./scripts/nix-switch.sh private-macbook         # OS・home-manager へ反映
mise install                                    # 言語ランタイムと最新 AI CLI を導入
```

## Agent Skills の配置先

- **Pi・agy・Claude Code 共通**: 公開できるスキルを `home/.agents/skills/<名前>/SKILL.md` に置きます。`git add` で追跡対象にし、`nix-switch` を実行してください。Home Manager は同じソースを `~/.agents/skills/<名前>` と `~/.claude/skills/<名前>` にリンクします。CLI は起動し直してください。agy が `~/.agents/skills/` を読むには 1.5.16 以上が必要です。
- **Pi 専用**: `home/.pi/agent/skills/<名前>/` に置きます。個人プロファイルの `~/.pi/agent/skills/` にだけ配置されます。
- **固定した外部スキル**: [yomiyasu](https://github.com/nanaism/yomiyasu) と [Cursor 版 pstack](https://github.com/cursor/plugins/tree/main/pstack) は `flake.lock` で固定し、共通スキルと同じ場所に配置します。更新は `nix flake update yomiyasu cursor-plugins` の後に `nix-switch` を実行します。pstack は `pstack/skills/` のみを配置します。Cursor 専用機能、プラグインのサブエージェント、自動化は入りません。
- **その他の外部スキル**: 追加・更新には [Vercel の `skills` CLI](https://github.com/vercel-labs/skills) を使います。Home Manager と同じ名前を両方で管理しないでください。
- **社用 Claude Code 専用**: 社用端末の `~/.claude/skills/<名前>/` に直接置くか、非公開の作業コピーからスキル単位でリンクします。共通スキルと別名にしてください。

Pi に `pstack-claude` が入っている場合、共通配置の Cursor 版が同名のパッケージスキルより優先されます。Pi 向けの版を残すには、`pi config` で該当する共通スキルを無効にするか、`~/.pi/agent/settings.json` の既存の `skills` 配列に `"-~/.agents/skills/poteto-mode"` のように対象ディレクトリを列挙します。この設定は Pi にだけ効きます。

社用スキルのリンクを `nix-switch` で管理する場合は、社用端末の `~/.config/dotfiles-local/flake.nix` の `homeModule` に次の設定を追加します。スキル本体は `local` flake のディレクトリ外に置きます。Nix は flake 入力のディレクトリごと `/nix/store` にコピーするためです。次の例ではリンク先パスは Nix store に記録されますが、スキル本文はコピーされません。

```nix
homeModule = { config, ... }: {
  home.file.".claude/skills/work-example".source =
    config.lib.file.mkOutOfStoreSymlink
      "${config.home.homeDirectory}/.local/share/work-skills/work-example";
};
```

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
- 個人用アプリは `profile == "private"` の条件で追加します（例: `yab`）。Homebrew cask が存在しない GUI アプリ（OpenBot）は `nix/modules/home/profiles/private.nix` の activation で未導入時のみ公式 DMG から配置します。
- `~/.claude/` や `~/.pi/agent/`、`${XDG_CONFIG_HOME}/rex/` はランタイムデータ・認証情報と同居するため、必ずファイル／項目単位で管理しています。
