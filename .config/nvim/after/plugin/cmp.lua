require("blink.cmp").setup({
	enabled = function()
		return not vim.tbl_contains({ "markdown" }, vim.bo.filetype)
	end,
	cmdline = { enabled = false },
	completion = {
		keyword = { range = "full" },
		accept = { auto_brackets = { enabled = false } },
		list = { selection = { preselect = false } },
		menu = {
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
							-- Use priority 20000 so the icon highlight beats cursorline (10000).
							return { { group = hl, priority = 20000 } }
						end,
					},
					detail = {
						width = { max = 80 },
						text = function(ctx)
							return ctx.item.detail or ""
						end,
						highlight = "BlinkCmpLabelDescription",
					},
				},
			},
		},
		documentation = { auto_show = true },
		ghost_text = { enabled = true },
	},
	sources = {
		default = { "lsp", "path", "snippets", "buffer", "lazydev" },
		providers = {
			lazydev = { name = "LazyDev", module = "lazydev.integrations.blink", score_offset = 100 },
		},
	},
	signature = { enabled = true },
})
