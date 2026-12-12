# Mole を mise で使う

- 日付: 2026-12-13

## 背景

macOS 向けのシステムクリーンアップ・最適化 CLI [tw93/Mole](https://github.com/tw93/Mole)（コマンドは `mo` / `mole`）を `.config/mise/config.toml` に追加した。`nixpkgs` の `pkgs.mole` は別ツール（SSH トンネル）であり、`tw93/Mole` は更新頻度が高いため mise の公式レジストリ経由で管理する。

## 前提

- `git pull` で dotfiles を更新済みであること。

## 完了チェック

以下が期待どおりなら適用済み。手順は不要。

```bash
mo --version   # 期待: Mole version ... が表示される
```

## 手順

1. `mise install mole` を実行する。

## 確認

```bash
mo --version
```

## 注意点・トラブルシュート

- nixpkgs 版 `mise 2026.11.6`（macOS `native-tls` ビルド）では、Sigstore TUF（`tuf-repo-cdn.sigstore.dev`）の TLS 1.3 必須化による既知バグ（`jdx/mise#16389`）で `bad protocol version` になりインストールに失敗することがある。その場合は一時的に `MISE_GITHUB_ATTESTATIONS=false mise install mole` を実行する（`nixpkgs` の `mise` が `rustls` ビルド版に更新されれば不要）。
- `mo clean` はゴミ箱に入れずファイルを永久削除する。実行前に `mo clean --dry-run` で削除候補を確認し、残したいパスは `mo clean --whitelist` で保護する。
