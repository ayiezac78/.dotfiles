-- g config
local g = vim.g
local o = vim.o
local opt = vim.opt

-- Leader keys
g.mapleader = " "
g.maplocalleader = " "

-- Disable unused remote-plugin providers (all plugins here are Lua)
g.loaded_python3_provider = 0
g.loaded_node_provider = 0
g.loaded_perl_provider = 0
g.loaded_ruby_provider = 0

-- UI
o.number = true
o.termguicolors = true
o.relativenumber = true
o.cursorline = true
o.signcolumn = "yes"
o.guicursor = "n-v:block,i-c-ci-ve:ver25"
o.laststatus = 3
o.showmode = false
o.cmdheight = 1
o.pumheight = 10
o.wrap = true
o.scrolloff = 8
o.sidescrolloff = 8
o.fillchars = "eob: "

-- Editing
o.expandtab = true
o.shiftwidth = 2
o.tabstop = 2
o.softtabstop = 2
o.smartindent = true
o.breakindent = true
o.formatoptions = "jcroqlnt"
o.virtualedit = "block"

-- Search
o.ignorecase = true
o.smartcase = true
o.incsearch = true
o.hlsearch = true

-- Files / persistence
o.undofile = true
o.swapfile = false
o.backup = false
o.writebackup = false
o.updatetime = 250
o.timeoutlen = 400
o.autoread = true
o.confirm = true
o.hidden = true

-- Splits / completion
o.splitbelow = true
o.splitright = true
o.equalalways = true
o.completeopt = "menuone,noselect,popup"
opt.shortmess:append("c")

-- statusline

local modes = {
	n = "NORMAL",
	i = "INSERT",
	v = "VISUAL",
	V = "V-LINE",
	[""] = "V-BLOCK",
	c = "COMMAND",
	R = "REPLACE",
	t = "TERMINAL",
}

local function statusline()
	local mode = modes[vim.fn.mode()] or vim.fn.mode():upper()
	local file = vim.fn.expand("%:t")
	if file == "" then
		file = "[No Name]"
	end

	local modified = vim.bo.modified and " +" or ""
	local ft = vim.bo.filetype ~= "" and vim.bo.filetype or "text"

	-- Git information from gitsigns.nvim
	local branch = vim.b.gitsigns_head
	local git_status = vim.b.gitsigns_status_dict or {}

	local git = ""

	if branch and branch ~= "" then
		git = table.concat({
			"%#Title#  ",
			" " .. branch .. " ",
			"%#DiffAdd# ",
			git_status.added and ("+" .. git_status.added .. " ") or "",
			"%#DiffChange# ",
			git_status.changed and ("~" .. git_status.changed .. " ") or "",
			"%#DiffDelete#",
			git_status.removed and ("-" .. git_status.removed .. " ") or "",
			"%#StatusLine#",
		})
	end

	-- Diagnostics
	local diag = vim.diagnostic.count(0)
	local errors = diag[vim.diagnostic.severity.ERROR] or 0
	local warnings = diag[vim.diagnostic.severity.WARN] or 0

	return table.concat({
		"%#StatusLine# ",
		"%#Title#",
		mode,
		"%#StatusLine#  ",
		"%f",
		"%#WarningMsg#",
		modified,
		"%=",
		git,
		errors > 0 and ("%#DiagnosticError# E:" .. errors .. " ") or "",
		warnings > 0 and ("%#DiagnosticWarn# W:" .. warnings .. " ") or "",
		"%#StatusLine#",
		ft,
		"  %l:%c  %p%% ",
	})
end

_G.UserStatusline = statusline
vim.o.statusline = "%!v:lua.UserStatusline()"

o.winborder = "rounded"
o.pumblend = 0
o.winblend = 0

-- Clipboard
o.clipboard = "unnamedplus"
o.mouse = ""
opt.shortmess:append("I")

-- Folding: Tree-sitter folds are enabled per buffer when available.
o.foldlevel = 99
o.foldlevelstart = 99
o.foldenable = true

vim.o.background = "dark"
