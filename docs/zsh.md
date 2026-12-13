# Zsh 設定

## ファイルの役割

| ファイル | 読まれるタイミング | 書くもの |
|---|---|---|
| `home/.zshenv` | 毎回（非対話シェル・スクリプト・エージェントの Bash ツールを含む） | mise shims の PATH 追加だけ |
| `home/.zshrc` | 対話シェルのみ | 関数の autoload、補完、vi モード、ツール初期化、キーバインド |
| `~/.config/mise/config.toml` | mise activate 時 | 環境変数（`[env]`）・エイリアス（`[shell_alias]`） |
| `~/.zshrc.local` | `.zshrc` の最後（存在するときだけ） | 端末固有の設定（git 管理外） |

環境変数とエイリアスは `.zshrc` に書かない。mise の `[env]` `[shell_alias]` に書く。

## `.zshrc` の読み込み順

順番に意味があるので、追加するときは位置に気をつける。

1. **関数**: `~/.config/zsh/functions/` を `fpath` に追加して autoload する
2. **補完**: `compinit`
3. **vi モード**: `bindkey -v`。キーマップを切り替えるため、fzf / zeno の `bindkey` より前に置く。`KEYTIMEOUT=10`
4. **ツール初期化**
   1. mise（`/opt/homebrew/bin/mise activate zsh`）: 以降のツールが PATH に載るよう最初に読む
   2. zoxide（`--cmd cd` で `cd` を置き換える）
   3. sheldon（プラグイン）
   4. fzf（`fzf --zsh`）
   5. worktrunk（`wt config shell init zsh`）
5. **キーバインド**: zeno は sheldon と fzf の後に設定する（`^R` を fzf から上書きするため）
6. `~/.zshrc.local`

各ツールは、インストールされているときだけ初期化する（`(( $+commands[...] ))`）。

## キーバインド

| キー | 動作 | 実装 |
|---|---|---|
| `Tab` | git の fuzzy 補完（該当しなければ fzf-tab） | zeno `zeno-completion` |
| `Ctrl-R` | プレビュー付き履歴検索 | zeno `zeno-history-selection` |
| `Ctrl-X s` | スニペットを選んで挿入 | zeno `zeno-insert-snippet` |
| `Ctrl-G` | ghq のリポジトリを fzf で選んで移動 | `ghq-fzf` |
| `Ctrl-X p` | 今のブランチの PR をブラウザで開く | `gh-open-pr` |
| `Ctrl-X r` | リポジトリのページをブラウザで開く | `gh-open-repo` |
| `Ctrl-B` | worktree・ローカルブランチを選ぶ（`Enter` で移動、`Alt-X` で強制せずに削除、`Esc` で閉じる） | Worktrunk `wt switch --branches` |
| `Ctrl-O` | PR を fzf で選ぶ（一覧で `Enter` はブラウザで開く、`=` は checkout） | `gh-pr-checkout-fzf` |
| `Ctrl-K` | port を使っているプロセスを fzf で選んで kill（`Enter` は SIGTERM、`Ctrl-K` で SIGKILL、`Tab` で複数選択） | `port-kill-fzf` |

## 自作関数（`.config/zsh/functions/`）

1 関数 1 ファイル。初回呼び出し時に読み込まれる。追加したら `.zshrc` の `autoload -Uz` 行にも名前を足す。

| 関数 | 内容 |
|---|---|
| `y` | yazi を起動し、終了時に yazi で開いていたディレクトリへ `cd` する |
| `ghq-fzf` | `Ctrl-G` 用の zle ウィジェット |
| `gh-open-pr` / `gh-open-repo` | `Ctrl-X p` / `Ctrl-X r` 用の zle ウィジェット |
| `gh-pr-checkout-fzf` | `Ctrl-O` 用の zle ウィジェット |
| `port-kill-fzf` | `Ctrl-K` 用の zle ウィジェット（LISTEN 中の port を fzf で選んで kill） |
| `vi-cursor-select` | vi モードに合わせてカーソル形状を変える（normal: ブロック / insert: 縦棒） |

## プラグイン（sheldon: `.config/sheldon/plugins.toml`）

| プラグイン | 用途 |
|---|---|
| zsh-abbr | 略語展開 |
| zsh-autosuggestions | 履歴からの入力候補 |
| zsh-syntax-highlighting | コマンドの色付け |
| zsh-completions / docker-zsh-completion | 補完定義 |
| spaceship-prompt | プロンプト |
| enhancd | ディレクトリ移動の拡張 |
| zsh-you-should-use | エイリアスがあるコマンドを打つと教えてくれる |
| fzf-tab | 補完候補を fzf で選ぶ |
| zeno.zsh | git の fuzzy 補完・履歴検索・スニペット（設定: `.config/zeno/config.yml`） |

## 略語とエイリアス

- **略語（zsh-abbr）**: `.config/zsh-abbr/user-abbreviations`。入力中にその場で展開される（例: `g` → `git`、`gst` → `git status`、`c` → `claude`）
- **エイリアス**: `nix/modules/home/zsh/aliases.nix`（例: `ls` → `eza`、`cat` → `bat`、`gsp`）
- **スニペット（zeno）**: `.config/zeno/config.yml`（例: git の引数位置で `B` → 今のブランチ名）

展開後のコマンドを履歴に残したいものは略語、関数のように振る舞わせたいものはエイリアスにしている。

## 補足

- atuin は mise の `[tools]` に入っているが、`.zshrc` では初期化していない（履歴検索は zeno の `Ctrl-R`）
