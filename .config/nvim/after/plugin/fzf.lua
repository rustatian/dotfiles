local fzf = require("fzf-lua")

fzf.setup({
	defaults = {
		file_icons = "mini",
	},
	grep = {
		hidden = true,
		rg_opts = '--column --line-number --no-heading --color=always --smart-case --max-columns=4096 -g "!.git" -g "!.jj" -e',
	},
})

fzf.register_ui_select()

vim.keymap.set("n", "<leader>?", fzf.oldfiles, { desc = "Find recently opened files" })
vim.keymap.set("n", "<leader>/", fzf.blines, { desc = "Fuzzily search in current buffer" })
vim.keymap.set("n", "<leader>sf", fzf.files, { desc = "Search Files" })
vim.keymap.set("n", "<leader>sh", fzf.helptags, { desc = "Search Help" })
vim.keymap.set("n", "<leader>sw", fzf.grep_cword, { desc = "Search current Word" })
vim.keymap.set("n", "<leader>sg", fzf.live_grep, { desc = "Search by Grep" })
vim.keymap.set("n", "<leader>sd", fzf.diagnostics_workspace, { desc = "Search Diagnostics" })
vim.keymap.set("n", "<leader>sb", fzf.buffers, { desc = "Search Buffers" })
