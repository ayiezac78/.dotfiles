-- Built-in LSP client + nvim-lspconfig server definitions.
-- Per-server overrides live in after/lsp/<name>.lua (see nvim-lspconfig README).

-- Completion is handled by blink.cmp (see plugins.lua).
vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("UserLspAttach", { clear = true }),
	callback = function(event)
		local client = vim.lsp.get_client_by_id(event.data.client_id)
		if not client then
			return
		end

		if client:supports_method("textDocument/inlayHint") then
			vim.lsp.inlay_hint.enable(true, { bufnr = event.buf })
		end
	end,
})

vim.lsp.enable({
	"lua_ls",
	"pyrefly",
	"ruff",
	"vtsls",
	"vue_ls",
	"astro",
	"gopls",
	"taplo",
	"docker_language_server",
	"biome",
	"html",
	"cssls",
	"jsonls",
	"yamlls",
})
