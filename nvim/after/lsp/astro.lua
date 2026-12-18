-- Astro needs a TypeScript SDK path: prefer the workspace TS, fall back to global.
-- TS 7 (native/Go) ships no typescript.js/tsserverlibrary.js, so only accept a lib
-- dir that actually contains the JS API astro-ls loads.
-- Everything else (cmd, filetypes, root_markers) comes from nvim-lspconfig.

local function has_ts_api(lib)
	return lib ~= ""
		and (vim.uv.fs_stat(lib .. "/typescript.js") or vim.uv.fs_stat(lib .. "/tsserverlibrary.js")) ~= nil
end

---@type vim.lsp.Config
return {
	before_init = function(params, config)
		local candidates = { require("lspconfig.util").get_typescript_server_path(config.root_dir) }

		local npm_root = vim.fn.systemlist({ "npm", "root", "-g" })
		if vim.v.shell_error == 0 and npm_root[1] then
			table.insert(candidates, npm_root[1] .. "/typescript/lib")
			-- TS 6 bundled with the global astro-ls; needed while the others are on TS 7.
			table.insert(candidates, npm_root[1] .. "/@astrojs/language-server/node_modules/typescript/lib")
		end
		table.insert(candidates, vim.fs.normalize("~/.bun/install/global/node_modules/typescript/lib"))

		local tsdk = ""
		for _, lib in ipairs(candidates) do
			if has_ts_api(lib) then
				tsdk = lib
				break
			end
		end

		-- initialize params are built from init_options before before_init runs,
		-- so mutate the table they reference instead of replacing it.
		local opts = (params.initializationOptions or {}) --[[@as table<string, any>]]
		opts.typescript = opts.typescript or {}
		opts.typescript.tsdk = tsdk
		params.initializationOptions = opts
		config.init_options = opts
	end,
}
