local colors = require("bt.colorscheme.gruvbox.colors")
local s = require("bt.colorscheme.gruvbox.styles")

return {
	gitconfigSection = { link = "@keyword" },
	gitconfigVariable = s.variable,
	gitconfigBoolean = { fg = colors.custom.dark_purple, bold = false, italic = false },
}
