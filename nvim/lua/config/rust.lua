-- Rust: rustaceanvim (rust-analyzer + extras), crates.nvim, codelldb debugging.
-- rust-analyzer settings live in after/lsp/rust-analyzer.lua; rustfmt runs via conform.

-- codelldb unpacked from the VS Code extension (github.com/vadimcn/codelldb releases).
local codelldb_root = vim.fn.expand("~/.local/share/codelldb/extension/")
local codelldb_path = codelldb_root .. "adapter/codelldb"
local liblldb_path = codelldb_root .. "lldb/lib/liblldb.dylib"

vim.g.rustaceanvim = function()
	local dap = {}
	if vim.fn.executable(codelldb_path) == 1 then
		dap.adapter = require("rustaceanvim.config").get_codelldb_adapter(codelldb_path, liblldb_path)
	end
	return { dap = dap }
end

-- Rust-only keys under <leader>c (Code). Avoid co/ct/cb/cv/cO/cT/cB/cA: diffview
-- maps those buffer-locally for merge-conflict resolution.
vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("UserRust", { clear = true }),
	pattern = "rust",
	callback = function(event)
		local function bmap(lhs, cmd, desc)
			vim.keymap.set("n", lhs, "<cmd>RustLsp " .. cmd .. "<CR>", { buffer = event.buf, desc = desc })
		end
		bmap("K", "hover actions", "Hover (with actions)")
		bmap("<leader>cr", "runnables", "Rust runnables")
		bmap("<leader>cR", "debuggables", "Rust debuggables")
		bmap("<leader>cu", "testables", "Rust testables")
		bmap("<leader>ce", "expandMacro", "Expand macro")
		bmap("<leader>cx", "explainError current", "Explain error under cursor")
		bmap("<leader>cg", "openCargo", "Open Cargo.toml")
	end,
})

-- crates.nvim as an in-process LSP: completion (via blink's LSP source),
-- hover with K, and upgrade/feature actions with <leader>ca in Cargo.toml.
require("crates").setup({
	lsp = {
		enabled = true,
		actions = true,
		completion = true,
		hover = true,
	},
})
