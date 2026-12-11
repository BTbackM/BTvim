local colors = require("bt.colorscheme.gruvbox.colors")
local s = require("bt.colorscheme.gruvbox.styles")

return {
	["@lsp.type.method.lua"] = s.extend(s.func, { bold = false }),
	["@boolean.lua"] = { fg = colors.custom.dark_purple, bold = false, italic = false },
}
