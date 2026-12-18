require("lint").linters_by_ft = {
	-- Biome diagnostics are provided by the Biome language server when a
	-- biome.json/biome.jsonc exists. ESLint is used for projects configured for it.
	javascript = { "eslint_d" },
	javascriptreact = { "eslint_d" },
	typescript = { "eslint_d" },
	typescriptreact = { "eslint_d" },
	vue = { "eslint_d" },
	astro = { "eslint_d" },
	go = { "golangcilint" },
}

local group = vim.api.nvim_create_augroup("UserLint", { clear = true })
vim.api.nvim_create_autocmd({ "BufWritePost", "InsertLeave" }, {
	group = group,
	callback = function(event)
		local ft = vim.bo.filetype
		local linters = require("lint").linters_by_ft[ft]
		if not linters or #linters == 0 then
			return
		end
		-- golangci-lint reads the package from disk and is slow: only run it after a save.
		if event.event == "InsertLeave" then
			linters = vim.tbl_filter(function(name)
				return name ~= "golangcilint"
			end, linters)
			if #linters == 0 then
				return
			end
		end
		-- Stay quiet when eslint_d is missing or the project has no ESLint config.
		require("lint").try_lint(linters, { ignore_errors = true })
	end,
})
