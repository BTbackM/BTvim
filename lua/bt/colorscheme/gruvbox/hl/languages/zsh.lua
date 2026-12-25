local s = require("bt.colorscheme.gruvbox.styles")

return {
	zshCommands = { link = "@keyword" },
	zshVariableDef = s.variable,
	zshDeref = s.property,
	zshConditional = { link = "@keyword" },
}
