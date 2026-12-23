require("onedark").setup({
	style = "darker",
	transparent = false,
	term_colors = true,
	code_style = {
		comments = "none",
		keywords = "none",
		functions = "none",
		strings = "none",
		variables = "none",
	},
	highlights = {
		SignColumn = { bg = "NONE" },
		FoldColumn = { bg = "NONE" },
	},
})
vim.o.background = "dark"
require("onedark").load()

require("nvim-navic").setup({
	highlight = true,
	click = true,
	lsp = {
		auto_attach = true,
		preference = { "gopls", "ty", "ts_ls", "yamlls", "clangd", "rust_analyzer" },
	},
})

require("custom.winbar").setup()
