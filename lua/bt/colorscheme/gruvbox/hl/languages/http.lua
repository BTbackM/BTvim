local colors = require("bt.colorscheme.gruvbox.colors")
local s = require("bt.colorscheme.gruvbox.styles")

return {
	-- Tree-sitter
	["@constant.http"] = s.keyword,
	["@variable.http"] = s.keyword,
	["@constant.kulala_http"] = s.keyword,
	["@variable.kulala_http"] = { fg = colors.light.aqua, bold = false, italic = false },
	["@punctuation.bracket.kulala_http"] = { link = "@punctuation.bracket" },
	["@string.special.url.kulala_http"] = { link = "@property" },
	["@character.special.kulala_http"] = {},
}
