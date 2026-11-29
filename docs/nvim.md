# Neovim 設定

LazyVim をベースにした設定。場所は `.config/nvim/`（`~/.config/nvim` にリンクされる）。

## 構成

```
.config/nvim/
├── init.lua
├── lazy-lock.json          # プラグインのバージョン固定（git 管理。運用は AGENTS.md）
├── lua/
│   ├── config/
│   │   ├── lazy.lua        # lazy.nvim と LazyVim extras の読み込み
│   │   ├── options.lua     # localleader = ","、相対行番号を無効化
│   │   ├── keymaps.lua     # Rails / Ruby / React 用のキーマップ
│   │   └── autocmds.lua    # Ruby / ERB の filetype、Ruby の保存時フォーマット
│   ├── plugins/            # 1 ファイル 1 テーマのプラグイン設定（下の表）
│   └── utils/herdr.lua     # herdr のエージェントにファイルパスを送る処理
└── scripts/rich-copy.swift # Slack 用リッチテキストコピー（pandoc と組み合わせて使う）
```

`lua/plugins/example.lua` は LazyVim のサンプルで、何も読み込まない。

## LazyVim extras（`config/lazy.lua`）

`lang.typescript` / `lang.json` / `lang.rust` / `lang.ruby` / `linting.eslint` / `formatting.prettier`

`version = false`（常に最新コミット）で、`checker` は無効。更新の手順は `AGENTS.md` の「Neovim プラグイン管理」を参照。

## プラグイン（`lua/plugins/`）

| ファイル | プラグイン | 用途 |
|---|---|---|
| `sidekick.lua` | folke/sidekick.nvim | AI CLI（Claude）を右側のターミナルで開く、NES（Next Edit Suggestions） |
| `copilot.lua` | github/copilot.vim | Copilot の補完（NES の提供元） |
| `herdr.lua` | snacks.nvim の terminal | herdr（エージェントマルチプレクサ）を開く・パスを送る |
| `termite.lua` | ruicsh/termite.nvim | ターミナルのトグル |
| `snacks.lua` | folke/snacks.nvim | picker で隠しファイルも表示する |
| `blame.lua` | FabijanZulj/blame.nvim | git blame（コミットを開くとき origin → upstream の順で URL を探す） |
| `diffview.lua` | sindrets/diffview.nvim | 差分・ファイル履歴 |
| `github-url.lua` | linrongbin16/gitlinker.nvim | GitHub の URL をコピー・ブラウザで開く |
| `octo.lua` | pwntester/octo.nvim | Issue / PR を Neovim で扱う |
| `markview.lua` | OXY2DEV/markview.nvim | markdown のレンダリング |
| `rails.lua` | vim-rails, vim-ruby, vim-rspec, vim-dadbod など | Rails 開発、ruby-lsp の設定 |
| `react.lua` | typescript-tools, neotest, package-info など | React / TypeScript 開発 |
| `mason.lua` | mason.nvim | UI の設定（起動時の更新チェックを無効化） |
| `lazy-config.lua` | lazy.nvim, conform.nvim | luarocks を使わない、YAML で prettier を使わない |

## キーマップ

### AI・エージェント

| キー | 動作 | 設定 |
|---|---|---|
| `Tab`（ノーマル） | NES の候補へ移動・適用（候補がなければ通常の Tab） | `sidekick.lua` |
| `Ctrl-.` / `<leader>cc` | Claude をトグル | `sidekick.lua` |
| `<leader>cf` | Claude にフォーカス | `sidekick.lua` |
| `<leader>cd` | Claude のセッションを閉じる | `sidekick.lua` |
| `<leader>cb` | 今のバッファを送る | `sidekick.lua` |
| `<leader>cs`（ビジュアル） | 選択範囲を送る | `sidekick.lua` |
| `<leader>ct` | カーソル位置（this）を送る | `sidekick.lua` |
| `<leader>cp` | プロンプトを選んで送る | `sidekick.lua` |
| `<leader>H` | herdr をフロートで開く | `herdr.lua` |
| `<leader>zf` | ファイルパスを herdr のエージェントに送る | `herdr.lua` |
| `<leader>zl`（ビジュアル） | ファイルパスと行範囲を herdr のエージェントに送る | `herdr.lua` |

Sidekick のターミナルでは `Esc Esc` でターミナルモードを抜け、`q` で隠し、`Ctrl-N` で複数行プロンプト用の `sidekick://prompt` バッファを開く（`Enter` で送信）。

### Git・GitHub

| キー | 動作 |
|---|---|
| `<leader>gb` / `<leader>gv` | blame をウィンドウ / 行末に表示 |
| `<leader>gd` / `<leader>gD` | Diffview を開く / 閉じる |
| `<leader>gh` / `<leader>gH` | 今のファイル / 全体の履歴 |
| `<leader>gy` / `<leader>gY` | GitHub の URL をコピー / ブラウザで開く |
| `<leader>oi` `op` `od` `on` | Octo で Issue / PR / Discussion / 通知の一覧 |
| `<leader>os` `ob` `oc` | Octo で検索 / PR をブラウザで / PR を作成 |

### その他

| キー | 動作 |
|---|---|
| `Ctrl-/` | ターミナルをトグル（termite） |
| `<leader>mp` `mt` `mh` | markview の分割プレビュー / 描画の切り替え / hybrid モード（markdown のみ） |
| `<leader>D` | DBUI をトグル |
| `<leader>ys` | markdown を Slack 用リッチテキストとしてコピー（pandoc + `scripts/rich-copy.swift`。`keymaps.lua`） |

Rails / React 用のキーマップは `keymaps.lua`、`rails.lua`、`react.lua` を参照。`keymaps.lua` のものは、カレントディレクトリに `app/`（Rails）や `src/`・`package.json`（React）があるときだけ設定される。

### 重複しているキーマップ

同じキーが複数の場所で定義されている。後から読まれたほうが勝つので、意図しない動きをしたらここを疑う。

| キー | 定義している場所 |
|---|---|
| `<leader>cc` | `sidekick.lua`（Claude）/ `keymaps.lua`（React プロジェクトで `src/components/` を開く） |
| `<leader>cp` | `sidekick.lua`（プロンプト）/ `keymaps.lua`（React プロジェクトで `src/pages/` を開く） |
| `<leader>tf` | `rails.lua`（RSpec）/ `react.lua`（neotest） |
| `<leader>ta` | `rails.lua`（RSpec）/ `keymaps.lua`（React プロジェクトで TypeScript の import 追加） |
| `<leader>tr` `to` | `react.lua`（neotest）/ `keymaps.lua`（React プロジェクトで TypeScript の操作） |
| `<leader>fc` `ft` | `rails.lua`（Rails のファイル検索）/ `react.lua`（React のファイル検索） |
| `<leader>ds` | `keymaps.lua` の Rails（`db:seed`）/ React（`npm run dev`） |

## 言語サポート

- **Ruby / Rails**: ruby-lsp は mason が入れる（`mason = false` にするとバイナリの用意が手動になるため）。Ruby のバージョンは mise が `.ruby-version` から選ぶ（`config.toml` の `idiomatic_version_file_enable_tools`）。フォーマッタとリンタは rubocop
- **TypeScript / React**: typescript-tools.nvim、テストは neotest（jest / vitest）
- **Rust**: LazyVim の `lang.rust` extra

## プラグイン設定を書くときの注意

- プラグインのモジュールを `require` する必要があるときは、`opts` ではなく `config` 関数の中で呼ぶ。`opts` のテーブルはプラグインの読み込み前に評価されるため、`require` が失敗する
- キーマップには `desc` を付ける（which-key に表示される）
- `lazy = false` のプラグインでは lazy.nvim の `keys` が使えない。`markview.lua` のように autocmd で buffer-local にマップする
