require("tokyonight").setup({
	style = "night",
	styles = {
		comments = { italic = false },
		keywords = { italic = false },
	},
	on_highlights = function(hl, _c)
		hl.SignColumn.bg = "NONE"
		hl.FoldColumn.bg = "NONE"
	end,
})
vim.o.background = "dark"
vim.cmd.colorscheme("tokyonight-night")

require("nvim-navic").setup({
	highlight = true,
	click = true,
	lsp = {
		auto_attach = true,
		preference = { "gopls", "ty", "ts_ls", "yamlls", "clangd", "rust_analyzer" },
	},
})

require("custom.winbar").setup()
