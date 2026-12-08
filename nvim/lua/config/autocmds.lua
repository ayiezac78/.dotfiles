local group = vim.api.nvim_create_augroup("UserAutocmds", { clear = true })

vim.api.nvim_create_autocmd("TextYankPost", {
	group = group,
	callback = function()
		vim.highlight.on_yank({ timeout = 140 })
	end,
	desc = "Briefly highlight yanked text",
})

vim.api.nvim_create_autocmd("BufReadPost", {
	group = group,
	callback = function()
		local mark = vim.api.nvim_buf_get_mark(0, '"')
		local line_count = vim.api.nvim_buf_line_count(0)
		if mark[1] > 0 and mark[1] <= line_count then
			pcall(vim.api.nvim_win_set_cursor, 0, mark)
		end
	end,
	desc = "Restore last cursor position",
})

vim.api.nvim_create_autocmd("FileType", {
	group = group,
	pattern = { "help", "man", "qf", "checkhealth" },
	callback = function()
		vim.keymap.set("n", "q", "<cmd>close<CR>", { buffer = true, silent = true })
	end,
})

vim.api.nvim_create_autocmd("FileType", {
	group = group,
	pattern = { "gitcommit", "markdown" },
	callback = function()
		vim.opt_local.wrap = true
		vim.opt_local.spell = true
	end,
})

-- GitHub-style heading slug: lowercase, drop punctuation, spaces -> hyphens.
local function heading_slug(text)
	return (text:lower():gsub("[^%w%s_-]", ""):gsub("%s", "-"))
end

-- Line number of the heading whose slug matches `anchor` (duplicates get -1, -2, ...).
local function find_heading(anchor)
	local seen, in_fence = {}, false
	for lnum, line in ipairs(vim.api.nvim_buf_get_lines(0, 0, -1, false)) do
		if line:match("^%s*```") or line:match("^%s*~~~") then
			in_fence = not in_fence
		elseif not in_fence then
			local text = line:match("^#+%s+(.-)%s*#*%s*$")
			if text then
				local slug = heading_slug(text)
				local n = seen[slug]
				seen[slug] = (n or -1) + 1
				if (n and slug .. "-" .. (n + 1) or slug) == anchor then
					return lnum
				end
			end
		end
	end
end

-- Built-in gx hands in-document links like `(#section)` to the OS opener, which fails.
-- In markdown, jump to the target heading instead; otherwise defer to the default gx.
vim.api.nvim_create_autocmd("FileType", {
	group = group,
	pattern = "markdown",
	callback = function(args)
		local default_gx = vim.fn.maparg("gx", "n", false, true).callback
		vim.keymap.set("n", "gx", function()
			local line, col = vim.api.nvim_get_current_line(), vim.api.nvim_win_get_cursor(0)[2] + 1
			for s, anchor, e in line:gmatch("()%[[^%]]*%]%(#([^)%s]+)%)()") do
				if col >= s and col < e then
					local lnum = find_heading(anchor:lower())
					if not lnum then
						return vim.notify("Heading not found: #" .. anchor, vim.log.levels.WARN)
					end
					vim.cmd("normal! m'")
					return vim.api.nvim_win_set_cursor(0, { lnum, 0 })
				end
			end
			if default_gx then
				default_gx()
			end
		end, { buffer = args.buf, desc = "Open link or jump to #heading" })
	end,
})

vim.api.nvim_create_autocmd("BufWritePre", {
	group = group,
	pattern = "*",
	callback = function()
		if vim.bo.modifiable and not vim.bo.readonly then
			local view = vim.fn.winsaveview()
			vim.cmd([[silent! keeppatterns %s/\s\+$//e]])
			vim.fn.winrestview(view)
		end
	end,
	desc = "Remove trailing whitespace on save",
})
