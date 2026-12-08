local parsers = {
	"bash",
	"c",
	"css",
	"diff",
	"dockerfile",
	"go",
	"gomod",
	"gosum",
	"html",
	"javascript",
	"jsdoc",
	"json",
	"latex",
	"lua",
	"luadoc",
	"markdown",
	"markdown_inline",
	"python",
	"query",
	"regex",
	"tsx",
	"typescript",
	"vim",
	"vimdoc",
	"vue",
	"yaml",
}

local ok, treesitter = pcall(require, "nvim-treesitter")
if ok then
	treesitter.install(parsers)
end

local group = vim.api.nvim_create_augroup("UserTreesitter", { clear = true })
vim.api.nvim_create_autocmd("FileType", {
	group = group,
	callback = function(args)
		local buf = args.buf
		local lang = vim.treesitter.language.get_lang(vim.bo[buf].filetype)
		if lang and pcall(vim.treesitter.start, buf, lang) then
			vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
			vim.wo.foldmethod = "expr"
		end
	end,
})
