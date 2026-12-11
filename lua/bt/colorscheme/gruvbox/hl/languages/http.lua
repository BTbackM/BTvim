local s = require("bt.colorscheme.gruvbox.styles")

return {
	-- Tree-sitter
	["@constant.http"] = s.keyword,
	["@variable.http"] = s.keyword,
	["@string.special.http"] = s.special,
	["@string.special.url.http"] = s.variable,
}
