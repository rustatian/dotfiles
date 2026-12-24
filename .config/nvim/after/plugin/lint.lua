local lint = require("lint")

lint.linters_by_ft = {
	make = { "checkmake" },
	markdown = { "markdownlint" },
	yaml = { "yamllint" },
	gitcommit = { "gitlint" },
	proto = { "protolint" },
}

local global_linters = { "codespell", "gitleaks" }

local function resolve_linters(ft)
	local names = {}
	local seen = {}
	local function add(list)
		for _, name in ipairs(list or {}) do
			if not seen[name] then
				seen[name] = true
				names[#names + 1] = name
			end
		end
	end

	add(lint.linters_by_ft[ft])
	if #names == 0 and ft ~= "" then
		for _, part in ipairs(vim.split(ft, ".", { plain = true })) do
			add(lint.linters_by_ft[part])
		end
	end
	add(global_linters)
	return names
end

local function runnable_linters(names, on_disk)
	return vim.tbl_filter(function(name)
		local linter = lint.linters[name]
		if type(linter) == "function" then
			linter = linter()
		end
		if not linter then
			return false
		end
		if linter.stdin == false and not on_disk then
			return false
		end
		local cmd = type(linter.cmd) == "function" and linter.cmd() or linter.cmd
		return type(cmd) == "string" and vim.fn.executable(cmd) == 1
	end, names)
end

vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
	group = vim.api.nvim_create_augroup("UserLint", { clear = true }),
	callback = function(ev)
		if vim.bo[ev.buf].buftype ~= "" or not vim.bo[ev.buf].modifiable then
			return
		end
		local fname = vim.api.nvim_buf_get_name(ev.buf)
		local on_disk = fname ~= "" and vim.fn.filereadable(fname) == 1
		local names = runnable_linters(resolve_linters(vim.bo[ev.buf].filetype), on_disk)
		if #names > 0 then
			lint.try_lint(names)
		end
	end,
})
