# Migrations（端末間の移行作業ガイド）

dotfiles の変更のうち、**`git pull` だけでは他の端末に反映されない作業**
（パッケージの入れ替え、ツールのインストール方法の変更、不要ファイルの削除など）を
1件1ファイルで記録するディレクトリ。

別の端末では Claude Code で `/dotfiles-migrate` を実行すれば、未適用の移行を判定して順に実行する。

## ファイル命名

```
migrations/YYYY-MM-DD-<kebab-case-summary>.md
```

- 日付はその移行を最初に行った日。ファイル名順 = 適用順
- `_` で始まるファイル（`_template.md`）と `README.md` は移行ではない

## 適用済みかどうかの判定

状態ファイルは持たない。各移行の **「完了チェック」** に書いたコマンドを実行し、
すべて期待どおりなら適用済みとみなす。そのため手順は冪等に書き、完了チェックは
「その端末の現在の状態」だけで判定できるものにする。

## 新しい移行を追加するとき

1. `_template.md` をコピーして `YYYY-MM-DD-<summary>.md` を作る
2. 最初の端末で実際に行った作業をもとに、**他の端末で必要な手順**を書く
   （リポジトリ側の変更はコミット済みで `git pull` で入る前提）
3. 移行を伴う変更と同じ PR に含める

## 一覧

| 日付 | 内容 |
| --- | --- |
| 2026-09-25 | [Claude Code を Homebrew cask から native install に移行](2026-09-25-claude-code-native-install.md) |
| 2026-10-18 | [dotfiles 運用を mise に移行（CLI ツール・環境変数・エイリアス・セットアップ）](2026-10-18-migrate-to-mise.md) |
| 2026-10-24 | [herdr / worktrunk を Homebrew から mise に移行](2026-10-24-herdr-worktrunk-to-mise.md) |
| 2026-11-01 | [デイリーノートへの作業ログ自動追記フックの導入](2026-11-01-daily-log-hook.md) |
| 2026-11-21 | [pi（コーディングエージェント）の導入とフッターのリンク](2026-11-21-pi-statusline.md) |
| 2026-12-05 | [pi に pi-vim を導入](2026-12-05-install-pi-vim.md) |
| 2026-12-07 | [ターミナルを Ghostty から Rex に置き換える](2026-12-07-ghostty-to-rex.md) |
| 2026-12-07 | [Ghostty の設定ディレクトリを削除する](2026-12-07-remove-ghostty-config.md) |
| 2026-12-07 | [gwscli と sentry-cli を mise で使う](2026-12-07-install-gwscli-and-sentry-cli.md) |
| 2026-12-05 | [pi に pi-reload-self を導入](2026-12-05-install-pi-reload-self.md) |
| 2026-12-05 | [pi の利用率ベースのモデル切り替えを廃止](2026-12-05-remove-pi-quota-router.md) |
| 2026-12-05 | [GPT をメイン、Go の DeepSeek を子と切替先にする](2026-12-05-pi-model-fallback.md) |
| 2026-12-05 | [Pi の変更前に既存パッケージを確認する skill を導入](2026-12-05-pi-plugin-first-skill.md) |
| 2026-12-05 | [Google 公式の gcloud skill を Pi に追加](2026-12-05-gcloud-skill.md) |
| 2026-12-05 | [Worktrunk 公式 skill を Pi に追加](2026-12-05-worktrunk-skill.md) |
| 2026-12-05 | [Pi に @nicknisi/pi-artifacts を追加](2026-12-05-install-pi-artifacts.md) |
| 2026-12-05 | [Terraform CLI を mise で使う](2026-12-05-install-terraform.md) |
| 2026-12-05 | [HashiCorp 公式の terraform-style-guide skill を Pi に追加](2026-12-05-terraform-style-guide-skill.md) |
| 2026-12-09 | [Pi に pi-codex-provider を追加](2026-12-09-install-pi-codex-provider.md) |
| 2026-12-09 | [Google Antigravity CLI を mise で使う](2026-12-09-install-antigravity-cli.md) |
| 2026-12-09 | [Rex の設定を dotfiles で管理する](2026-12-09-manage-rex-config.md) |
| 2026-12-09 | [Rex に GitHub パネルを追加する](2026-12-09-install-rex-github-panel.md) |
| 2026-12-09 | [Rex に WebKit ブラウザペインを追加する](2026-12-09-install-rexweb.md) |
| 2026-12-10 | [Pi に pi-advisor を追加する](2026-12-10-install-pi-advisor.md) |
| 2026-12-13 | [difit を削除する](2026-12-13-remove-difit.md) |
| 2026-12-13 | [Pi・agy・Claude Code の共通スキルへ移行](2026-12-13-share-agent-skills.md) |
| 2026-12-13 | [yomiyasu と pstack を共通スキルに追加](2026-12-13-add-shared-yomiyasu-pstack.md) |
| 2026-12-20 | [Pi のメインモデルを OpenCode Go の DeepSeek Flash に移行](2026-12-20-pi-opencode-go-main.md) |
