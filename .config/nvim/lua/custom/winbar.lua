local M = {}

function M.render()
	local buf = vim.api.nvim_get_current_buf()
	local name = vim.api.nvim_buf_get_name(buf)
	if name == "" then
		return ""
	end

	local parts = {}
	local relpath = vim.fn.fnamemodify(name, ":~:."):gsub("%%", "%%%%")
	local icon, hl = require("mini.icons").get("file", vim.fn.fnamemodify(name, ":t"))
	if icon and icon ~= "" then
		if hl and hl ~= "" then
			parts[#parts + 1] = "%#" .. hl .. "#" .. icon .. "%#WinBar# "
		else
			parts[#parts + 1] = icon .. " "
		end
	end
	parts[#parts + 1] = relpath

	local ok, navic = pcall(require, "nvim-navic")
	if ok and navic.is_available(buf) then
		local loc = navic.get_location({}, buf)
		if loc ~= "" then
			parts[#parts + 1] = " %#NavicSeparator#>%* " .. loc
		end
	end

	return " " .. table.concat(parts)
end

local function update_winbar(win)
	if not vim.api.nvim_win_is_valid(win) then
		return
	end
	local buf = vim.api.nvim_win_get_buf(win)
	local is_file = vim.api.nvim_win_get_config(win).relative == ""
		and vim.bo[buf].buftype == ""
		and vim.api.nvim_buf_get_name(buf) ~= ""
	if is_file then
		vim.wo[win].winbar = "%{%v:lua.require'custom.winbar'.render()%}"
	else
		vim.wo[win].winbar = ""
	end
end

function M.setup()
	vim.api.nvim_create_autocmd({ "BufWinEnter", "BufFilePost", "FileType" }, {
		group = vim.api.nvim_create_augroup("UserWinbar", { clear = true }),
		callback = function()
			update_winbar(vim.api.nvim_get_current_win())
		end,
	})
	update_winbar(vim.api.nvim_get_current_win())
end

return M
