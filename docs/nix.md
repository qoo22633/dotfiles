# Nix (`nix-darwin`) 管理ガイド

macOS のシステム設定・Homebrew パッケージ・端末別構成を `nix-darwin`（Flakes）で宣言的に管理するためのドキュメントです。

## 役割分担（Nix と mise の共存）

| 層 | 担当 | 管理するもの |
|---|---|---|
| OS・GUI | `nix-darwin` | macOS `system.defaults`、Touch ID sudo、Homebrew Cask（`aerospace`, `rex-app`）、ホスト差分 |
| 安定 CLI・シェル・Git | `home-manager` | 安定 CLI、Zsh、Git + delta、env / alias、`private` / `work` 切替 |
| 動的ランタイム・最新 CLI | `mise` | 言語ランタイム（Node / Python / Go / Ruby / Terraform）、更新の速い AI 系 CLI |

## ホスト構成（2 軸のモジュール合成）

| ホスト名 | 用途 (`profile`) | 形態 (`formFactor`) | 主な違い |
|---|---|---|---|
| `private-macbook` | `private` | `laptop` | MacBook トラックパッド設定 + 個人用プロファイル |
| `work-macbook` | `work` | `laptop` | MacBook トラックパッド設定 + 社用プロファイル |
| `private-macmini` | `private` | `desktop` | 据え置き設定（トラックパッド設定なし） + 個人用プロファイル |

## 非公開値の扱い（public リポジトリ対応）

このリポジトリは public のため、**社用ユーザー名・社用 email・社用固有ツール・Vault パス** などの非公開値はコミットしません。

- リポジトリ内にはダミーの `nix/local-example/flake.nix` のみを置く
- 各端末の `~/.config/dotfiles-local/flake.nix`（git 管理外）に端末固有の値を置く
- `./scripts/nix-switch.sh` が `--override-input local path:$HOME/.config/dotfiles-local` を自動付与して適用する（`flake.lock` は書き換わらない）

## 初回セットアップ手順（Phase 1）

### 1. Nix をインストールする（Determinate Nix 推奨）

macOS アップデート耐性が高く、公式のアンインストーラーも備える Determinate Nix Installer を使用します。

```bash
curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install
```

インストール後、**新しいターミナルを開き直して** `nix --version` が通ることを確認します。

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

### 3. ビルド検証（OS へは未反映）

```bash
./scripts/nix-switch.sh build private-macbook
# 社用 PC の場合:
# ./scripts/nix-switch.sh build work-macbook
```

### 4. OS へ反映する（初回も 2 回目以降も同じコマンド）

```bash
./scripts/nix-switch.sh private-macbook
# mise タスクからも実行可能:
# mise run nix-switch private-macbook
```

初回適用時に `flake.lock` が生成されます。安定動作を確認できたら `flake.lock` をリポジトリにコミットして全端末のバージョンを揃えます。

## 日常の運用コマンド

```bash
# 変更を反映
./scripts/nix-switch.sh private-macbook

# 反映せずにビルドだけ検証
./scripts/nix-switch.sh build private-macbook

# 全ホストの評価チェック（local-example を使用）
./scripts/nix-switch.sh check

# Nix inputs（nixpkgs / nix-darwin）の更新
nix flake update
```

## 注意事項

- `nix/modules/darwin/base.nix` は Determinate Nix 前提で `nix.enable = false;` にしています。標準 Nix インストーラーを使う場合は `true` にしてください。
- `nix/modules/darwin/homebrew.nix` は `onActivation.cleanup = "none";` にしており、社用 PC 等で手動導入した Homebrew パッケージを削除しません。
- Phase 2 では安定 CLI・Zsh・Git・env / alias を `home-manager` で管理し、その他の `.config/*` シンボリックリンクは既存 `postinstall.sh` と共存します（Phase 3 でリンク管理も移行予定）。
