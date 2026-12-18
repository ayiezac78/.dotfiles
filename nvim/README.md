# Neovim Config

A small Neovim setup built on native features: the built-in package manager (`vim.pack`), the built-in LSP client, and Tree-sitter. No plugin manager needed; completion comes from blink.cmp.

## Requirements

- **Neovim 0.12+** (uses `vim.pack`, `:restart`, and `vim.v.startreason`)
- `git` (for installing plugins)
- A [Nerd Font](https://www.nerdfonts.com/) (for icons)
- `ripgrep` (for Telescope live grep)
- A C compiler and `tree-sitter` CLI (for building parsers)
- `npm` (some LSP configs look up global packages)
- `lazygit` (optional, for `<leader>gg`)
- Rust toolchain via `rustup` (optional, for Rust; see [Rust](#rust))

Language servers and formatters are **not** installed automatically. Install the ones you need and make sure they're on your `$PATH`:

| Language | LSP | Formatter |
| --- | --- | --- |
| Lua | `lua-language-server` | `stylua` |
| Python | `pyrefly`, `ruff` | `ruff` |
| Go | `gopls` (+ `golangci-lint` via nvim-lint) | `goimports`, `gofmt` |
| Rust | `rust-analyzer` (started by rustaceanvim) | `rustfmt` |
| TOML | `taplo` | `taplo` |
| JS / TS | `vtsls`, `biome` | `biome` → `prettier` fallback |
| Vue | `vue-language-server` (+ `vtsls`) | `prettier` |
| Astro | `astro-ls` (needs `typescript`) | `prettier` |
| HTML / CSS / JSON | `vscode-langservers-extracted` | `biome` → `prettier` fallback |
| YAML | `yaml-language-server` | `prettier` |
| Dockerfile | `docker-language-server` | — |
| Markdown | — | `prettier` |

### Rust

```sh
rustup component add rust-analyzer rustfmt clippy
brew install taplo
```

Debugging uses [codelldb](https://github.com/vadimcn/codelldb), which isn't on Homebrew. Download the `.vsix` for your platform from its releases and unzip it to `~/.local/share/codelldb/`, so the adapter lives at `~/.local/share/codelldb/extension/adapter/codelldb`:

```sh
mkdir -p ~/.local/share/codelldb && cd ~/.local/share/codelldb
curl -fsSLO https://github.com/vadimcn/codelldb/releases/download/v1.12.3/codelldb-darwin-arm64.vsix
unzip -q codelldb-darwin-arm64.vsix && rm codelldb-darwin-arm64.vsix
```

If codelldb is missing, everything else still works; only debugging is unavailable.

### Debuggers for Go and Python

```sh
brew install delve                     # Go (dlv)
uv venv ~/.local/share/debugpy/venv   # Python (debugpy in its own venv)
uv pip install --python ~/.local/share/debugpy/venv/bin/python debugpy
```

The Python program being debugged runs with `$VIRTUAL_ENV` or the project's `.venv` when one exists. Without the debugpy venv, Python debugging is simply not set up, and `<leader>DT` in a Python file shows a warning instead.

### Other tools

```sh
brew install golangci-lint docker-language-server
```

## Install

```sh
git clone <this-repo> ~/.config/nvim
nvim
```

Plugins install on first launch.

## Layout

```
init.lua                 -- entry point, loads lua/config
lua/config/
  options.lua            -- editor options, leader key, custom statusline
  keymaps.lua            -- all global keymaps
  plugins.lua            -- vim.pack plugin list + plugin setup
  lsp.lua                -- enabled servers, inlay hints
  rust.lua               -- rustaceanvim + codelldb, Rust keymaps, crates.nvim
  dap.lua                -- nvim-dap, debug panel, Go/Python adapters, debug keymaps
  treesitter.lua         -- parser list, highlighting, folding
  format.lua             -- conform.nvim formatters, format-on-save
  diagnostic.lua         -- diagnostic display and signs
  autocmds.lua           -- yank highlight, cursor restore, trim whitespace, etc.
  lint.lua               -- nvim-lint (eslint_d, golangci-lint) config
after/lsp/<server>.lua   -- per-server overrides on top of nvim-lspconfig
                            (rust-analyzer.lua is read by rustaceanvim: clippy on save)
.luarc.json              -- lua-language-server settings for editing this config in any editor
```

## Plugins

| Plugin | Purpose |
| --- | --- |
| [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig) | LSP server definitions |
| [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) | Parser installation |
| [telescope.nvim](https://github.com/nvim-telescope/telescope.nvim) + plenary | Fuzzy finder |
| [oil.nvim](https://github.com/stevearc/oil.nvim) | File explorer (edit the filesystem like a buffer) |
| [oil-git.nvim](https://github.com/malewicz1337/oil-git.nvim) | Git status colors and symbols in Oil (`+` added, `~` modified, `?` untracked, `!` conflict, `*` directory with changes) |
| [gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim) | Git signs in the gutter, statusline info, hunk staging / preview / diff |
| [diffview-plus.nvim](https://github.com/dlyongemallo/diffview-plus.nvim) | Repo-wide diffs, file history, 3-way merge-conflict tool (maintained fork of diffview.nvim) |
| [conform.nvim](https://github.com/stevearc/conform.nvim) | Formatting |
| [nvim-lint](https://github.com/mfussenegger/nvim-lint) | Linting (`eslint_d` for JS/TS/Vue/Astro on save and on leaving insert mode; `golangci-lint` for Go on save only, since it reads the file from disk) |
| [rustaceanvim](https://github.com/mrcjkb/rustaceanvim) | Rust: runs rust-analyzer (don't also `vim.lsp.enable` it), runnables, debuggables, macro expansion (pinned to `9.*`) |
| [crates.nvim](https://github.com/saecki/crates.nvim) | `Cargo.toml`: crate versions, completion, hover, upgrade actions (in-process LSP, `stable` branch) |
| [nvim-dap](https://github.com/mfussenegger/nvim-dap) | Debugger core |
| [nvim-dap-view](https://github.com/igorlfs/nvim-dap-view) | Debug panel (watches, scopes, breakpoints, threads, REPL); opens and closes with each session (pinned to `1.*`) |
| [nvim-dap-go](https://github.com/leoluz/nvim-dap-go) | Go debugging with delve |
| [nvim-dap-python](https://github.com/mfussenegger/nvim-dap-python) | Python debugging with debugpy |
| [blink.cmp](https://github.com/saghen/blink.cmp) | Completion menu, docs popup, signature help (pinned to `1.*` for the prebuilt fuzzy matcher) |
| [which-key.nvim](https://github.com/folke/which-key.nvim) | Popup of available keys after a prefix (`<leader>`, `g`, `z`, `<C-w>`, operators, marks, registers) |
| [mini.nvim](https://github.com/echasnovski/mini.nvim) | `mini.pairs`, `mini.surround` (without next / previous suffix keys) |
| [bufferline.nvim](https://github.com/akinsho/bufferline.nvim) | Buffer tabline (no close icons, no italics) |
| [nvim-web-devicons](https://github.com/nvim-tree/nvim-web-devicons) | File icons |
| [render-markdown.nvim](https://github.com/MeanderingProgrammer/render-markdown.nvim) | Rendered Markdown in the buffer |
| [catppuccin](https://github.com/catppuccin/nvim) | Colorscheme |

## Commands

| Command | Action |
| --- | --- |
| `:FormatDisable` | Turn off format-on-save for this buffer |
| `:FormatDisable!` | Turn off format-on-save everywhere |
| `:FormatEnable` | Turn format-on-save back on |

## Automatic behavior

- Format on save (conform, falls back to LSP formatting)
- Trailing whitespace removed on save
- Yanked text briefly highlighted
- Cursor returns to its last position when reopening a file
- `wrap` + `spell` on in `gitcommit` and `markdown` buffers
- `q` closes `help`, `man`, quickfix, and `checkhealth` windows
- Completion menu pops up automatically (blink.cmp) with docs and signature help; inlay hints on when supported
- Files changed by lazygit reload when it closes
- Tree-sitter folding (all folds open by default)
- Debug panel opens when a debug session starts and closes when it ends

---

# Keymap Cheatsheet

Leader is **`<Space>`**. Press a prefix and pause to see what follows (which-key); `:WhichKey` lists every normal-mode key.

## General

| Keys | Mode | Action |
| --- | --- | --- |
| `<Esc>` | n | Clear search highlight and multicursors |
| `<leader>w` | n | Save file |
| `<leader>q` | n | Quit window |
| `<leader>Q` | n | Quit all |
| `<leader>;` | n | Open command line |
| `<leader>e` | n | Open file explorer (Oil) |
| `ZR` | n | Restart Neovim (restores session) |
| `<leader>pu` | n | Update plugins (`vim.pack.update()`; review, then `:w` to apply) |

## Windows & splits

| Keys | Mode | Action |
| --- | --- | --- |
| `<C-h>` / `<C-j>` / `<C-k>` / `<C-l>` | n | Move to left / lower / upper / right window |
| `<leader>sv` | n | Vertical split |
| `<leader>sh` | n | Horizontal split |
| `<leader>sx` | n | Close split |
| `<leader>se` | n | Equalize split sizes |

## Buffers

| Keys | Mode | Action |
| --- | --- | --- |
| `]b` / `[b` | n | Next / previous buffer (Neovim default) |
| `<leader>bd` | n | Delete buffer |
| `<leader>ba` | n | Close all other buffers |

## Search & movement

| Keys | Mode | Action |
| --- | --- | --- |
| `n` / `N` | n | Next / previous match, centered |
| `<C-d>` / `<C-u>` | n | Half-page down / up, centered |
| `J` / `K` | v | Move selection down / up |

## Telescope

| Keys | Mode | Action |
| --- | --- | --- |
| `<leader>ff` | n | Find files |
| `<leader>fg` | n | Live grep in project |
| `<leader>fb` | n | Find open buffers |
| `<leader>fr` | n | Recent files |
| `<leader>fh` | n | Search help tags |
| `<leader>fw` | n, v | Search project for the word under the cursor (or the selection) |
| `<leader>f/` | n | Fuzzy search inside the current file |
| `<leader>fs` | n | LSP symbols in this file |
| `<leader>fS` | n | LSP symbols in the workspace |
| `<leader>fd` | n | Diagnostics in all open buffers |

## LSP

| Keys | Mode | Action |
| --- | --- | --- |
| `gd` | n | Go to definition |
| `gD` | n | Go to declaration |
| `grr` | n | List references (Neovim default) |
| `gri` | n | Go to implementation (Neovim default) |
| `grt` | n | Go to type definition (Neovim default) |
| `K` | n | Hover documentation |
| `<leader>ca` | n | Code action |
| `<leader>rn` | n | Rename symbol |
| `<leader>lf` | n | Format buffer |

## Rust (rustaceanvim, Rust buffers only)

| Keys | Mode | Action |
| --- | --- | --- |
| `K` | n | Hover with actions (replaces plain hover) |
| `<leader>cr` | n | Runnables (run a binary, example, …) |
| `<leader>cR` | n | Debuggables (start a debug session) |
| `<leader>cu` | n | Testables (run a test) |
| `<leader>ce` | n | Expand macro under cursor |
| `<leader>cx` | n | Explain error under cursor |
| `<leader>cg` | n | Open `Cargo.toml` |

These keys avoid `<leader>co` / `ct` / `cb` / `cv` / `cO` / `cT` / `cB` / `cA`, which diffview uses for merge conflicts, so conflict resolution works in `.rs` files too.

In `Cargo.toml`, crates.nvim shows the latest versions inline, completes crate names, versions and features, `K` shows crate info, and `<leader>ca` offers upgrade / feature actions.

## Debugging (nvim-dap)

Works for Rust (codelldb), Go (delve) and Python (debugpy). Set a breakpoint, then start with `<F5>` (pick a launch config), `<leader>DT` for the test under the cursor, or `<leader>cR` in Rust. The debug panel opens when a session starts and closes when it ends. If your terminal captures F-keys, use the `<leader>D` keys.

| Keys | Mode | Action |
| --- | --- | --- |
| `<F5>` / `<leader>Dc` | n | Continue / start |
| `<F10>` / `<leader>Dn` | n | Step over |
| `<F11>` / `<leader>Di` | n | Step into |
| `<S-F11>` / `<leader>Do` | n | Step out |
| `<leader>Db` | n | Toggle breakpoint |
| `<leader>DB` | n | Conditional breakpoint |
| `<leader>DC` | n | Run to cursor |
| `<leader>Dl` | n | Run last session again |
| `<leader>Dt` | n | Terminate |
| `<leader>DT` | n | Debug nearest test (Go, Python; Rust opens debuggables) |
| `<leader>Dv` | n | Toggle debug panel |
| `<leader>Dw` | n, v | Add watch expression (word under cursor in normal mode, the selection in visual mode) |
| `<leader>Dr` | n | Toggle REPL |
| `<leader>Dh` | n, v | Inspect value under cursor / selection |
| `<leader>Ds` | n | Scopes (variables) in a float |
| `<leader>Df` | n | Stack frames in a float |

## Diagnostics

| Keys | Mode | Action |
| --- | --- | --- |
| `<leader>dd` | n | Show diagnostics for current line |
| `<leader>dl` | n | Send diagnostics to location list |
| `]d` / `[d` | n | Next / previous diagnostic (Neovim default) |

## Git hunks (gitsigns)

From the [gitsigns README](https://github.com/lewis6991/gitsigns.nvim#-keymaps). Buffer-local: they exist only in git-tracked files. `<leader>h*` / `<leader>t*` avoid Rex's `alt+*` and `ctrl+g` bindings.

| Keys | Mode | Action |
| --- | --- | --- |
| `]c` / `[c` | n | Next / previous hunk (Neovim's own `]c` / `[c` inside a diff view) |
| `<leader>hl` / `<leader>hf` | n | Last / first hunk |
| `<leader>hs` | n, v | Stage / unstage hunk (selected lines in visual mode) |
| `<leader>hr` | n, v | Reset hunk (selected lines in visual mode) |
| `<leader>hS` / `<leader>hR` | n | Stage / reset the whole file |
| `<leader>hp` | n | Preview hunk in a popup |
| `<leader>hi` | n | Preview hunk inline |
| `<leader>hb` | n | Full blame for the current line |
| `<leader>hd` | n | Diff against the index (staged version) |
| `<leader>hD` | n | Diff against the last commit |
| `<leader>hq` / `<leader>hQ` | n | This file's / all repo hunks to quickfix |
| `<leader>tb` | n | Toggle inline blame |
| `<leader>tw` | n | Toggle word diff |
| `ih` | o, x | Hunk text object, e.g. `dih`, `yih`, `vih` |

## Git diffs, history, merge conflicts & lazygit

| Keys | Mode | Action |
| --- | --- | --- |
| `<leader>gd` | n | Toggle diff view of all changes (`:DiffviewToggle`; lists conflicted files during a merge) |
| `<leader>gh` | n | History of the current file |
| `<leader>gh` | v | History of the selected lines |
| `<leader>gH` | n | History of the whole repo |
| `<leader>gg` | n | Open lazygit in a floating window (`q` to close) |

Inside diffview (its own keys, active only in its tab):

| Keys | Action |
| --- | --- |
| `<Tab>` / `<S-Tab>` | Next / previous file |
| `<leader>e` / `<leader>b` | Focus / toggle the file panel |
| `-` or `s` (file panel) | Stage / unstage file |
| `]x` / `[x` | Next / previous conflict |
| `<leader>co` / `<leader>ct` / `<leader>cb` | Take ours / theirs / base for this conflict |
| `<leader>cv` | Take all versions (remapped from `<leader>ca` so code action keeps working) |
| `<leader>cO` / `<leader>cT` / `<leader>cB` / `<leader>cA` | Same, for every conflict in the file |
| `<leader>cso` / `<leader>cst` / `<leader>csb` | Replace the whole merged file with ours / theirs / base |
| `dx` | Delete the conflict region |
| `g?` | Show all diffview keys |

**Resolving a merge conflict:** `<leader>gd` → pick a conflicted file → `]x` to each conflict → `<leader>co` / `<leader>ct` / `<leader>cv` → `:w` → stage it with `-` in the file panel → `<leader>gd` to close.

## Multicursor (built into Neovim 0.13)

No plugin; see `:h multicursor`. Edits, motions, mappings and macros replay at every cursor, and `u` undoes them all at once.

| Keys | Mode | Action |
| --- | --- | --- |
| `Q` | n | Add / remove a cursor here |
| `<C-LeftMouse>` | n | Add / remove a cursor at the click |
| `zq*` | n | A cursor on every match of the word under the cursor (`zq*gvc` changes them all) |
| `zq{motion}` | n, v | A cursor at each `{motion}` target, e.g. `zqw` every word; limited to the selection in visual mode (`vipzqw`) |
| `Q` | v | A cursor on each selected line |
| `q=` | n | Toggle follow mode: motions like `w` / `fx` move every cursor |
| `g<C-a>` | n | Insert 1, 2, 3, … at the cursors |
| `]C` / `[C` | n | Jump to next / previous cursor |
| `<Esc>` | n | Clear cursors (Neovim's default `<C-l>` is used for window navigation here) |
| `gQ` | n | Restore the last cursors |

## Completion (blink.cmp)

| Keys | Mode | Action |
| --- | --- | --- |
| `<C-Space>` | i | Open menu / toggle docs |
| `<C-n>` / `<C-p>` | i | Next / previous item |
| `<C-y>` | i | Accept item |
| `<C-e>` | i | Close menu |
| `<C-b>` / `<C-f>` | i | Scroll docs up / down |
| `<C-k>` | i | Toggle signature help |
| `<Tab>` / `<S-Tab>` | i | Jump to next / previous snippet placeholder |

## Oil (inside the explorer)

| Keys | Action |
| --- | --- |
| `<CR>` | Open file / directory |
| `-` | Go to parent directory |
| `_` | Open current working directory |
| `<C-s>` | Open in vertical split |
| `<C-p>` | Preview file |
| `<C-c>` | Close Oil |
| `g.` | Toggle hidden files |
| `g?` | Show all Oil keymaps |
| `:w` | Apply file changes (rename, create, delete) |

`<C-h>` and `<C-l>` are disabled in Oil so window navigation keeps working.

## Surround (mini.surround)

| Keys | Mode | Action |
| --- | --- | --- |
| `sa{motion}{char}` | n, v | Add surrounding, e.g. `saiw"` |
| `sd{char}` | n | Delete surrounding, e.g. `sd"` |
| `sr{old}{new}` | n | Replace surrounding, e.g. `sr"'` |
| `sf` / `sF` | n | Find surrounding right / left |
| `sh` | n | Highlight surrounding |

The next / previous variants (`sdn`, `sdl`, `srn`, …) are disabled (`suffix_next` / `suffix_last` set to `""`), so these keys act immediately with no overlapping-keymap wait.

## Folds (Tree-sitter)

| Keys | Action |
| --- | --- |
| `za` | Toggle fold |
| `zc` / `zo` | Close / open fold |
| `zM` / `zR` | Close / open all folds |
