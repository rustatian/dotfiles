return {
	----------
	-- Sys  --
	----------
	{
		"folke/lazydev.nvim",
		ft = "lua",
		opts = {
			library = { "nvim-dap-ui" },
		},
	},
	{
		"nvim-neotest/nvim-nio",
	},

	-------------
	-- Folding --
	-------------
	{
		"kevinhwang91/nvim-ufo",
		dependencies = {
			"kevinhwang91/promise-async",
		},
	},

	---------
	-- C++ --
	---------
	{
		"p00f/clangd_extensions.nvim",
		ft = { "c", "cpp", "objc", "objcpp", "cuda" },
		opts = {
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
		},
	},

	---------
	-- Zig --
	---------
	{
		"ziglang/zig.vim",
		ft = "zig",
	},

	-----------------------
	-- GUI enhancements --
	-----------------------
	{
		"ellisonleao/gruvbox.nvim",
		lazy = false,
		priority = 1000,
	},
	{
		"folke/todo-comments.nvim",
		event = "VimEnter",
		dependencies = { "nvim-lua/plenary.nvim" },
		opts = { signs = true },
	},
	{
		"nvim-telescope/telescope-ui-select.nvim",
	},
	{
		"utilyre/barbecue.nvim",
		name = "barbecue",
		version = "*",
		dependencies = {
			"SmiteshP/nvim-navic",
		},
	},
	{
		"j-hui/fidget.nvim",
	},
	{
		"nvim-treesitter/nvim-treesitter",
		lazy = false,
		branch = "main",
		build = ":TSUpdate",
	},

	"nvim-treesitter/nvim-treesitter-context",
	{
		"stevearc/conform.nvim",
	},
	--------------
	-- Snippets --
	--------------
	{
		"L3MON4D3/LuaSnip",
		version = "v2.*",
		dependencies = { "rafamadriz/friendly-snippets" },
	},
	"github/copilot.vim",

	--------------------
	-- Autocompletion --
	--------------------
	{
		"saghen/blink.cmp",
		version = "1.*",
		lazy = false,
		config = function()
			-- Setup done in after/plugin/cmp.lua
		end,
	},

	-------------------------
	--- LSP configuration ---
	-------------------------
	{
		"mason-org/mason.nvim",
		build = ":MasonUpdate",
	},
	{
		"neovim/nvim-lspconfig",
	},
	"mason-org/mason-lspconfig.nvim",

	-------------------
	--  Diagnostic   --
	-------------------
	"folke/trouble.nvim",
	{
		"nvimtools/none-ls.nvim",
		dependencies = { "nvim-lua/plenary.nvim" },
	},

	-----------
	-- Debug --
	-----------
	{
		"mfussenegger/nvim-dap",
		dependencies = {
			{
				"rcarriga/nvim-dap-ui",
				dependencies = { "nvim-neotest/nvim-nio" },
			},
			"theHamsta/nvim-dap-virtual-text",
			{
				"jay-babu/mason-nvim-dap.nvim",
				dependencies = { "mason-org/mason.nvim" },
			},
		},
		keys = {
			{ "<leader>dc", function() require("dap").continue() end, desc = "DAP: [D]ebug [C]ontinue/Start" },
			{ "<leader>dx", function() require("dap").terminate() end, desc = "DAP: [D]ebug E[x]it/Terminate" },
			{ "<leader>dr", function() require("dap").repl.toggle() end, desc = "DAP: [D]ebug [R]EPL Toggle" },
			{ "<leader>dl", function() require("dap").run_last() end, desc = "DAP: [D]ebug Run [L]ast" },
			{ "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "DAP: [D]ebug [B]reakpoint Toggle" },
			{
				"<leader>dB",
				function() require("dap").set_breakpoint(vim.fn.input("Breakpoint condition: ")) end,
				desc = "DAP: [D]ebug [B]reakpoint Conditional",
			},
			{
				"<leader>dp",
				function() require("dap").set_breakpoint(nil, nil, vim.fn.input("Log point message: ")) end,
				desc = "DAP: [D]ebug Log [P]oint",
			},
			{ "<leader>do", function() require("dap").step_over() end, desc = "DAP: [D]ebug Step [O]ver" },
			{ "<leader>di", function() require("dap").step_into() end, desc = "DAP: [D]ebug Step [I]nto" },
			{ "<leader>dO", function() require("dap").step_out() end, desc = "DAP: [D]ebug Step [O]ut" },
			{ "<leader>du", function() require("dapui").toggle() end, desc = "DAP: [D]ebug [U]I Toggle" },
			{ "<leader>de", function() require("dapui").eval() end, desc = "DAP: [D]ebug [E]val Expression" },
			{ "<leader>dh", function() require("dap.ui.widgets").hover() end, desc = "DAP: [D]ebug [H]over" },
			{
				"<leader>df",
				function()
					local widgets = require("dap.ui.widgets")
					widgets.centered_float(widgets.frames)
				end,
				desc = "DAP: [D]ebug [F]rames",
			},
			{
				"<leader>ds",
				function()
					local widgets = require("dap.ui.widgets")
					widgets.centered_float(widgets.scopes)
				end,
				desc = "DAP: [D]ebug [S]copes",
			},
			{
				"<leader>dt",
				function()
					local ft = vim.bo.filetype
					if ft == "go" then
						require("dap-go").debug_test()
					elseif ft == "python" then
						require("dap-python").test_method()
					else
						vim.notify("Test debugging not supported for " .. ft, vim.log.levels.WARN)
					end
				end,
				desc = "DAP: [D]ebug [T]est Nearest",
			},
			{
				"<leader>dT",
				function()
					local ft = vim.bo.filetype
					if ft == "go" then
						require("dap-go").debug_last_test()
					elseif ft == "python" then
						require("dap-python").test_class()
					else
						vim.notify("Test debugging not supported for " .. ft, vim.log.levels.WARN)
					end
				end,
				desc = "DAP: [D]ebug [T]est Last/Class",
			},
		},
		config = function()
			require("custom.dap").setup()
		end,
	},
	{
		"leoluz/nvim-dap-go",
		ft = "go",
		dependencies = { "mfussenegger/nvim-dap" },
		config = true,
	},
	{
		"mfussenegger/nvim-dap-python",
		ft = "python",
		dependencies = { "mfussenegger/nvim-dap" },
		config = function()
			require("dap-python").setup("uv")
		end,
	},

	{
		"folke/which-key.nvim",
		event = "VimEnter",
		config = function()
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
	},

	----------
	-- Tree --
	----------
	{
		"nvim-telescope/telescope.nvim",
		dependencies = {
			"nvim-lua/plenary.nvim",
			{
				"nvim-telescope/telescope-fzf-native.nvim",
				build = "make",
			},
		},
	},

	{
		"nvim-tree/nvim-tree.lua",
	},

	-----------
	-- Other --
	-----------

	-- Autopairs
	{
		"windwp/nvim-autopairs",
		event = "InsertEnter",
		config = function()
			require("nvim-autopairs").setup({})
		end,
	},

	-- Git
	{
		"lewis6991/gitsigns.nvim",
		event = { "BufReadPre", "BufNewFile" },
		config = function()
			require("custom.git").setup()
		end,
	},

	{
		"lukas-reineke/indent-blankline.nvim",
		main = "ibl",
		config = function()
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
		end,
	},

	"tpope/vim-fugitive",

	-- Comment
	{
		"numToStr/Comment.nvim",
		event = { "BufReadPre", "BufNewFile" },
		config = function()
			require("Comment").setup()
		end,
	},
	{
		"nvim-mini/mini.nvim",
		version = "*",
		lazy = false,
		config = function()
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
		end,
	},
}
