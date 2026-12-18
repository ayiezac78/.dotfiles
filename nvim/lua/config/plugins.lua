vim.env.GIT_OPTIONAL_LOCKS = "0"

-- Neovim 0.12+ built-in package manager.
-- vim.pack.add() installs plugins on first launch and makes them available.
vim.pack.add({
	"https://github.com/neovim/nvim-lspconfig",
	"https://github.com/nvim-treesitter/nvim-treesitter",
	"https://github.com/neovim-treesitter/treesitter-parser-registry",
	"https://github.com/nvim-lua/plenary.nvim",
	"https://github.com/nvim-telescope/telescope.nvim",
	"https://github.com/stevearc/oil.nvim",
	"https://github.com/malewicz1337/oil-git.nvim",
	"https://github.com/lewis6991/gitsigns.nvim",
	"https://github.com/dlyongemallo/diffview-plus.nvim",
	"https://github.com/stevearc/conform.nvim",
	"https://github.com/mfussenegger/nvim-lint",
	"https://github.com/echasnovski/mini.nvim",
	"https://github.com/MeanderingProgrammer/render-markdown.nvim",
	-- { src = "https://github.com/nvim-mini/mini.tabline", version = "stable" },
	"https://github.com/nvim-tree/nvim-web-devicons",
	"https://github.com/akinsho/bufferline.nvim",
	"https://github.com/folke/which-key.nvim",
	-- Rust: rustaceanvim owns rust-analyzer (don't also vim.lsp.enable it).
	{ src = "https://github.com/mrcjkb/rustaceanvim", version = vim.version.range("9.*") },
	{ src = "https://github.com/saecki/crates.nvim", version = "stable" },
	"https://github.com/mfussenegger/nvim-dap",
	{ src = "https://github.com/igorlfs/nvim-dap-view", version = vim.version.range("1.*") },
	"https://github.com/leoluz/nvim-dap-go",
	"https://github.com/mfussenegger/nvim-dap-python",
	-- Tagged release so blink downloads its prebuilt Rust fuzzy matcher.
	{ src = "https://github.com/saghen/blink.cmp", version = vim.version.range("1.*") },
	-- { src = "https://github.com/rose-pine/neovim", name = "rose-pine" },
	{ src = "https://github.com/catppuccin/nvim", name = "catppuccin" },
}, { load = true, confirm = false })

-- require("rose-pine").setup()
-- vim.cmd.colorscheme("rose-pine")

-- require("catppuccin").setup({})
vim.cmd.colorscheme("catppuccin-nvim")

require("render-markdown").setup({
	html = {
		comment = {
			conceal = false,
		},
	},
})

local bufferline = require("bufferline")
bufferline.setup({
	options = {
		style_preset = bufferline.style_preset.no_italic,
		show_buffer_close_icons = false,
		show_close_icon = false,
	},
})

-- require("mini.tabline").setup({
-- 	show_icons = true,
-- 	tabpage_section = "left",
-- 	format = nil,
-- })

require("nvim-web-devicons").setup({
	default = true,
})

require("oil").setup({
	default_file_explorer = true,
	columns = { "icon" },
	view_options = { show_hidden = true },
	float = { padding = 2, max_width = 100, max_height = 30 },
	keymaps = {
		["<C-h>"] = false,
		["<C-l>"] = false,
	},
})

require("oil-git").setup()

require("gitsigns").setup({
	signs = {
		add = { text = "▎" },
		change = { text = "▎" },
		delete = { text = "▁" },
		topdelete = { text = "▔" },
		changedelete = { text = "▎" },
		untracked = { text = "┆" },
	},
	current_line_blame = true,
	on_attach = require("config.keymaps").gitsigns_on_attach,
})

require("diffview").setup({
	keymaps = require("config.keymaps").diffview_keymaps,
})

require("telescope").setup({
	defaults = {
		prompt_prefix = "  ",
		selection_caret = "  ",
		path_display = { "smart" },
		sorting_strategy = "ascending",
		layout_config = {
			horizontal = { prompt_position = "top", preview_width = 0.55 },
			width = 0.88,
			height = 0.82,
		},
		border = true,
		preview = { treesitter = true },
	},
})

local wk = require("which-key")
wk.setup({ preset = "helix" })
wk.add({
	{ "<leader>b", group = "Buffer" },
	{ "<leader>c", group = "Code" },
	{ "<leader>D", group = "Debug" },
	{ "<leader>d", group = "Diagnostics" },
	{ "<leader>f", group = "Find" },
	{ "<leader>g", group = "Git", mode = { "n", "x" } },
	{ "<leader>h", group = "Git hunks", mode = { "n", "v" } },
	{ "<leader>p", group = "Plugins" },
	{ "<leader>s", group = "Splits" },
	{ "<leader>t", group = "Toggle" },
})

-- Completion (replaces native vim.lsp.completion); also registers LSP capabilities.
require("blink.cmp").setup({
	keymap = {
		preset = "default", -- <C-y> accept, <C-n>/<C-p> select, <C-Space> open
		-- Accept with Enter too; falls back to a normal newline (and mini.pairs) when the menu is closed.
		["<CR>"] = { "accept", "fallback" },
	},
	completion = { documentation = { auto_show = true } },
	signature = { enabled = true },
})

-- Small editing helpers.
require("mini.pairs").setup()
require("mini.surround").setup({
	mappings = {
		-- Drop the `n`/`l` (next/previous) variants like `sdn`/`sdl`, so `sd`, `sr`,
		-- `sf`, `sF`, `sh` fire immediately without overlapping keymaps.
		suffix_last = "",
		suffix_next = "",
	},
})
