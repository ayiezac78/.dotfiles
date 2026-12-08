-- :restart relaunches with the original argv (e.g. `nvim .`) and then restores
-- the session. Drop the argv file/dir so it doesn't race the session restore
-- (oil hijacking the directory buffer would mark the restored file as ft=oil).
if vim.v.startreason == "restart" then
	vim.cmd("silent! %argdelete | silent! 0file")
end

require("config.options")
require("config.keymaps")
require("config.treesitter")
require("config.plugins")
require("config.lsp")
require("config.autocmds")
require("config.format")
require("config.lint")
require("config.diagnostic")
require("config.lint")
