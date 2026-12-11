local colors = require("bt.colorscheme.gruvbox.colors")
local s = require("bt.colorscheme.gruvbox.styles")

return {
	-- Tree-sitter
	["@tag.astro"] = { link = "@keyword" },
	["@tag.delimiter.astro"] = s.punctuation,
	["@tag.attribute.astro"] = s.property,
	["@markup.heading.astro"] = {},
	["@markup.heading.1.astro"] = {},
	["@punctuation.special.astro"] = { link = "@punctuation.bracket" },
	["@string.special.url.astro"] = { fg = colors.light.aqua, bold = false, italic = false },
}
