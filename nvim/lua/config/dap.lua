-- nvim-dap: debugger core, nvim-dap-view panel, and per-language adapters.
-- Rust/codelldb is set up by rustaceanvim in config/rust.lua.
local dap = require("dap")
local widgets = require("dap.ui.widgets")

-- Panel (watches, scopes, breakpoints, threads, REPL); opens/closes with each session.
require("dap-view").setup({ auto_toggle = true })

-- Go: delve (`dlv` on PATH).
require("dap-go").setup()

-- Python: debugpy runs from its own venv; the program being debugged uses
-- $VIRTUAL_ENV or the project's .venv when present.
local debugpy_python = vim.fn.expand("~/.local/share/debugpy/venv/bin/python")
if vim.fn.executable(debugpy_python) == 1 then
	require("dap-python").setup(debugpy_python)
end

vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DiagnosticError" })
vim.fn.sign_define("DapBreakpointCondition", { text = "◆", texthl = "DiagnosticWarn" })
vim.fn.sign_define("DapLogPoint", { text = "◆", texthl = "DiagnosticInfo" })
vim.fn.sign_define("DapStopped", { text = "▶", texthl = "DiagnosticOk", linehl = "Visual" })

local map = vim.keymap.set
map("n", "<F5>", dap.continue, { desc = "Debug: continue / start" })
map("n", "<F10>", dap.step_over, { desc = "Debug: step over" })
map("n", "<F11>", dap.step_into, { desc = "Debug: step into" })
map("n", "<S-F11>", dap.step_out, { desc = "Debug: step out" })

map("n", "<leader>Db", dap.toggle_breakpoint, { desc = "Toggle breakpoint" })
map("n", "<leader>DB", function()
	dap.set_breakpoint(vim.fn.input("Condition: "))
end, { desc = "Conditional breakpoint" })
map("n", "<leader>Dc", dap.continue, { desc = "Continue / start" })
map("n", "<leader>Dn", dap.step_over, { desc = "Step over" })
map("n", "<leader>Di", dap.step_into, { desc = "Step into" })
map("n", "<leader>Do", dap.step_out, { desc = "Step out" })
map("n", "<leader>DC", dap.run_to_cursor, { desc = "Run to cursor" })
map("n", "<leader>Dl", dap.run_last, { desc = "Run last" })
map("n", "<leader>Dr", dap.repl.toggle, { desc = "Toggle REPL" })
map("n", "<leader>Dt", dap.terminate, { desc = "Terminate" })
map("n", "<leader>Dv", "<cmd>DapViewToggle<CR>", { desc = "Toggle debug panel" })
map("n", "<leader>Dw", "<cmd>DapViewWatch<CR>", { desc = "Watch expression" })
-- `:` (not <cmd>) so the visual range reaches the command and the selection is watched.
map("v", "<leader>Dw", ":DapViewWatch<CR>", { desc = "Watch selection" })
map("n", "<leader>DT", function()
	local ft = vim.bo.filetype
	if ft == "go" then
		require("dap-go").debug_test()
	elseif ft == "python" then
		if not dap.adapters.python then
			vim.notify("debugpy not installed (" .. debugpy_python .. ")", vim.log.levels.WARN)
			return
		end
		require("dap-python").test_method()
	elseif ft == "rust" then
		vim.cmd.RustLsp("debuggables")
	else
		vim.notify("No test debugger for " .. ft, vim.log.levels.WARN)
	end
end, { desc = "Debug nearest test" })
map({ "n", "v" }, "<leader>Dh", widgets.hover, { desc = "Inspect value" })
map("n", "<leader>Ds", function()
	widgets.centered_float(widgets.scopes)
end, { desc = "Scopes (variables)" })
map("n", "<leader>Df", function()
	widgets.centered_float(widgets.frames)
end, { desc = "Stack frames" })
