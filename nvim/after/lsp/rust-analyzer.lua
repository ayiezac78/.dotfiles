---@type vim.lsp.Config
-- Read by rustaceanvim (it merges vim.lsp.config["rust-analyzer"] into its server config).
return {
	settings = {
		["rust-analyzer"] = {
			-- Run clippy instead of plain `cargo check` for diagnostics on save.
			check = { command = "clippy" },
			cargo = { allFeatures = true },
			procMacro = { enable = true },
		},
	},
}
