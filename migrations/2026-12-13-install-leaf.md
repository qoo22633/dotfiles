# leaf を mise で使う

- 日付: 2026-12-13

## 背景

ターミナルで PDF・Markdown・EPUB・Web 記事を読み、Git diff / GitHub PR レビューやコーディングエージェントへの質問・プランレビューまで行える [leaf](https://leaf.dipxsy.app/)（[DeepanshuMishraa/leaf](https://github.com/DeepanshuMishraa/leaf)）を `.config/mise/config.toml` に GitHub バックエンドで追加した。更新頻度が高く nixpkgs 外のため mise で管理する。Rex のネイティブプラグインとして組み込める。

## 前提

- `git pull` で dotfiles を更新済みであること。

## 完了チェック

以下が期待どおりなら適用済み。手順は不要。

```bash
leaf --version   # 期待: leaf のバージョンが表示される
```

## 手順

1. `mise install "github:DeepanshuMishraa/leaf"` を実行する。
2. Rex プラグインとして組み込む場合は `leaf rex install` を実行する（コマンドパレットに Leaf のアクションが並ぶ）。
3. コーディングエージェント連携を使う場合は `leaf agent setup` を実行する（各エージェントに leaf のスキルを教える）。

## 確認

```bash
leaf --version
leaf open README.md   # Markdown が整形表示されれば OK
```

## 注意点・トラブルシュート

- nixpkgs 版 `mise 2026.11.6`（macOS `native-tls` ビルド）では、Sigstore TUF の TLS 1.3 必須化による既知バグ（`jdx/mise#16389`）で `bad protocol version` になりインストールに失敗することがある。その場合は一時的に `MISE_GITHUB_ATTESTATIONS=false mise install "github:DeepanshuMishraa/leaf"` を実行する。
- `leaf upgrade` は自己更新するが、mise 管理下では使わず `mise upgrade` に任せる。
