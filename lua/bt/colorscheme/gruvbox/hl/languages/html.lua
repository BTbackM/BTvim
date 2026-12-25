local s = require("bt.colorscheme.gruvbox.styles")

return {
	-- Tree-sitter
	["@tag.html"] = s.tag,
	["@tag.attribute.html"] = s.property,
	["@string.special.url.html"] = s.property,
	["@markup.link.label.html"] = { link = "@none" },

	-- Vim syntax
	htmlEndTag = s.punctuation,
	htmlTag = s.punctuation,
	htmlTagName = { link = "@tag.html" },
	htmlArg = { link = "@tag.attribute.html" },
}
