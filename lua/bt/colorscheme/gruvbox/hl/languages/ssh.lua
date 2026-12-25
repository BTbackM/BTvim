local colors = require("bt.colorscheme.gruvbox.colors")
local s = require("bt.colorscheme.gruvbox.styles")

return {
	sshconfigKeyword = { link = "@keyword" },
	sshconfigHostPort = { fg = colors.custom.dark_pink, bold = false, italic = false },
	sshconfigMatch = s.key,
	sshconfigNumber = s.variable,
}
