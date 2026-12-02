-- TypeScript + Vue hybrid mode: vtsls handles TS intelligence in .vue files,
-- while vue_ls handles Vue template/CSS/HTML features.
if vim.fn.exepath("vue-language-server") == "" then
	return {}
end

local npm_root = vim.fn.systemlist({ "npm", "root", "-g" })[1]
if vim.v.shell_error ~= 0 or not npm_root or npm_root == "" then
	return {}
end

---@type vim.lsp.Config
return {
	filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact", "vue" },
	settings = {
		vtsls = {
			tsserver = {
				globalPlugins = {
					{
						name = "@vue/typescript-plugin",
						location = npm_root .. "/@vue/language-server",
						languages = { "vue" },
						configNamespace = "typescript",
					},
				},
			},
		},
	},
}
