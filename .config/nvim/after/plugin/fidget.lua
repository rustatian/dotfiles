require("fidget").setup({
	progress = {
		display = {
			overrides = {
				rust_analyzer = { name = "rust-analyzer" },
			},
		},
	},
	notification = {
		view = {
			group_separator = "---",
		},
		window = {
			border = "rounded",
			avoid = { "NvimTree" },
		},
	},
})
