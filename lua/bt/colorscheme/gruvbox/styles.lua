local colors = require("bt.colorscheme.gruvbox.colors")
local c = colors.custom

local function style(fg, bold, italic)
	return { fg = fg, bold = bold or false, italic = italic or false }
end

local M = {
	keyword = style(c.red, true),
	operator = style(c.red),
	func = style(c.blue, true),
	call = style(colors.light.aqua),
	type = style(c.dark_yellow, true),
	constant = style(c.purple),
	special = style(c.dark_purple),
	string = style(c.gray, false, true),
	key = style(c.blue, true),
	property = style(c.blue),
	variable = style(c.dark_blue),
	namespace = style(c.dark_pink),
	punctuation = style(c.black),
	tag = style(c.red, true),
	directive = style(colors.light.aqua, true),
	accent = style(c.blue, true),
	muted = style(c.gray),
}

function M.extend(base, changes)
	return vim.tbl_extend("force", base, changes)
end

return M
