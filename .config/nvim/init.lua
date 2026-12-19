local set = vim.opt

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

-- Set highlight on search, but clear on pressing <Esc> in normal mode
set.hlsearch = true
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
vim.o.foldenable = true
vim.o.foldtext = ""
vim.o.foldcolumn = "0" -- '0' is not bad
vim.o.foldlevel = 99 -- Using ufo provider need a large value, feel free to decrease the value
vim.o.foldlevelstart = 99

-- set termguicolors to enable highlight groups
set.termguicolors = true

-- Preview substitutions live, as you type!
set.inccommand = "split"

-- Disable zig.vim format-on-save so conform.nvim formats Zig files once via zls.
vim.g.zig_fmt_autosave = 0

-- splits
set.splitright = true
set.splitbelow = true

-- set how neovim will display the following chars
set.list = true
-- set.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
set.listchars = set.listchars + "space:·"

set.mouse = "a"
set.number = true
set.relativenumber = true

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
set.clipboard = "unnamedplus"

set.showmatch = true
set.cursorline = true

local group = vim.api.nvim_create_augroup("CursorLineControl", { clear = true })
local set_cursorline = function(event, value, pattern)
	vim.api.nvim_create_autocmd(event, {
		group = group,
		pattern = pattern,
		callback = function()
			vim.opt_local.cursorline = value
		end,
	})
end
set_cursorline("WinLeave", false)
set_cursorline("WinEnter", true)
set_cursorline("FileType", false, "TelescopePrompt")

-- Delete built-in global LSP keymaps that conflict with Telescope mappings.
for _, key in ipairs({ "grn", "gra", "grr", "gri", "grt", "grx" }) do
	pcall(vim.keymap.del, "n", key)
end
pcall(vim.keymap.del, "x", "gra")

----------
-- TABS --
----------
set.autoindent = true
set.wrap = true
set.tabstop = 4
set.shiftwidth = 4
set.expandtab = false
set.breakindent = true

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
	local lazyrepo = "https://github.com/folke/lazy.nvim.git"
	local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
	if vim.v.shell_error ~= 0 then
		vim.api.nvim_echo({
			{ "Failed to clone lazy.nvim:\n", "ErrorMsg" },
			{ out, "WarningMsg" },
			{ "\nPress any key to exit..." },
		}, true, {})
		vim.fn.getchar()
		os.exit(1)
	end
end

set.rtp:prepend(lazypath)

require("lazy").setup("custom.plugins", {
	ui = {
		icons = {
			cmd = "⌘",
			config = "🛠",
			event = "📅",
			ft = "📂",
			init = "⚙",
			keys = "🗝",
			plugin = "🔌",
			runtime = "💻",
			source = "📄",
			start = "🚀",
			task = "📌",
		},
	},
})
