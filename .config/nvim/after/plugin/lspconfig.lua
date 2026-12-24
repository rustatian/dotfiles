local servers = {
	"bashls",
	"buf_ls",
	"clangd",
	"docker_compose_language_service",
	"dockerls",
	"fish_lsp",
	"gh_actions_ls",
	"gitlab_ci_ls",
	"golangci_lint_ls",
	"gopls",
	"helm_ls",
	"html",
	"hyprls",
	"intelephense",
	"jqls",
	"jsonls",
	"lua_ls",
	"marksman",
	"ruff",
	"rust_analyzer",
	"sqlls",
	"stylelint_lsp",
	"systemd_lsp",
	"terraformls",
	"ts_ls",
	"ty",
	"yamlls",
	"zls",
}

local mason_exclude = {
	stylelint_lsp = true,
	ty = true,
}

local mason_ok, mason = pcall(require, "mason")
if mason_ok then
	mason.setup({
		ui = {
			icons = {
				package_installed = "✓",
				package_pending = "➜",
				package_uninstalled = "✗",
			},
		},
	})

	require("mason-lspconfig").setup({
		ensure_installed = vim.tbl_filter(function(name)
			return not mason_exclude[name]
		end, servers),
		automatic_enable = false,
	})
end

vim.lsp.config("*", {
	capabilities = require("blink.cmp").get_lsp_capabilities(),
})

vim.lsp.config("rust_analyzer", {
	settings = {
		["rust-analyzer"] = {
			imports = {
				granularity = {
					group = "module",
				},
				prefix = "self",
			},
		},
	},
})

vim.lsp.config("buf_ls", {
	cmd = { "buf", "lsp", "serve", "--timeout=0", "--log-format=text" },
})

vim.lsp.config("gopls", {
	settings = {
		gopls = {
			usePlaceholders = true,
			buildFlags = { "-tags=debug" },
			analyses = {
				shadow = true,
			},
			staticcheck = true,
			gofumpt = true,
			hints = {
				parameterNames = true,
				assignVariableTypes = true,
				constantValues = true,
				rangeVariableTypes = true,
				compositeLiteralTypes = true,
				compositeLiteralFields = true,
				functionTypeParameters = true,
			},
		},
	},
})

vim.lsp.config("clangd", {
	cmd = {
		"clangd",
		"--background-index",
		"--clang-tidy",
		"--header-insertion=iwyu",
		"--completion-style=detailed",
		"--function-arg-placeholders",
		"--fallback-style=llvm",
	},
	flags = {
		debounce_text_changes = 200,
	},
	init_options = {
		clangdFileStatus = true,
		usePlaceholders = true,
		completeUnimported = true,
		semanticHighlighting = true,
	},
})

vim.lsp.config("ruff", {
	init_options = {
		settings = {
			lineLength = 120,
			fixAll = true,
			organizeImports = true,
			showSyntaxErrors = true,
			lint = {
				enable = true,
			},
		},
	},
})

vim.lsp.config("ty", {
	settings = {
		ty = {
			showSyntaxErrors = true,
			completions = {
				autoImport = true,
			},
			inlayHints = {
				variableTypes = true,
				callArgumentNames = true,
			},
			diagnosticMode = "workspace",
			configuration = {
				rules = {
					["unresolved-reference"] = "warn",
				},
			},
		},
	},
})

vim.lsp.config("intelephense", {
	init_options = {
		globalStoragePath = vim.env.HOME .. "/.local/share/intelephense",
	},
})

vim.lsp.config("marksman", {
	flags = { debounce_text_changes = 200 },
})

vim.lsp.config("yamlls", {
	settings = {
		yaml = {
			schemas = {
				["https://json.schemastore.org/github-workflow.json"] = "/.github/workflows/*",
				["https://raw.githubusercontent.com/yannh/kubernetes-json-schema/master/master-standalone-strict/all.json"] = "/*.k8s.yaml",
				["https://cdn.jsdelivr.net/gh/roadrunner-server/roadrunner@latest/schemas/config/3.0.schema.json"] = ".rr*.yaml",
			},
		},
	},
})

vim.lsp.enable(servers)

-- Diagnostic configuration
vim.diagnostic.config({
	virtual_text = {
		prefix = "●",
		spacing = 2,
		source = "if_many",
	},
	signs = {
		text = {
			[vim.diagnostic.severity.ERROR] = "E",
			[vim.diagnostic.severity.WARN] = "W",
			[vim.diagnostic.severity.HINT] = "H",
			[vim.diagnostic.severity.INFO] = "I",
		},
	},
	float = {
		border = "rounded",
		source = true,
	},
	severity_sort = true,
	jump = {
		on_jump = function(diagnostic, bufnr)
			if not diagnostic then
				return
			end
			vim.diagnostic.open_float({
				bufnr = bufnr,
				scope = "cursor",
				focus = false,
			})
		end,
	},
})

vim.keymap.set("n", "<space>e", vim.diagnostic.open_float, { desc = "Show diagnostic float" })
vim.keymap.set("n", "<space>q", vim.diagnostic.setloclist, { desc = "Open diagnostic loclist" })

vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true }),
	callback = function(ev)
		local fzf = require("fzf-lua")
		local map = function(keys, func, desc)
			vim.keymap.set("n", keys, func, { buf = ev.buf, desc = "LSP: " .. desc })
		end

		map("gd", fzf.lsp_definitions, "Goto Definition")
		map("gr", fzf.lsp_references, "Goto References")
		map("gI", fzf.lsp_implementations, "Goto Implementation")
		map("<leader>D", fzf.lsp_typedefs, "Type Definition")
		map("<leader>ss", fzf.lsp_document_symbols, "Search Document Symbols")
		map("<leader>ws", fzf.lsp_live_workspace_symbols, "Workspace Symbols")
		map("<leader>rn", vim.lsp.buf.rename, "Rename")
		map("<leader>ca", vim.lsp.buf.code_action, "Code Action")
		map("gD", vim.lsp.buf.declaration, "Goto Declaration")
		map("<C-k>", vim.lsp.buf.signature_help, "Signature Help")

		local client = vim.lsp.get_client_by_id(ev.data.client_id)
		if not client then
			return
		end

		if client:supports_method("textDocument/inlayHint", ev.buf) then
			vim.lsp.inlay_hint.enable(true, { bufnr = ev.buf })
		end

		if client:supports_method("textDocument/documentHighlight", ev.buf) then
			local hl_group = vim.api.nvim_create_augroup("UserLspHighlight_" .. ev.buf, { clear = true })
			vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
				group = hl_group,
				buf = ev.buf,
				callback = vim.lsp.buf.document_highlight,
			})
			vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
				group = hl_group,
				buf = ev.buf,
				callback = vim.lsp.buf.clear_references,
			})
			vim.api.nvim_create_autocmd("LspDetach", {
				group = hl_group,
				buf = ev.buf,
				callback = function(detach_ev)
					for _, other in ipairs(vim.lsp.get_clients({ bufnr = detach_ev.buf })) do
						if other.id ~= detach_ev.data.client_id and other:supports_method("textDocument/documentHighlight", detach_ev.buf) then
							return
						end
					end
					vim.lsp.buf.clear_references()
					vim.api.nvim_clear_autocmds({ group = hl_group, buf = detach_ev.buf })
				end,
			})
		end
	end,
})
