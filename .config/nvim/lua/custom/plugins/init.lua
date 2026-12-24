local M = {}

local eager_specs = {
	-- Eager plugins (dependencies listed before dependents).
	"https://github.com/navarasu/onedark.nvim",
	{ src = "https://github.com/nvim-mini/mini.nvim", version = vim.version.range("*") },
	"https://github.com/SmiteshP/nvim-navic",
	"https://github.com/j-hui/fidget.nvim",
	{ src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
	"https://github.com/nvim-treesitter/nvim-treesitter-context",
	"https://github.com/stevearc/conform.nvim",
	"https://github.com/rafamadriz/friendly-snippets",
	{ src = "https://github.com/saghen/blink.cmp", version = vim.version.range("1.*") },
	-- Kept on rtp so blink.cmp can require lazydev.integrations.blink on any filetype.
	"https://github.com/folke/lazydev.nvim",
	"https://github.com/mason-org/mason.nvim",
	"https://github.com/neovim/nvim-lspconfig",
	"https://github.com/mason-org/mason-lspconfig.nvim",
	"https://github.com/folke/trouble.nvim",
	"https://github.com/mfussenegger/nvim-lint",
	"https://github.com/ibhagwan/fzf-lua",
	"https://github.com/nvim-tree/nvim-tree.lua",
	"https://github.com/lukas-reineke/indent-blankline.nvim",
	"https://github.com/tpope/vim-fugitive",
}

-- Deferred plugins (loaded via augroup UserLazyPlugins or DAP keymaps).
local lazy_specs = {
	"https://github.com/folke/todo-comments.nvim",
	"https://github.com/folke/which-key.nvim",
	"https://github.com/windwp/nvim-autopairs",
	"https://github.com/lewis6991/gitsigns.nvim",
	"https://github.com/nvim-neotest/nvim-nio",
	"https://github.com/mfussenegger/nvim-dap",
	"https://github.com/rcarriga/nvim-dap-ui",
	"https://github.com/theHamsta/nvim-dap-virtual-text",
	"https://github.com/jay-babu/mason-nvim-dap.nvim",
	"https://github.com/leoluz/nvim-dap-go",
	"https://github.com/mfussenegger/nvim-dap-python",
}

local function setup_pack_hooks()
	vim.api.nvim_create_autocmd("PackChanged", {
		group = vim.api.nvim_create_augroup("UserPackHooks", { clear = true }),
		callback = function(ev)
			local name, kind = ev.data.spec.name, ev.data.kind

			if name == "nvim-treesitter" and kind == "update" then
				if not ev.data.active then
					vim.cmd.packadd("nvim-treesitter")
					require("nvim-treesitter").setup({
						install_dir = vim.env.HOME .. "/.config/treesitter",
					})
				end
				vim.cmd("TSUpdate")
			end

			if name == "mason.nvim" and kind == "update" and vim.fn.exists(":MasonUpdate") == 2 then
				vim.cmd("MasonUpdate")
			end
		end,
	})
end

local function setup_mini()
	local mini_icons = require("mini.icons")
	mini_icons.setup({
		default = {
			file = { glyph = "󰈤" },
		},
		file = {
			[".gitignore"] = { glyph = "", hl = "MiniIconsRed" },
		},
		extension = {
			lua = { hl = "Special" },
			log = { glyph = "", hl = "MiniIconsGreen" },
		},
	})
	mini_icons.mock_nvim_web_devicons()

	require("mini.ai").setup({ n_lines = 500 })
	require("mini.surround").setup()

	local mini_statusline = require("mini.statusline")
	-- https://github.com/nvim-mini/mini.nvim/blob/main/readmes/mini-statusline.md
	mini_statusline.setup({
		content = {
			active = function()
				local mode, mode_hl = mini_statusline.section_mode({ trunc_width = 120 })
				local git           = mini_statusline.section_git({ trunc_width = 40 })
				local diff          = mini_statusline.section_diff({ trunc_width = 75 })
				local diagnostics   = mini_statusline.section_diagnostics({ trunc_width = 75 })
				local lsp           = mini_statusline.section_lsp({ trunc_width = 75 })
				local filename      = mini_statusline.section_filename({ trunc_width = 140 })
				local fileinfo      = mini_statusline.section_fileinfo({ trunc_width = 120 })
				local location      = mini_statusline.section_location({ trunc_width = 75 })
				local search        = mini_statusline.section_searchcount({ trunc_width = 75 })

				local icon = mini_icons.get("file", vim.fn.expand("%:t")) or ""
				if icon ~= "" then
					filename = icon .. " " .. filename
				end

				return mini_statusline.combine_groups({
					{ hl = mode_hl,                  strings = { mode } },
					{ hl = "MiniStatuslineDevinfo",  strings = { git, diff, diagnostics, lsp } },
					"%<",
					{ hl = "MiniStatuslineFilename", strings = { filename } },
					"%=",
					{ hl = "MiniStatuslineFileinfo", strings = { fileinfo } },
					{ hl = mode_hl,                  strings = { search, location } },
				})
			end,
		},
	})
end

local function setup_ibl()
	require("ibl").setup({
		indent = {
			highlight = { "Whitespace" },
			char = "┊",
		},
		scope = {
			show_start = false,
			show_end = false,
			highlight = { "Whitespace" },
		},
	})
end

local function setup_lazy_plugins()
	local group = vim.api.nvim_create_augroup("UserLazyPlugins", { clear = true })

	vim.api.nvim_create_autocmd("FileType", {
		group = group,
		pattern = "lua",
		once = true,
		callback = function()
			require("lazydev").setup({
				library = { "nvim-dap-ui" },
				integrations = { cmp = false },
			})
		end,
	})

	vim.api.nvim_create_autocmd("VimEnter", {
		group = group,
		once = true,
		callback = function()
			vim.cmd.packadd("todo-comments.nvim")
			require("todo-comments").setup()

			vim.cmd.packadd("which-key.nvim")
			local wk = require("which-key")
			wk.setup()
			wk.add({
				{ "<leader>c", group = "Code" },
				{ "<leader>d", group = "Debug" },
				{ "<leader>h", group = "Hunk (Git)" },
				{ "<leader>r", group = "Rename" },
				{ "<leader>s", group = "Search" },
				{ "<leader>t", group = "Toggle" },
				{ "<leader>w", group = "Workspace" },
				{ "<leader>x", group = "Trouble" },
			})
		end,
	})

	vim.api.nvim_create_autocmd("InsertEnter", {
		group = group,
		once = true,
		callback = function()
			vim.cmd.packadd("nvim-autopairs")
			require("nvim-autopairs").setup()
		end,
	})

	vim.api.nvim_create_autocmd({ "BufReadPre", "BufNewFile" }, {
		group = group,
		once = true,
		callback = function()
			vim.cmd.packadd("gitsigns.nvim")
			require("custom.git").setup()
		end,
	})
end

local function setup_dap_keys()
	local dap_loaded = false
	local dap_go_loaded = false
	local dap_python_loaded = false

	local function load_dap()
		if not dap_loaded then
			dap_loaded = true
			vim.cmd.packadd("nvim-nio")
			vim.cmd.packadd("nvim-dap")
			vim.cmd.packadd("nvim-dap-ui")
			vim.cmd.packadd("nvim-dap-virtual-text")
			vim.cmd.packadd("mason-nvim-dap.nvim")
			require("custom.dap").setup()
		end

		if vim.bo.filetype == "go" and not dap_go_loaded then
			dap_go_loaded = true
			vim.cmd.packadd("nvim-dap-go")
			require("dap-go").setup()
		end

		if vim.bo.filetype == "python" and not dap_python_loaded then
			dap_python_loaded = true
			vim.cmd.packadd("nvim-dap-python")
			require("dap-python").setup("uv")
		end
	end

	local function map_dap(lhs, fn, desc)
		vim.keymap.set("n", lhs, function()
			load_dap()
			fn()
		end, { desc = desc })
	end

	map_dap("<leader>dc", function() require("dap").continue() end, "DAP: Debug Continue/Start")
	map_dap("<leader>dx", function() require("dap").terminate() end, "DAP: Debug Exit/Terminate")
	map_dap("<leader>dr", function() require("dap").repl.toggle() end, "DAP: Debug REPL Toggle")
	map_dap("<leader>dl", function() require("dap").run_last() end, "DAP: Debug Run Last")
	map_dap("<leader>db", function() require("dap").toggle_breakpoint() end, "DAP: Debug Breakpoint Toggle")
	map_dap("<leader>dB", function() require("dap").set_breakpoint(vim.fn.input("Breakpoint condition: ")) end, "DAP: Debug Breakpoint Conditional")
	map_dap("<leader>dp", function() require("dap").set_breakpoint(nil, nil, vim.fn.input("Log point message: ")) end, "DAP: Debug Log Point")
	map_dap("<leader>do", function() require("dap").step_over() end, "DAP: Debug Step Over")
	map_dap("<leader>di", function() require("dap").step_into() end, "DAP: Debug Step Into")
	map_dap("<leader>dO", function() require("dap").step_out() end, "DAP: Debug Step Out")
	map_dap("<leader>du", function() require("dapui").toggle() end, "DAP: Debug UI Toggle")
	map_dap("<leader>de", function() require("dapui").eval() end, "DAP: Debug Eval Expression")
	map_dap("<leader>dh", function() require("dap.ui.widgets").hover() end, "DAP: Debug Hover")
	map_dap("<leader>df", function()
		local widgets = require("dap.ui.widgets")
		widgets.centered_float(widgets.frames)
	end, "DAP: Debug Frames")
	map_dap("<leader>ds", function()
		local widgets = require("dap.ui.widgets")
		widgets.centered_float(widgets.scopes)
	end, "DAP: Debug Scopes")
	map_dap("<leader>dt", function()
		local ft = vim.bo.filetype
		if ft == "go" then
			require("dap-go").debug_test()
		elseif ft == "python" then
			require("dap-python").test_method()
		else
			vim.notify("Test debugging not supported for " .. ft, vim.log.levels.WARN)
		end
	end, "DAP: Debug Test Nearest")
	map_dap("<leader>dT", function()
		local ft = vim.bo.filetype
		if ft == "go" then
			require("dap-go").debug_last_test()
		elseif ft == "python" then
			require("dap-python").test_class()
		else
			vim.notify("Test debugging not supported for " .. ft, vim.log.levels.WARN)
		end
	end, "DAP: Debug Test Last/Class")
end

function M.setup()
	setup_pack_hooks()

	vim.pack.add(eager_specs)
	vim.pack.add(lazy_specs, { load = function() end })

	setup_mini()
	setup_ibl()
	setup_lazy_plugins()
	setup_dap_keys()
end

return M
