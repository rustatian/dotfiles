local luasnip = require("luasnip")
luasnip.config.setup({
	history = true,
	updateevents = "TextChanged,TextChangedI",
})
require("luasnip.loaders.from_vscode").lazy_load()
require("blink.cmp").setup({
	enabled = function() return not vim.tbl_contains({ "markdown" }, vim.bo.filetype) end,
	cmdline = { enabled = false },
	appearance = {
		nerd_font_variant = 'mono',
	},
	completion = {
		keyword = { range = 'full' },
		accept = { auto_brackets = { enabled = false } },
		list = { selection = { preselect = false, auto_insert = true } },
		menu = {
			auto_show = true,
			min_width = 30,
			max_height = 30,
			draw = {
				columns = {
					{ "kind_icon" },
					{ "label" },
					{ "detail" },
				},
				components = {
					kind_icon = {
						ellipsis = false,
						text = function(ctx)
							local icon = require("mini.icons").get("lsp", ctx.kind)
							return icon .. ctx.icon_gap
						end,
						highlight = function(ctx)
							local _, hl = require("mini.icons").get("lsp", ctx.kind)
							-- priority 20000 so the icon color beats the cursorline highlight (10000)
							return { { group = hl, priority = 20000 } }
						end,
					},
					detail = {
						width = { max = 80 },
						text = function(ctx) return ctx.item.detail or "" end,
						highlight = "BlinkCmpLabelDescription",
					},
				},
			},
		},
		documentation = { auto_show = true, auto_show_delay_ms = 500 },
		ghost_text = { enabled = true },
	},
	sources = {
		default = { 'lsp', 'path', 'snippets', 'buffer', 'lazydev' },
		providers = {
			lazydev = { name = "LazyDev", module = "lazydev.integrations.blink", score_offset = 100 },
		},
	},
	snippets = { preset = 'luasnip' },
	signature = { enabled = true },
})
