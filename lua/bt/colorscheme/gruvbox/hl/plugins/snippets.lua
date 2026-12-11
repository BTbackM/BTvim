local colors = require("bt.colorscheme.gruvbox.colors")
local s = require("bt.colorscheme.gruvbox.styles")

return {
	snipKeyword = s.keyword,
	snippet = s.property,
	placeHolder = { fg = colors.custom.dark_pink, bold = false, italic = false },
}
