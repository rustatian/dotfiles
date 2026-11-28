local status_ok, mason = pcall(require, "mason")
if not status_ok then
	return
end

-- LSP servers (for mason-lspconfig)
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
	"systemd_lsp",
	"terraformls",
	"ts_ls",
	"yamlls",
	"zls",
}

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
	ensure_installed = servers,
	automatic_enable = false,
})

-- Install directly via mason-registry because mason-lspconfig maps stylelint_lsp to the deprecated stylelint-lsp package.
local registry = require("mason-registry")
if not registry.is_installed("stylelint-language-server") then
	registry.refresh(function()
		local ok, pkg = pcall(registry.get_package, "stylelint-language-server")
		if ok and not pkg:is_installed() and not pkg:is_installing() then
			pkg:install()
		end
	end)
end
