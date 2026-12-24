require("nvim-tree").setup({
	disable_netrw = true,
	hijack_netrw = false,
	sort = {
		sorter = "case_sensitive",
	},
	diagnostics = {
		enable = true,
		show_on_dirs = true,
		debounce_delay = 50,
	},
	filters = {
		exclude = { ".git", "target" },
	},
})

vim.keymap.set("n", "<C-n>", ":NvimTreeToggle<CR>", { silent = true })
