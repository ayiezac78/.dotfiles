-- Astro needs a TypeScript SDK path: prefer the workspace TS, fall back to global.
-- Everything else (cmd, filetypes, root_markers) comes from nvim-lspconfig.

---@type vim.lsp.Config
return {
	before_init = function(_, config)
		local tsdk = require("lspconfig.util").get_typescript_server_path(config.root_dir)
		if tsdk == "" then
			local npm_root = vim.fn.systemlist({ "npm", "root", "-g" })
			if vim.v.shell_error == 0 and npm_root[1] then
				tsdk = npm_root[1] .. "/typescript/lib"
			end
		end

		config.init_options = vim.tbl_deep_extend("force", config.init_options or {}, {
			typescript = { tsdk = tsdk },
		})
	end,
}
