-- Astro needs a TypeScript SDK path: prefer the workspace TS, fall back to global.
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
		config.init_options = config.init_options or {}
		config.init_options.typescript = config.init_options.typescript or {}
		config.init_options.typescript.tsdk = tsdk
	end,
}
