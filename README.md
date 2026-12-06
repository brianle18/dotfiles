# Neovim Config (`hc-branch`)

Personal Neovim configuration. Requires Neovim 0.12+.

This README describes **`hc-branch`**, a personal fork of `main`.
`main` is maintained separately and has its own README.
Changes from this branch are merged into `main` occasionally.
See [Differences from `main`](#differences-from-main) before merging in either direction.

Leader is the default `\`.

## Differences from `main`

| Area | `hc-branch` | `main` |
|------|-------------|--------|
| Editor options | `lua/options.lua`: absolute line numbers, `termguicolors` on | No `options.lua` |
| Line number keys | `\l` toggles numbers on/off; `\tl` toggles relative/absolute | `\l` toggles number + relative together |
| Copilot | Removed (`copilot.vim`, native `copilot` LSP, `autocomplete.lua`) | `copilot.vim` installed; `<C-J>` accepts a suggestion |
| Python type checking | ty (LSP) | basedpyright (LSP) + mypy (nvim-lint) |
| Python linting | ruff LSP only | ruff LSP + ruff through nvim-lint |
| Python formatting | `ruff_fix` → `ruff_organize_imports` → `ruff_format` on save | `ruff_format` only |
| LSP progress (noice) | Only ty's progress is shown | All servers |
| JS/TS formatting | Biome through conform; none-ls and prettier.nvim removed | none-ls format-on-save |
| OpenCode | Removed | `opencode.nvim` installed |
| Elixir | Removed (elixirls, vim-elixir, vim-mixer, vim-mix-format, `mix format`) | Installed |
| Obsidian | Removed (`obsidian.nvim` and `\fo`) | Enabled |
| NvimTree | Sorted by filetype, folders first | Default sort |
| Completion | Adds file-path source and `:` / `/` command-line completion | LSP, LuaSnip, buffer, dadbod only |
| Colour codes | nvim-colorizer (catgoose fork) set up | Not set up |
| nvim-lspconfig | Loaded at startup, so servers without `cmd` start; servers installed through Mason | Lazy-loaded (never loads) |
| sqlls, ruby_lsp | Disabled | sqlls disabled, ruby_lsp enabled |
| MarkdownPreview build | `yarn` (respects `app/yarn.lock`) | `npm install` (preview server crashes) |
| Julia | JETLS (LSP) + Runic (conform) | Not set up |
| Unused plugins | Removed mason-lspconfig, tree-sitter-sql, cmp-omni, mcphub.nvim, glow, render-markdown, vim-ripgrep, dbext, `ts.lua` | Installed |

Merge `README.md` by hand. Each branch keeps its own README.

## Load order (`init.lua`)

```lua
require("plugins")            -- lazy.nvim specs
require("options")            -- editor options (hc-branch only); before colours so termguicolors is set first
require("colours")            -- colorscheme + lualine + colorizer
require("mappings")
require("diag")
require("lsp")
require("linting")
require("ts_native")          -- native Tree-sitter
require("search")
require("telescope_multigrep")
require("lualine_python")
require("format")
require("snippet")
require("frontend")
require("languages")
require("sql")
require("images")
require("csv_freeze")
```

The following files exist but are **not loaded**: `vimtex.lua`.

## Structure

| File | Purpose |
|------|---------|
| `lua/plugins.lua` | Plugin list (lazy.nvim) |
| `lua/options.lua` | Editor options: line numbers, `termguicolors` |
| `lua/colours.lua` | Colorscheme + statusline and winbar (lualine) |
| `lua/mappings.lua` | Core keymaps |
| `lua/diag.lua` | Diagnostic display, lsp_lines, LSP messages through nvim-notify |
| `lua/lsp.lua` | LSP server configs (native `vim.lsp` API) |
| `lua/linting.lua` | Linter config (nvim-lint) |
| `lua/format.lua` | Indentation options + formatter config (conform.nvim) |
| `lua/ts_native.lua` | Native Tree-sitter highlighting, textobjects, dotenv detection, context commentstring for `gc` |
| `lua/search.lua` | Search options, Telescope, NvimTree, Oil |
| `lua/telescope_multigrep.lua` | Custom multi-grep picker |
| `lua/lualine_python.lua` | Custom lualine Python component |
| `lua/snippet.lua` | LuaSnip + nvim-cmp completion |
| `lua/frontend.lua` | nx.nvim |
| `lua/languages.lua` | Misc language globals |
| `lua/sql.lua` | Disables diagnostic virtual text (dadbod notes kept as comments) |
| `lua/images.lua` | `:ImageUrl`: view images from URLs |
| `lua/csv_freeze.lua` | `:CsvFreezeColumn`: frozen leading CSV column(s) |
| `lua/vimtex.lua` | vimtex config (not loaded) |
| `after/ftplugin/sql.lua` | Force Tree-sitter active for SQL buffers |
| `after/syntax/sql.vim` | Jinja vim-regex syntax (disabled) |
| `after/queries/python/injections.scm` | SQL injection into Python strings |
| `after/queries/sql/{highlights,injections}.scm` | SQL Tree-sitter query extensions |
| `after/queries/jinja/injections.scm` | Jinja injections |
| `.tool-versions` | asdf runtime versions (nodejs, rust, python, lua, lua-language-server) |

## LSPs

Uses the Neovim 0.12 native LSP API (`vim.lsp.config` / `vim.lsp.enable`). Mason is set up for installing servers. Every other enabled server is installed through Mason. nvim-lspconfig is loaded at startup (`lazy = false`): servers configured without `cmd` (html, vimls, dockerls, graphql, tinymist, gh_actions_ls) get their default `cmd` from its `lsp/` directory. Mason's bin directory comes first on Neovim's `PATH`, so its `lua-language-server` is used over the asdf one in `.tool-versions`.

`ty` and `ruff` must be on `PATH`. `ty` is installed with `pip install ty` into the global pyenv Python (run `pyenv rehash` afterwards). Don't also install it with Mason: Mason's bin directory comes first on Neovim's `PATH`, so its copy would be used instead. `ruff` is in `~/.local/bin`.

`jetls` and `runic` are Julia Pkg apps in `~/.julia/bin`, which `lsp.lua` adds to Neovim's `PATH`. Install or update (needs Julia ≥ 1.12.2; reinstall after upgrading Julia):

```sh
julia -e 'using Pkg; Pkg.Apps.add("Runic"); Pkg.Apps.add(; url="https://github.com/aviatesk/JETLS.jl", rev="release")'
```

| Language | Server | Status / notes |
|----------|--------|----------------|
| TypeScript | tsc (`tsc --lsp --stdio`) | Enabled; `ts_ls` is commented out |
| JS/TS | biome | Configured, **not enabled** (Biome is used through conform and nvim-lint) |
| Python | ty, ruff | Both enabled. ty does type checking and language features; it finds the project `.venv` / `$VIRTUAL_ENV` on its own. ruff does linting |
| Lua | lua_ls | Neovim runtime-aware (LuaJIT, `VIMRUNTIME` library) |
| Ruby | ruby_lsp | Configured, disabled (Mason's install needs Ruby ≥ 2.7; system Ruby is 2.6) |
| Bash | bashls | `sh`, `bash`, `env` filetypes |
| SQL | sqlls | Configured, disabled (installed through Mason, but crashes on start under Node 26). `adapter = "mysql"` |
| dbt | dbtls | Configured, disabled; roots at `dbt_project.yml` |
| HTML | html | |
| Vimscript | vimls | |
| Dockerfile | dockerls | |
| GraphQL | graphql | Also attaches to TS/TSX/JSX |
| Typst | tinymist | |
| Julia | jetls | JETLS.jl: diagnostics (unused bindings, undefined names, type errors) and language features. Roots at `Project.toml`. Run `Pkg.instantiate()` in the project first, or JETLS asks to. Still marked experimental upstream |
| GitHub Actions | gh_actions_ls | YAML files |

### LSP keymaps (buffer-local, on attach)

| Key | Action |
|-----|--------|
| `gd` | Go to definition |
| `gD` | Go to declaration |
| `gi` | Go to implementation |
| `gr` | References |
| `K` | Hover docs |
| `<C-k>` | Signature help (shadows window-up in LSP buffers) |
| `\cr` | Rename symbol |
| `\gca` | Code action |
| `\cf` | Format buffer (calls the removed `vim.lsp.buf.formatting()`; see Known issues) |
| `\cd` | Open diagnostics float |
| `[d` / `]d` | Prev / next diagnostic |

## Linters (nvim-lint)

| Filetype | Linter |
|----------|--------|
| JavaScript / TypeScript / JSON / JSONC | biomejs (project-local `node_modules/.bin/biome` preferred; runs from the nearest `biome.json`) |
| Python | None. Type checking comes from the ty LSP and linting from the ruff LSP |
| `env` | dotenv_linter |
| SQL | sqlfluff (configured for Snowflake, disabled) |
| Julia | None. Diagnostics come from the jetls LSP |

Linting runs on `BufEnter`, `BufWritePost` and `InsertLeave`. Manual trigger: `\lf`.

## Formatters (conform.nvim)

| Filetype | Formatter |
|----------|-----------|
| Lua | stylua (4-space indent) |
| JSON | jq |
| Python | ruff_fix → ruff_organize_imports → ruff_format |
| Typst | prettypst |
| Julia | runic (Runic.jl, no options) |
| JS / JSX / TS / TSX | biome (project-local binary) |
| All files | injected-language formatting, trim whitespace |

Format on save is on, with a 10 s timeout and `lsp_format = "fallback"`.

Indentation: 4 spaces, `expandtab`, `smartindent`, `wrap` on.

## Theme

gruvbox-material (hard, dark background) with `termguicolors` on (`options.lua`).
tokyonight is installed as an alternative. Preview colorschemes with `\ft`.
nvim-colorizer (catgoose fork) shows colour codes (`#d3869b`, `rgb(...)`, `Red`) in their colour. It needs `termguicolors`, which is why `options.lua` loads before `colours.lua`.

### Statusline (lualine)

| Section | Content |
|---------|---------|
| A | Mode |
| B | Git branch (names over 20 chars become `first9...last8`), diff, diagnostics |
| C | Empty (the filename is in the winbar) |
| X | Active LSPs, failed LSPs (red), active / failed linters, active / failed formatters, encoding, fileformat, filetype |
| Y | Scroll percentage |
| Z | Line / column |

Unfocused windows show a shorter bar: diagnostics and git diff on the left; filetype, scroll percentage and line / column on the right.

### Winbar (top of each window)

The file path relative to the working directory, centred, in every window, focused or not. Not shown over NvimTree. lualine shortens folder names in narrow windows (e.g. `s/p/module.py`).

## Tree-sitter (native)

`ts_native.lua` starts highlighting with `vim.treesitter.start()` from a scheduled `FileType` autocmd, so it runs after the other FileType handlers.
nvim-treesitter (`main` branch) is used only for parsers and queries.
Install parsers manually with `:TSInstall <language>`. Nothing is auto-installed.
Installed: javascript, python, sql, tsx, typescript. `after/ftplugin/sql.lua` needs the `sql` parser.

- Buffers without an installed parser keep Vim syntax highlighting.
- LaTeX is left to vimtex.
- `.env.*` → `dotenv` filetype, highlighted with the `bash` parser. `.env.*.example` → `conf`.
- `\ts` force-starts Tree-sitter in the current buffer.
- Built-in `gc` / `gcc` get their commentstring from `ts_context_commentstring` (through a `vim.filetype.get_option` wrapper), e.g. `{/* */}` inside JSX. This needs the file's parser; without it, the filetype's `commentstring` is used.

### Textobjects

| Key | Object |
|-----|--------|
| `ad` / `id` | Block outer / inner |
| `af` / `if` | Function outer / inner |
| `ap` / `ip` | Parameter outer / inner |

### Motions

| Key | Motion |
|-----|--------|
| `]m` / `[m` | Next / prev function start |
| `]M` / `[M` | Next / prev function end |
| `]p` / `[p` | Next / prev parameter start |
| `]P` / `[P` | Next / prev parameter end |
| `]]` / `[[` | Next / prev class start |
| `][` / `[]` | Next / prev class end |

## Completion (nvim-cmp + LuaSnip)

Sources: LSP, LuaSnip, file paths, then buffer, vim-dadbod-completion.
Command line: after `:` it completes commands and paths; after `/` / `?` it completes words from the buffer (3+ characters).

| Key | Action |
|-----|--------|
| `<C-Space>` | Trigger completion |
| `<CR>` | Confirm selection |
| `<Tab>` / `<S-Tab>` | Next / prev item, or expand / jump snippet |
| `<C-b>` / `<C-f>` | Scroll docs |
| `<C-e>` | Abort |

### Snippets (LuaSnip, VS Code-style snippets lazy-loaded)

| Key | Action |
|-----|--------|
| `<C-K>` (insert) | Expand snippet |
| `<C-L>` (insert/select) | Jump forward |
| `<C-J>` (insert/select) | Jump backward |
| `<C-E>` (insert/select) | Cycle choice node |

## AI tools

### Claude Code (`claudecode.nvim`)

| Key | Action |
|-----|--------|
| `\ac` | Toggle Claude |
| `\af` | Focus Claude |
| `\ar` | Resume session |
| `\aC` | Continue session |
| `\am` | Select model |
| `\ab` | Add current buffer |
| `\as` (visual) | Send selection |
| `\as` (NvimTree / Oil) | Add file |
| `\aa` / `\ad` | Accept / deny diff |

## Key mappings

### Navigation and toggles

| Key | Action |
|-----|--------|
| `<C-h/j/k/l>` | Move between windows |
| `-` | Open parent directory (Oil) |
| `\t` | Toggle NvimTree (reveal current file) |
| `\u` | Toggle undotree |
| `\l` | Toggle line numbers on/off |
| `\tl` | Switch relative / absolute line numbers |
| `\m` | Toggle mouse |
| `\o` | Toggle paste mode |
| `\c` | Clear search highlight |
| `\p` | Print full file path |

### Commenting

| Key | Action |
|-----|--------|
| `gcc` / `gc{motion}` / `gc` (visual) | Toggle comment (Neovim built-in; a selection is toggled as one block) |
| `\ci` (normal / visual) | Invert comment state of each line (nerdcommenter) |
| `\cc` / `\cu` | Comment / uncomment (nerdcommenter) |

`\c` is also mapped to clear search highlight, so Neovim waits briefly after `\c` for the rest of a nerdcommenter key.

### Search (Telescope)

| Key | Action |
|-----|--------|
| `tt` | Open Telescope |
| `\ff` | Find files |
| `\fg` | Multi-grep (search term, two spaces, file glob) |
| `\fw` | Grep current word |
| `\fb` | Buffers |
| `\fh` | Help tags |
| `\fc` | Commands |
| `\fd` / `\fr` | LSP definitions / references |
| `\fk` | Keymaps |
| `\fws` / `\fds` | Workspace / document symbols |
| `\fn` | Notifications |
| `\fa` | Code actions |
| `\ft` | Colorscheme picker with live preview |

Search is case-insensitive unless the pattern has capitals (`ignorecase` + `smartcase`).

### Oil

| Key | Action |
|-----|--------|
| `-` | Open parent directory |
| `\st` | Sort by modified time |
| `\sn` | Sort by name |

Oil shows icon, size and mtime columns.

### Diagnostics

| Key | Action |
|-----|--------|
| `\sd` | Diagnostics float |
| `\ll` | Toggle lsp_lines |
| `<Space>d` | Toggle diagnostics |

### Git / diff

| Key | Action |
|-----|--------|
| `\gg` | GitGraph (all branches, 5000 commits); select a commit or range to open Diffview |
| `\gl` | `diffget LOCAL` (3-way merge) |
| `\gr` | `diffget REMOTE` |
| `\gb` | `diffget BASE` |

Use `[c` / `]c` to jump between hunks. Diffview's `:DiffviewOpen` hides untracked files (`-uno`).

### CSV (`csvview.nvim`)

| Key / command | Action |
|---------------|--------|
| `\cv` | Toggle CSV view |
| `<Tab>` / `<S-Tab>` | Next / prev field |
| `<Enter>` / `<S-Enter>` | Next / prev row, same column |
| `if` / `af` | Field textobject |
| `:CsvFreezeColumn [n]` | Toggle a scroll-bound pane freezing the first `n` columns (default 1) |

### Images

| Key / command | Action |
|---------------|--------|
| `:ImageUrl <url>` | Download and show an image in a right split (snacks.image; Kitty graphics protocol) |
| `\iv` | View the image URL under the cursor |

Downloads are cached in `stdpath("cache")/image-url`. The file type comes from the response's Content-Type, so URLs with query strings or no extension work.

### Language-specific

| Key | Action |
|-----|--------|
| `gs` | dbt: go to schema file (requires dbtls) |
| `\nx` | nx actions (Telescope) |

## Notable plugins

| Plugin | Purpose |
|--------|---------|
| lazy.nvim | Plugin manager |
| gruvbox-material, tokyonight, nvim-colorizer | Colours |
| lualine | Statusline, winbar |
| nvim-treesitter (+ textobjects) | Parsers, queries, textobjects |
| mason.nvim | LSP server installer |
| nvim-cmp, LuaSnip | Completion, snippets |
| Telescope (+ ui-select) | Fuzzy finder |
| nvim-tree, Oil | File tree, file browser |
| vim-fugitive, vim-gitgutter | Git |
| gitgraph.nvim, diffview.nvim | Git graph + diffs |
| vim-dirdiff | Directory diff |
| undotree | Undo history |
| conform.nvim, nvim-lint | Formatting, linting |
| lsp_lines | Inline diagnostics |
| noice.nvim, nvim-notify | UI messages, notifications; LSP progress shown for ty only |
| snacks.nvim | Image rendering |
| claudecode.nvim | AI tools |
| markdown-preview.nvim | `:MarkdownPreview` in the browser (built with `yarn` so `app/yarn.lock` is respected) |
| mermaid.nvim | Mermaid diagrams |
| typst-preview.nvim | Live Typst preview |
| vimtex | LaTeX |
| csvview.nvim | CSV / TSV table view |
| vim-dadbod (+ UI, completion) | SQL |
| nx.nvim | Nx monorepo actions |
| nerdcommenter, nvim-ts-context-commentstring | Commenting (`gc` is built-in) |
| vim-surround, vim-unimpaired, delimitMate, vim-easy-align | Editing |
| rainbow-delimiters, todo-comments, highlight-whitespace | Highlighting |

## Known issues

- `\cf` calls `vim.lsp.buf.formatting()`, which no longer exists in Neovim 0.12. Use format-on-save, or change it to `vim.lsp.buf.format()`.
- `.env.*` files get the `dotenv` filetype, but `bashls` and `dotenv_linter` are registered for `env`. Neither attaches to those files.
- In LSP buffers, the buffer-local `<C-k>` (signature help) overrides window-up navigation.

## Notes

- `after/ftplugin/sql.lua` force-calls `vim.treesitter.start()` so `syntax.vim`'s FileType autocmd can't disable Tree-sitter in SQL buffers.
- Python SQL injection highlights SQL inside `pd.read_sql(...)`, `cursor.execute(...)`, and string literals that look like SELECT/INSERT/UPDATE/DELETE.
- The dbt `gs` mapping sends `workspace/executeCommand` to dbtls directly, so the request doesn't go to other LSP clients.
- LSP `window/showMessage` notifications go through nvim-notify. Errors and warnings stay on screen until dismissed.
