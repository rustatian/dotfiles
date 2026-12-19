require("gruvbox").setup({
	terminal_colors = true,
	undercurl = true,
	underline = true,
	bold = true,
	italic = {
		strings = false,
		emphasis = false,
		comments = false,
		operators = false,
		folds = false,
	},
	strikethrough = true,
	invert_selection = false,
	inverse = true,
	contrast = "hard", -- "hard", "soft", or "" (medium contrast)
	dim_inactive = false,
	transparent_mode = false,
})
vim.o.background = "dark"
vim.cmd("colorscheme gruvbox")

require("nvim-navic").setup({
	highlight = true,
	click = true,
	lsp = {
		auto_attach = true,
		preference = { "gopls", "ty", "ts_ls", "yamlls", "clangd", "rust_analyzer" },
	},
})

require("custom.winbar").setup()
