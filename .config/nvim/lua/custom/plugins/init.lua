local M = {}

local specs = {
	-- Eager plugins (dependencies listed before dependents).
	"https://github.com/ellisonleao/gruvbox.nvim",
	{ src = "https://github.com/nvim-mini/mini.nvim", version = vim.version.range("*") },
	"https://github.com/nvim-lua/plenary.nvim",
	"https://github.com/kevinhwang91/promise-async",
	"https://github.com/kevinhwang91/nvim-ufo",
	"https://github.com/SmiteshP/nvim-navic",
	"https://github.com/j-hui/fidget.nvim",
	{ src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
	"https://github.com/nvim-treesitter/nvim-treesitter-context",
	"https://github.com/stevearc/conform.nvim",
	"https://github.com/rafamadriz/friendly-snippets",
	{ src = "https://github.com/L3MON4D3/LuaSnip", version = vim.version.range("2.*") },
	{ src = "https://github.com/saghen/blink.cmp", version = vim.version.range("1.*") },
	-- Kept on rtp so blink.cmp can require lazydev.integrations.blink on any filetype.
	"https://github.com/folke/lazydev.nvim",
	"https://github.com/mason-org/mason.nvim",
	"https://github.com/neovim/nvim-lspconfig",
	"https://github.com/mason-org/mason-lspconfig.nvim",
	"https://github.com/folke/trouble.nvim",
	"https://github.com/nvimtools/none-ls.nvim",
	"https://github.com/nvim-telescope/telescope-fzf-native.nvim",
	"https://github.com/nvim-telescope/telescope-ui-select.nvim",
	"https://github.com/nvim-telescope/telescope.nvim",
	"https://github.com/nvim-tree/nvim-tree.lua",
	"https://github.com/lukas-reineke/indent-blankline.nvim",
	"https://github.com/tpope/vim-fugitive",

	-- Deferred plugins (loaded via augroup UserLazyPlugins or DAP keymaps).
	{ src = "https://github.com/dchinmay2/clangd_extensions.nvim", data = { lazy = true } },
	{ src = "https://github.com/folke/todo-comments.nvim", data = { lazy = true } },
	{ src = "https://github.com/folke/which-key.nvim", data = { lazy = true } },
	{ src = "https://github.com/windwp/nvim-autopairs", data = { lazy = true } },
	{ src = "https://github.com/lewis6991/gitsigns.nvim", data = { lazy = true } },
	{ src = "https://github.com/nvim-neotest/nvim-nio", data = { lazy = true } },
	{ src = "https://github.com/mfussenegger/nvim-dap", data = { lazy = true } },
	{ src = "https://github.com/rcarriga/nvim-dap-ui", data = { lazy = true } },
	{ src = "https://github.com/theHamsta/nvim-dap-virtual-text", data = { lazy = true } },
	{ src = "https://github.com/jay-babu/mason-nvim-dap.nvim", data = { lazy = true } },
	{ src = "https://github.com/leoluz/nvim-dap-go", data = { lazy = true } },
	{ src = "https://github.com/mfussenegger/nvim-dap-python", data = { lazy = true } },
}

local function setup_pack_hooks()
	vim.api.nvim_create_autocmd("PackChanged", {
		group = vim.api.nvim_create_augroup("UserPackHooks", { clear = true }),
		callback = function(ev)
			local name, kind = ev.data.spec.name, ev.data.kind

			if name == "telescope-fzf-native.nvim" and (kind == "install" or kind == "update") then
				local res = vim.system({ "make" }, { cwd = ev.data.path }):wait()
				if res.code ~= 0 then
					vim.notify("Failed to build telescope-fzf-native.nvim:\n" .. (res.stderr or ""), vim.log.levels.ERROR)
				end
			end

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
	require("mini.icons").setup({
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
	MiniIcons.mock_nvim_web_devicons()

	require("mini.ai").setup({ n_lines = 500 })
	require("mini.surround").setup()

	-- https://github.com/nvim-mini/mini.nvim/blob/main/readmes/mini-statusline.md
	require("mini.statusline").setup({
		content = {
			active = function()
				local mode, mode_hl = MiniStatusline.section_mode({ trunc_width = 120 })
				local git           = MiniStatusline.section_git({ trunc_width = 40 })
				local diff          = MiniStatusline.section_diff({ trunc_width = 75 })
				local diagnostics   = MiniStatusline.section_diagnostics({ trunc_width = 75 })
				local lsp           = MiniStatusline.section_lsp({ trunc_width = 75 })
				local filename      = MiniStatusline.section_filename({ trunc_width = 140 })
				local fileinfo      = MiniStatusline.section_fileinfo({ trunc_width = 120 })
				local location      = MiniStatusline.section_location({ trunc_width = 75 })
				local search        = MiniStatusline.section_searchcount({ trunc_width = 75 })

				local icon = MiniIcons.get("file", vim.fn.expand("%:t")) or ""
				if icon ~= "" then
					filename = icon .. " " .. filename
				end

				return MiniStatusline.combine_groups({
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
	-- Link the group on each ColorScheme event because themes clear highlights.
	local hooks = require("ibl.hooks")
	hooks.register(hooks.type.HIGHLIGHT_SETUP, function()
		vim.api.nvim_set_hl(0, "IndentBlanklineChar", { link = "Whitespace" })
	end)

	require("ibl").setup({
		indent = {
			highlight = {
				"Whitespace",
			},
			char = "┊",
		},
		scope = {
			show_start = false,
			show_end = false,
			char = "┊",
			highlight = {
				"IndentBlanklineChar",
			},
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

	vim.api.nvim_create_autocmd("FileType", {
		group = group,
		pattern = { "c", "cpp", "objc", "objcpp", "cuda" },
		once = true,
		callback = function()
			vim.cmd.packadd("clangd_extensions.nvim")
			require("clangd_extensions").setup({
				inlay_hints = {
					inline = false,
				},
				ast = {
					role_icons = {
						type = "",
						declaration = "",
						expression = "",
						specifier = "",
						statement = "",
						["template argument"] = "",
					},
					kind_icons = {
						Compound = "",
						Recovery = "",
						TranslationUnit = "",
						PackExpansion = "",
						TemplateTypeParm = "",
						TemplateTemplateParm = "",
						TemplateParamObject = "",
					},
				},
			})
		end,
	})

	vim.api.nvim_create_autocmd("VimEnter", {
		group = group,
		once = true,
		callback = function()
			vim.cmd.packadd("todo-comments.nvim")
			require("todo-comments").setup({ signs = true })

			vim.cmd.packadd("which-key.nvim")
			require("which-key").setup()
			require("which-key").add({
				{ "<leader>c", group = "[C]ode" },
				{ "<leader>d", group = "[D]ebug" },
				{ "<leader>h", group = "[H]unk (Git)" },
				{ "<leader>r", group = "[R]ename" },
				{ "<leader>s", group = "[S]earch" },
				{ "<leader>t", group = "[T]oggle" },
				{ "<leader>w", group = "[W]orkspace" },
				{ "<leader>x", group = "Trouble" },
			})
		end,
	})

	vim.api.nvim_create_autocmd("InsertEnter", {
		group = group,
		once = true,
		callback = function()
			vim.cmd.packadd("nvim-autopairs")
			require("nvim-autopairs").setup({})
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

	map_dap("<leader>dc", function() require("dap").continue() end, "DAP: [D]ebug [C]ontinue/Start")
	map_dap("<leader>dx", function() require("dap").terminate() end, "DAP: [D]ebug E[x]it/Terminate")
	map_dap("<leader>dr", function() require("dap").repl.toggle() end, "DAP: [D]ebug [R]EPL Toggle")
	map_dap("<leader>dl", function() require("dap").run_last() end, "DAP: [D]ebug Run [L]ast")
	map_dap("<leader>db", function() require("dap").toggle_breakpoint() end, "DAP: [D]ebug [B]reakpoint Toggle")
	map_dap("<leader>dB", function() require("dap").set_breakpoint(vim.fn.input("Breakpoint condition: ")) end, "DAP: [D]ebug [B]reakpoint Conditional")
	map_dap("<leader>dp", function() require("dap").set_breakpoint(nil, nil, vim.fn.input("Log point message: ")) end, "DAP: [D]ebug Log [P]oint")
	map_dap("<leader>do", function() require("dap").step_over() end, "DAP: [D]ebug Step [O]ver")
	map_dap("<leader>di", function() require("dap").step_into() end, "DAP: [D]ebug Step [I]nto")
	map_dap("<leader>dO", function() require("dap").step_out() end, "DAP: [D]ebug Step [O]ut")
	map_dap("<leader>du", function() require("dapui").toggle() end, "DAP: [D]ebug [U]I Toggle")
	map_dap("<leader>de", function() require("dapui").eval() end, "DAP: [D]ebug [E]val Expression")
	map_dap("<leader>dh", function() require("dap.ui.widgets").hover() end, "DAP: [D]ebug [H]over")
	map_dap("<leader>df", function()
		local widgets = require("dap.ui.widgets")
		widgets.centered_float(widgets.frames)
	end, "DAP: [D]ebug [F]rames")
	map_dap("<leader>ds", function()
		local widgets = require("dap.ui.widgets")
		widgets.centered_float(widgets.scopes)
	end, "DAP: [D]ebug [S]copes")
	map_dap("<leader>dt", function()
		local ft = vim.bo.filetype
		if ft == "go" then
			require("dap-go").debug_test()
		elseif ft == "python" then
			require("dap-python").test_method()
		else
			vim.notify("Test debugging not supported for " .. ft, vim.log.levels.WARN)
		end
	end, "DAP: [D]ebug [T]est Nearest")
	map_dap("<leader>dT", function()
		local ft = vim.bo.filetype
		if ft == "go" then
			require("dap-go").debug_last_test()
		elseif ft == "python" then
			require("dap-python").test_class()
		else
			vim.notify("Test debugging not supported for " .. ft, vim.log.levels.WARN)
		end
	end, "DAP: [D]ebug [T]est Last/Class")
end

function M.setup()
	setup_pack_hooks()

	vim.pack.add(specs, {
		load = function(plug_data)
			if plug_data.spec.data and plug_data.spec.data.lazy then
				return
			end
			vim.cmd.packadd({
				vim.fn.escape(plug_data.spec.name, " "),
				bang = vim.v.vim_did_init == 0,
				magic = { file = false },
			})
		end,
	})

	setup_mini()
	setup_ibl()
	setup_lazy_plugins()
	setup_dap_keys()
end

return M
