vim.keymap.set("n", "ZR", "<Cmd>restart<CR>", { desc = "Restart Neovim" })

local map = vim.keymap.set
local opts = { noremap = true, silent = true }

-- General
-- <Esc> clears search highlight and built-in multicursors (:h multicursor).
-- Needed because <C-l>, the default "clear cursors" key, is used for window navigation.
local mc_ns = vim.api.nvim_create_namespace("nvim.multicursor")
map("n", "<Esc>", function()
	vim.cmd.nohlsearch()
	vim.api.nvim_buf_clear_namespace(0, mc_ns, 0, -1)
end, { desc = "Clear search highlight and multicursors" })
map("n", "<leader>w", "<cmd>write<CR>", { desc = "Save file" })
map("n", "<leader>q", "<cmd>quit<CR>", { desc = "Quit window" })
map("n", "<leader>Q", "<cmd>qa<CR>", { desc = "Quit all" })
map("n", "<leader>;", ":", { desc = "Command line" })
map("n", "<leader>e", "<cmd>Oil<CR>", { desc = "File explorer" })

-- Window navigation
map("n", "<C-h>", "<C-w>h", { desc = "Go to left window" })
map("n", "<C-j>", "<C-w>j", { desc = "Go to lower window" })
map("n", "<C-k>", "<C-w>k", { desc = "Go to upper window" })
map("n", "<C-l>", "<C-w>l", { desc = "Go to right window" })
map("n", "<leader>sv", "<cmd>vsplit<CR>", { desc = "Vertical split" })
map("n", "<leader>sh", "<cmd>split<CR>", { desc = "Horizontal split" })
map("n", "<leader>sx", "<cmd>close<CR>", { desc = "Close split" })
map("n", "<leader>se", "<C-w>=", { desc = "Equalize splits" })

-- Buffers
map("n", "<Tab>", "<cmd>bnext<CR>", { desc = "Next buffer" })
map("n", "<S-Tab>", "<cmd>bprevious<CR>", { desc = "Previous buffer" })
map("n", "<leader>bd", "<cmd>bdelete<CR>", { desc = "Delete buffer" })
-- Close all buffers except the current one
vim.keymap.set("n", "<leader>ba", function()
	local current = vim.api.nvim_get_current_buf()

	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		if buf ~= current and vim.api.nvim_buf_is_valid(buf) then
			vim.api.nvim_buf_delete(buf, { force = false })
		end
	end
end, {
	desc = "Close all other buffers",
})

-- Search / navigation
map("n", "n", "nzzzv", opts)
map("n", "N", "Nzzzv", opts)
map("n", "<C-d>", "<C-d>zz", opts)
map("n", "<C-u>", "<C-u>zz", opts)
map("v", "J", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })

-- Telescope
map("n", "<leader>ff", "<cmd>Telescope find_files<CR>", { desc = "Find files" })
map("n", "<leader>fg", "<cmd>Telescope live_grep<CR>", { desc = "Search project" })
map("n", "<leader>fb", "<cmd>Telescope buffers<CR>", { desc = "Find buffers" })
map("n", "<leader>fh", "<cmd>Telescope help_tags<CR>", { desc = "Help tags" })
map("n", "<leader>fr", "<cmd>Telescope oldfiles<CR>", { desc = "Recent files" })
map({ "n", "x" }, "<leader>fw", "<cmd>Telescope grep_string<CR>", { desc = "Search word under cursor / selection" })
map("n", "<leader>f/", "<cmd>Telescope current_buffer_fuzzy_find<CR>", { desc = "Search in current file" })
map("n", "<leader>fs", "<cmd>Telescope lsp_document_symbols<CR>", { desc = "Symbols (file)" })
map("n", "<leader>fS", "<cmd>Telescope lsp_dynamic_workspace_symbols<CR>", { desc = "Symbols (workspace)" })
map("n", "<leader>fd", "<cmd>Telescope diagnostics<CR>", { desc = "Diagnostics (all buffers)" })

-- Plugins (vim.pack)
map("n", "<leader>pu", function()
	vim.pack.update()
end, { desc = "Update plugins" })

-- LSP
map("n", "gd", vim.lsp.buf.definition, { desc = "Go to definition" })
map("n", "gD", vim.lsp.buf.declaration, { desc = "Go to declaration" })
map("n", "gi", vim.lsp.buf.implementation, { desc = "Implementation" })
map("n", "K", vim.lsp.buf.hover, { desc = "Hover documentation" })
map("n", "<leader>ca", vim.lsp.buf.code_action, { desc = "Code action" })
map("n", "<leader>rn", vim.lsp.buf.rename, { desc = "Rename symbol" })
map("n", "<leader>lf", function()
	require("conform").format({ async = true, lsp_format = "fallback" })
end, { desc = "Format buffer" })
map("n", "<leader>dd", vim.diagnostic.open_float, { desc = "Line diagnostics" })
map("n", "<leader>dl", vim.diagnostic.setloclist, { desc = "Diagnostics list" })

-- Git (gitsigns): buffer-local keys from the gitsigns README, applied by its
-- on_attach in plugins.lua, so they exist only in git-tracked buffers.
-- ]c/[c fall back to Neovim's own ]c/[c in diff windows; <leader>h* and
-- <leader>t* are unused elsewhere and avoid Rex's alt+* and ctrl+g keys.
local function gitsigns_on_attach(bufnr)
	local gitsigns = require("gitsigns")

	local function bmap(mode, lhs, rhs, desc)
		map(mode, lhs, rhs, { buffer = bufnr, desc = desc })
	end

	-- Navigation
	bmap("n", "]c", function()
		if vim.wo.diff then
			vim.cmd.normal({ "]c", bang = true })
		else
			gitsigns.nav_hunk("next")
		end
	end, "Next hunk")
	bmap("n", "[c", function()
		if vim.wo.diff then
			vim.cmd.normal({ "[c", bang = true })
		else
			gitsigns.nav_hunk("prev")
		end
	end, "Previous hunk")
	-- Not ]C/[C: those jump between multicursors in Neovim 0.13+.
	bmap("n", "<leader>hl", function()
		gitsigns.nav_hunk("last")
	end, "Last hunk")
	bmap("n", "<leader>hf", function()
		gitsigns.nav_hunk("first")
	end, "First hunk")

	-- Actions
	bmap("n", "<leader>hs", gitsigns.stage_hunk, "Stage/unstage hunk")
	bmap("n", "<leader>hr", gitsigns.reset_hunk, "Reset hunk")
	bmap("v", "<leader>hs", function()
		gitsigns.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
	end, "Stage/unstage selected lines")
	bmap("v", "<leader>hr", function()
		gitsigns.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
	end, "Reset selected lines")
	bmap("n", "<leader>hS", gitsigns.stage_buffer, "Stage buffer")
	bmap("n", "<leader>hR", gitsigns.reset_buffer, "Reset buffer")
	bmap("n", "<leader>hp", gitsigns.preview_hunk, "Preview hunk (popup)")
	bmap("n", "<leader>hi", gitsigns.preview_hunk_inline, "Preview hunk inline")
	bmap("n", "<leader>hb", function()
		gitsigns.blame_line({ full = true })
	end, "Blame line")
	bmap("n", "<leader>hd", gitsigns.diffthis, "Diff against index")
	bmap("n", "<leader>hD", function()
		gitsigns.diffthis("~")
	end, "Diff against last commit")
	bmap("n", "<leader>hq", gitsigns.setqflist, "Buffer hunks to quickfix")
	bmap("n", "<leader>hQ", function()
		gitsigns.setqflist("all")
	end, "All repo hunks to quickfix")

	-- Toggles
	bmap("n", "<leader>tb", gitsigns.toggle_current_line_blame, "Toggle inline blame")
	bmap("n", "<leader>tw", gitsigns.toggle_word_diff, "Toggle word diff")

	-- Text object: dih / yih / vih act on the hunk under the cursor.
	bmap({ "o", "x" }, "ih", gitsigns.select_hunk, "Inner hunk")
end

-- Git (diffview-plus): repo-wide diffs, file history, and the 3-way merge tool.
-- <leader>g* is unused elsewhere and avoids Rex's alt+* and ctrl+g keys.
map("n", "<leader>gd", "<cmd>DiffviewToggle<CR>", { desc = "Toggle diff view (changes / merge conflicts)" })
map("n", "<leader>gh", "<cmd>DiffviewFileHistory %<CR>", { desc = "File history (current file)" })
map("x", "<leader>gh", ":DiffviewFileHistory<CR>", { desc = "History of selected lines" })
map("n", "<leader>gH", "<cmd>DiffviewFileHistory<CR>", { desc = "Repo history" })

-- Lazygit in a floating terminal; closes on exit and reloads files it changed.
map("n", "<leader>gg", function()
	if vim.fn.executable("lazygit") == 0 then
		return vim.notify("lazygit not found in PATH", vim.log.levels.ERROR)
	end
	local width = math.floor(vim.o.columns * 0.9)
	local height = math.floor(vim.o.lines * 0.9)
	local buf = vim.api.nvim_create_buf(false, true)
	local win = vim.api.nvim_open_win(buf, true, {
		relative = "editor",
		width = width,
		height = height,
		col = math.floor((vim.o.columns - width) / 2),
		row = math.floor((vim.o.lines - height) / 2),
		border = "rounded",
	})
	vim.fn.jobstart({ "lazygit" }, {
		term = true,
		on_exit = function()
			if vim.api.nvim_win_is_valid(win) then
				vim.api.nvim_win_close(win, true)
			end
			if vim.api.nvim_buf_is_valid(buf) then
				vim.api.nvim_buf_delete(buf, { force = true })
			end
			vim.cmd("checktime")
		end,
	})
	vim.cmd.startinsert()
end, { desc = "Lazygit" })

-- Overrides for diffview's own buffer-local keys (passed to its setup in plugins.lua).
-- Its merge layouts (diff1/diff3/diff4) map <leader>ca ("choose all versions"),
-- which would shadow LSP code action; move that to <leader>cv. All other
-- defaults stay (]x/[x, <leader>co/ct/cb, <leader>cso/cst/csb, dx, g?).
local choose_all = {
	{ "n", "<leader>ca", false },
	{
		"n",
		"<leader>cv",
		function()
			require("diffview.actions").conflict_choose("all")()
		end,
		{ desc = "Choose all versions of a conflict" },
	},
}
local diffview_keymaps = { diff1 = choose_all, diff3 = choose_all, diff4 = choose_all }

return { gitsigns_on_attach = gitsigns_on_attach, diffview_keymaps = diffview_keymaps }
