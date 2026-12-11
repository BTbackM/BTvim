local s = require("bt.colorscheme.gruvbox.styles")

return {
	-- Vim syntax
	tmuxKey = { link = "@string" },
	tmuxCommands = s.property,
	tmuxOptions = s.operator,
	tmuxFlags = s.constant,
	tmuxNumber = s.constant,
	tmuxEnums = s.constant,
}
