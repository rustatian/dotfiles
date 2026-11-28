local M = {}

local function set_dap_highlights()
	vim.api.nvim_set_hl(0, "DapBreakpoint", { link = "DiagnosticError" })
	vim.api.nvim_set_hl(0, "DapBreakpointCondition", { link = "DiagnosticWarn" })
	vim.api.nvim_set_hl(0, "DapLogPoint", { link = "DiagnosticInfo" })
	vim.api.nvim_set_hl(0, "DapStopped", { link = "DiagnosticOk" })
	vim.api.nvim_set_hl(0, "DapStoppedLine", { link = "CursorLine" })
	vim.api.nvim_set_hl(0, "DapBreakpointRejected", { link = "Comment" })
end

function M.setup()
	local dap = require("dap")
	local dapui = require("dapui")

	-- mason-nvim-dap uses DAP adapter names, not Mason package names.
	-- https://github.com/jay-babu/mason-nvim-dap.nvim
	require("mason-nvim-dap").setup({
		ensure_installed = { "python", "delve", "codelldb", "cppdbg", "bash" },
		automatic_installation = true,
		handlers = {
			function(config)
				require("mason-nvim-dap").default_setup(config)
			end,

			codelldb = function(config)
				config.adapters = {
					type = "executable",
					command = vim.fn.stdpath("data") .. "/mason/bin/codelldb",
				}
				require("mason-nvim-dap").default_setup(config)
			end,

			cppdbg = function(config)
				config.adapters = {
					id = "cppdbg",
					type = "executable",
					command = vim.fn.stdpath("data") .. "/mason/bin/OpenDebugAD7",
				}
				require("mason-nvim-dap").default_setup(config)
			end,

			bash = function(config)
				config.adapters = {
					type = "executable",
					command = vim.fn.stdpath("data") .. "/mason/bin/bash-debug-adapter",
				}
				require("mason-nvim-dap").default_setup(config)
			end,
		},
	})

	dapui.setup()

	require("nvim-dap-virtual-text").setup({
		enabled = true,
		highlight_changed_variables = true,
		highlight_new_as_changed = false,
		show_stop_reason = true,
		commented = false,
		virt_text_pos = "inline",
	})

	local nvimtree_was_open = false

	local function open_dapui()
		local nvimtree_api = require("nvim-tree.api")
		nvimtree_was_open = nvimtree_api.tree.is_visible()
		if nvimtree_was_open then
			nvimtree_api.tree.close()
		end
		dapui.open()
	end

	local function close_dapui()
		dapui.close()
		if nvimtree_was_open then
			require("nvim-tree.api").tree.open()
			nvimtree_was_open = false
		end
	end

	dap.listeners.before.attach.dapui_config = open_dapui
	dap.listeners.before.launch.dapui_config = open_dapui
	dap.listeners.before.event_terminated.dapui_config = close_dapui
	dap.listeners.before.event_exited.dapui_config = close_dapui

	set_dap_highlights()
	vim.api.nvim_create_autocmd("ColorScheme", {
		group = vim.api.nvim_create_augroup("UserDapHighlights", { clear = true }),
		callback = set_dap_highlights,
	})

	vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DapBreakpoint" })
	vim.fn.sign_define("DapBreakpointCondition", { text = "◐", texthl = "DapBreakpointCondition" })
	vim.fn.sign_define("DapLogPoint", { text = "◆", texthl = "DapLogPoint" })
	vim.fn.sign_define("DapStopped", { text = "→", texthl = "DapStopped", linehl = "DapStoppedLine" })
	vim.fn.sign_define("DapBreakpointRejected", { text = "○", texthl = "DapBreakpointRejected" })
end

return M
