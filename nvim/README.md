# Neovim Config

A small Neovim setup built on native features: the built-in package manager (`vim.pack`), the built-in LSP client with native completion, and Tree-sitter. No plugin manager or completion plugin needed.

## Requirements

- **Neovim 0.12+** (uses `vim.pack`, `:restart`, `vim.v.startreason`, and `opt.autocomplete`)
- `git` (for installing plugins)
- A [Nerd Font](https://www.nerdfonts.com/) (for icons)
- `ripgrep` (for Telescope live grep)
- A C compiler and `tree-sitter` CLI (for building parsers)
- `npm` (some LSP configs look up global packages)

Language servers and formatters are **not** installed automatically. Install the ones you need and make sure they're on your `$PATH`:

| Language | LSP | Formatter |
| --- | --- | --- |
| Lua | `lua-language-server` | `stylua` |
| Python | `pyrefly`, `ruff` | `ruff` |
| Go | `gopls` | `goimports`, `gofmt` |
| JS / TS | `vtsls`, `biome` | `biome` → `prettier` fallback |
| Vue | `vue-language-server` (+ `vtsls`) | `prettier` |
| Astro | `astro-ls` (needs `typescript`) | `prettier` |
| HTML / CSS / JSON | `vscode-langservers-extracted` | `biome` → `prettier` fallback |
| YAML | `yaml-language-server` | `prettier` |
| Markdown | — | `prettier` |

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
  lsp.lua                -- enabled servers, native completion, inlay hints
  treesitter.lua         -- parser list, highlighting, folding
  format.lua             -- conform.nvim formatters, format-on-save
  diagnostic.lua         -- diagnostic display and signs
  autocmds.lua           -- yank highlight, cursor restore, trim whitespace, etc.
  lint.lua               -- nvim-lint (eslint_d) config
after/lsp/<server>.lua   -- per-server overrides on top of nvim-lspconfig
```

## Plugins

| Plugin | Purpose |
| --- | --- |
| [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig) | LSP server definitions |
| [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) | Parser installation |
| [telescope.nvim](https://github.com/nvim-telescope/telescope.nvim) + plenary | Fuzzy finder |
| [oil.nvim](https://github.com/stevearc/oil.nvim) | File explorer (edit the filesystem like a buffer) |
| [gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim) | Git signs in the gutter + statusline info |
| [conform.nvim](https://github.com/stevearc/conform.nvim) | Formatting |
| [nvim-lint](https://github.com/mfussenegger/nvim-lint) | Linting (`eslint_d` on save / leaving insert mode) |
| [mini.nvim](https://github.com/echasnovski/mini.nvim) | `mini.pairs`, `mini.surround` |
| [mini.tabline](https://github.com/nvim-mini/mini.tabline) | Buffer tabline with icons |
| [nvim-web-devicons](https://github.com/nvim-tree/nvim-web-devicons) | File icons |
| [render-markdown.nvim](https://github.com/MeanderingProgrammer/render-markdown.nvim) | Rendered Markdown in the buffer |
| [smear-cursor.nvim](https://github.com/sphamba/smear-cursor.nvim) | Cursor animation |
| [rose-pine](https://github.com/rose-pine/neovim) | Colorscheme |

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
- LSP completion pops up automatically; inlay hints on when supported
- Tree-sitter folding (all folds open by default)

---

# Keymap Cheatsheet

Leader is **`<Space>`**.

## General

| Keys | Mode | Action |
| --- | --- | --- |
| `<Esc>` | n | Clear search highlight |
| `<leader>w` | n | Save file |
| `<leader>q` | n | Quit window |
| `<leader>Q` | n | Quit all |
| `<leader>;` | n | Open command line |
| `<leader>e` | n | Open file explorer (Oil) |
| `ZR` | n | Restart Neovim (restores session) |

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
| `<Tab>` | n | Next buffer |
| `<S-Tab>` | n | Previous buffer |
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

## LSP

| Keys | Mode | Action |
| --- | --- | --- |
| `gd` | n | Go to definition |
| `gD` | n | Go to declaration |
| `grr` | n | List references (Neovim default) |
| `gi` | n | Go to implementation |
| `K` | n | Hover documentation |
| `<leader>ca` | n | Code action |
| `<leader>rn` | n | Rename symbol |
| `<leader>lf` | n | Format buffer |

## Diagnostics

| Keys | Mode | Action |
| --- | --- | --- |
| `<leader>dd` | n | Show diagnostics for current line |
| `<leader>dl` | n | Send diagnostics to location list |
| `]d` / `[d` | n | Next / previous diagnostic (Neovim default) |

## Completion (native)

| Keys | Mode | Action |
| --- | --- | --- |
| `<C-Space>` | i | Trigger LSP completion |
| `<C-n>` / `<C-p>` | i | Next / previous item |
| `<C-y>` | i | Accept item |
| `<C-e>` | i | Close menu |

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

## Folds (Tree-sitter)

| Keys | Action |
| --- | --- |
| `za` | Toggle fold |
| `zc` / `zo` | Close / open fold |
| `zM` / `zR` | Close / open all folds |
