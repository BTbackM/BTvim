local s = require("bt.colorscheme.gruvbox.styles")

return {
	BlinkCmpLabelMatch = s.accent,
	BlinkCmpKindVariable = s.extend(s.constant, { bold = true }),
	BlinkCmpKindSnippet = s.keyword,
	BlinkCmpKindFunction = s.func,
	BlinkCmpKindKeyword = s.keyword,
}
