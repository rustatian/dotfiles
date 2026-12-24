vim.loader.enable()

-- Use the Neovim Python 3.13 venv when present on this host.
local venv_python = vim.fn.stdpath("config") .. "/.venv/bin/python"
if vim.uv.fs_stat(venv_python) then
	vim.g.python3_host_prog = venv_python
else
	vim.g.loaded_python3_provider = 0
end

vim.g.mapleader = ";"
vim.g.maplocalleader = "\\"
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
vim.g.loaded_nvim_dir_plugin = 1

-- Clear search highlights on pressing <Esc> in normal mode.
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")

-- save undo history
vim.o.undofile = true

-- case insensitive search
vim.o.ignorecase = true
vim.o.smartcase = true

-- decrease update time
vim.o.updatetime = 250
vim.o.signcolumn = "yes"

-- fold text
vim.o.fillchars = {
	eob = " ",
	fold = " ",
	foldopen = "",
	foldsep = " ",
	foldclose = "",
	vert = "│",
}
vim.o.foldmethod = "indent"
vim.o.foldtext = ""
vim.o.foldlevel = 99
vim.o.foldlevelstart = 99

-- Preview substitutions live, as you type!
vim.o.inccommand = "split"

-- splits
vim.o.splitright = true
vim.o.splitbelow = true

vim.o.mouse = "a"
vim.o.number = true
vim.o.relativenumber = true

-- Use OSC 52 copy with local register paste on headless Linux.
if
	vim.uv.os_uname().sysname == "Linux"
	and (vim.env.WAYLAND_DISPLAY or "") == ""
	and (vim.env.DISPLAY or "") == ""
	and (vim.env.TMUX or "") == ""
then
	local osc52 = require("vim.ui.clipboard.osc52")
	local function paste()
		local rt = vim.fn.getregtype('"')
		if rt == "" then
			return { {}, "" }
		end
		if rt:sub(1, 1) == "\022" then
			rt = "b"
		end
		local lines = vim.fn.getreg('"', 1, true)
		if rt == "V" or rt == "b" then
			lines[#lines + 1] = ""
		end
		return { lines, rt }
	end
	vim.g.clipboard = {
		name = "OSC 52",
		copy = {
			["+"] = osc52.copy("+"),
			["*"] = osc52.copy("*"),
		},
		paste = {
			["+"] = paste,
			["*"] = paste,
		},
	}
end
vim.o.clipboard = "unnamedplus"

vim.o.showmatch = true
vim.o.cursorline = true

local cursorline_group = vim.api.nvim_create_augroup("CursorLineControl", { clear = true })
vim.api.nvim_create_autocmd("WinLeave", {
	group = cursorline_group,
	callback = function()
		vim.opt_local.cursorline = false
	end,
})
vim.api.nvim_create_autocmd("WinEnter", {
	group = cursorline_group,
	callback = function()
		vim.opt_local.cursorline = vim.bo.buftype ~= "prompt" and vim.bo.buftype ~= "terminal"
	end,
})
vim.api.nvim_create_autocmd("TermOpen", {
	group = cursorline_group,
	callback = function()
		vim.opt_local.cursorline = false
	end,
})

-- Delete built-in global LSP keymaps that conflict with the gr mapping.
pcall(vim.keymap.del, "n", { "grn", "gra", "grr", "gri", "grt", "grx" })
pcall(vim.keymap.del, "x", "gra")

----------
-- TABS --
----------
vim.o.tabstop = 4
vim.o.shiftwidth = 4
vim.o.breakindent = true

require("custom.plugins").setup()
