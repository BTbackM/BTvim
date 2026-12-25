local s = require("bt.colorscheme.gruvbox.styles")

return {
	CmpItemAbbrMatch = s.accent,
	CmpItemKindVariable = s.extend(s.constant, { bold = true }),
	CmpItemKindSnippet = s.keyword,
	CmpItemKindFunction = s.func,
}
