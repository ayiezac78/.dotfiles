-- g config
local g = vim.g
local opt = vim.opt

-- Leader keys
g.mapleader = " "
g.maplocalleader = " "

-- UI
opt.number = true
opt.termguicolors = true
opt.relativenumber = true
opt.cursorline = true
opt.signcolumn = "yes"
opt.guicursor = "n-v:block,i-c-ci-ve:ver25"
opt.laststatus = 3
opt.showmode = false
opt.cmdheight = 1
opt.pumheight = 10
opt.wrap = true
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.fillchars = { eob = " " }

-- Editing
opt.expandtab = true
opt.shiftwidth = 2
opt.tabstop = 2
opt.softtabstop = 2
opt.smartindent = true
opt.breakindent = true
opt.formatoptions = "jcroqlnt"
opt.virtualedit = "block"

-- Search
opt.ignorecase = true
opt.smartcase = true
opt.incsearch = true
opt.hlsearch = true

-- Files / persistence
opt.undofile = true
opt.swapfile = false
opt.backup = false
opt.writebackup = false
opt.updatetime = 250
opt.timeoutlen = 400
opt.autoread = true
opt.confirm = true
opt.hidden = true

-- Splits / completion
opt.splitbelow = true
opt.splitright = true
opt.equalalways = true
opt.completeopt = { "menuone", "noselect", "popup" }
opt.autocomplete = true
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

opt.winborder = "rounded"
opt.pumblend = 0
opt.winblend = 0

-- Clipboard
opt.clipboard = "unnamedplus"
opt.mouse = ""
opt.shortmess:append("I")

-- Folding: Tree-sitter folds are enabled per buffer when available.
opt.foldlevel = 99
opt.foldlevelstart = 99
opt.foldenable = true

vim.o.background = "dark"
