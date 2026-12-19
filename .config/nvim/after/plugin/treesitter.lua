require("nvim-treesitter").setup({
	install_dir = vim.env.HOME .. "/.config/treesitter",
})

local parsers = {
	"bash",
	"c",
	"cpp",
	"dockerfile",
	"go",
	"gomod",
	"gosum",
	"html",
	"javascript",
	"json",
	"lua",
	"make",
	"markdown",
	"php",
	"python",
	"rust",
	"toml",
	"tsx",
	"typescript",
	"yaml",
	"zig",
}

local installed = require("nvim-treesitter").get_installed("parsers")
local missing = vim.tbl_filter(function(lang)
	return not vim.list_contains(installed, lang)
end, parsers)
if #missing > 0 then
	require("nvim-treesitter").install(missing)
end

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("TreesitterStart", { clear = true }),
	callback = function(ev)
		local lang = vim.treesitter.language.get_lang(ev.match)
		if not lang then
			return
		end
		if pcall(vim.treesitter.start, ev.buf, lang) and vim.treesitter.query.get(lang, "indents") then
			vim.bo[ev.buf].indentexpr = require("nvim-treesitter").indentexpr
		end
	end,
})

require("treesitter-context").setup({
	enable = true,
	max_lines = 5,
	min_window_height = 0,
	line_numbers = true,
	multiline_threshold = 2,
	multiwindow = false,
	trim_scope = "outer",
	mode = "cursor",
	separator = nil,
	zindex = 20,
})
