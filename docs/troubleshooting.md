# トラブルシューティング

## セットアップ・リンク

### コマンドが見つからない

1. `mise ls` でツールが入っているか確認する。入っていなければ `mise install`
2. 対話シェルなら `exec zsh` で読み直す
3. スクリプトやエージェントの Bash ツール（非対話シェル）なら、`~/.zshenv` が mise shims を PATH に足しているか確認する

```bash
echo $PATH | tr ':' '\n' | grep mise
```

mise Registry にないツール（`borders`、GUI アプリ）は Brewfile で入る。`brew bundle check --global` で確認する。

### mise の設定が反映されない

```bash
mise doctor
ls -la ~/.config/mise   # dotfiles/.config/mise へのリンクになっているか
mise env                # [env] の値
```

### シンボリックリンクがおかしい

```bash
mise run link
```

何度実行しても安全。既存のファイルは `~/.dotfiles_backup/<timestamp>/` に退避してから置き換える。
`~/.config/` や `~/.claude/` を手で `rm -rf` / `mv` しない（`AGENTS.md` のインシデント参照）。

### 他の端末で `git pull` しても変わらない

パッケージの入れ替えなど、`git pull` だけでは反映されない作業は `migrations/` にある。
エージェントで `/dotfiles-migrate` を実行すると、未適用のものだけを順に適用する。

## Zsh

### プラグインが読み込まれない

```bash
sheldon lock --update   # プラグインを取り直す
exec zsh
```

### 起動時のエラーを調べる

```bash
zsh -xv 2>&1 | less
```

## Neovim

### プラグインが壊れた・動かない

```vim
:Lazy            " 状態を確認
:Lazy restore    " lazy-lock.json の版に戻す
:Lazy log <name> " 更新履歴
:checkhealth
:messages
```

upstream の壊れたコミットを踏んだときは、`lazy-lock.json` を前のコミットに戻して `:Lazy restore` する。

### Sidekick（Claude）が開かない

1. `claude` コマンドが PATH にあるか確認する（`command -v claude`）
2. `:checkhealth` でエラーが出ていないか確認する
3. Neovim を再起動する

### Ruby LSP が起動しない

**症状**: Ruby のファイルを開くと `Client ruby_lsp quit with exit code 1` が出る。

**原因の候補**: プロジェクトが要求する Ruby が入っていない、または mise がシステムの Ruby（2.6）を使っている。

```bash
cat .ruby-version
mise current ruby   # .ruby-version と同じ版になっているか
mise install        # 足りない Ruby を入れる
```

それでも直らなければ、`:Mason` で ruby-lsp を入れ直し、ログを確認する。

```bash
tail -100 ~/.local/state/nvim/lsp.log
```
