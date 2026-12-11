local s = require("bt.colorscheme.gruvbox.styles")

return {
	-- Vim syntax
	option = s.property,
	shSet = s.keyword,
	shSetOption = { link = "option" },
	shOption = { link = "option" },
	shDerefSimple = s.property,
	bashStatement = { link = "@keyword" },
	shConditional = { link = "@keyword" },
	shStatement = { link = "@keyword" },
	shCommandSub = { link = "@keyword" },
	shDeref = s.property,
	shVariable = s.variable,
}
